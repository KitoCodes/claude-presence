// Talks to the Discord app on this PC through its local pipe. Nothing here uses the internet.
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.IO.Pipes;
using System.Security.Principal;
using System.Threading;
using System.Threading.Tasks;

namespace ClaudePresence;

internal enum Trouble { NotOpen, KeptOut, UnknownId, NoAnswer }

internal sealed class DiscordException : Exception
{
    public DiscordException(Trouble trouble, string message) : base(message) => Trouble = trouble;
    public Trouble Trouble { get; }
}

internal sealed class DiscordLink : IDisposable
{
    public const string PipeName = "discord-ipc-";
    private const int InvalidClientId = 4000;
    private static readonly TimeSpan ReadyTimeout = TimeSpan.FromSeconds(10), AnswerTimeout = TimeSpan.FromSeconds(3);

    private readonly NamedPipeClientStream pipe;
    private readonly SemaphoreSlim writing = new(1, 1);
    private readonly TaskCompletionSource<bool> ready = new(TaskCreationOptions.RunContinuationsAsynchronously);
    private volatile TaskCompletionSource<string?>? answer;
    private volatile bool closed;

    private DiscordLink(NamedPipeClientStream pipe) => this.pipe = pipe;

    public bool IsOpen => !closed;

    /// <summary>Finishes once Discord accepts the application ID, or throws a DiscordException.</summary>
    public static async Task<DiscordLink> OpenAsync(string applicationId, string pipeName = PipeName)
    {
        var link = new DiscordLink(FindDiscord(pipeName));
        try
        {
            _ = link.ReadAsync();
            await link.SendAsync(Frames.Encode(Op.Handshake, new Dictionary<string, object?> { ["v"] = 1, ["client_id"] = applicationId })).ConfigureAwait(false);
            if (await Task.WhenAny(link.ready.Task, Task.Delay(ReadyTimeout)).ConfigureAwait(false) != link.ready.Task)
                throw new DiscordException(Trouble.NoAnswer, "Discord did not answer.");
            await link.ready.Task.ConfigureAwait(false);
            return link;
        }
        catch
        {
            link.Dispose();
            throw;
        }
    }

    private static NamedPipeClientStream FindDiscord(string pipeName)
    {
        var keptOut = false;
        for (var number = 0; number < 10; number++)
        {
            // "Identification" lets the other side see who we are, but not act as us.
            var pipe = new NamedPipeClientStream(".", pipeName + number, PipeDirection.InOut, PipeOptions.Asynchronous, TokenImpersonationLevel.Identification);
            try
            {
                pipe.Connect(0);
                return pipe;
            }
            catch (Exception error) when (error is TimeoutException or IOException or UnauthorizedAccessException)
            {
                keptOut |= error is UnauthorizedAccessException;
                pipe.Dispose(); // Not this one.
            }
        }
        throw keptOut
            ? new DiscordException(Trouble.KeptOut, "Discord didn't let this app in.")
            : new DiscordException(Trouble.NotOpen, "Discord is not open.");
    }

    /// <summary>Shows the card. Returns what Discord said if it refused, or null.</summary>
    public async Task<string?> ShowAsync(object activity)
    {
        var waiting = new TaskCompletionSource<string?>(TaskCreationOptions.RunContinuationsAsynchronously);
        answer = waiting;
        await SendAsync(Frames.Encode(Op.Frame, new Dictionary<string, object?>
        {
            ["cmd"] = "SET_ACTIVITY",
            ["nonce"] = Guid.NewGuid().ToString(),
            ["args"] = new Dictionary<string, object?> { ["pid"] = Process.GetCurrentProcess().Id, ["activity"] = activity },
        })).ConfigureAwait(false);
        await Task.WhenAny(waiting.Task, Task.Delay(AnswerTimeout)).ConfigureAwait(false);
        return waiting.Task.IsCompleted ? await waiting.Task.ConfigureAwait(false) : null;
    }

    private async Task SendAsync(byte[] bytes)
    {
        await writing.WaitAsync().ConfigureAwait(false);
        try
        {
            var write = pipe.WriteAsync(bytes, 0, bytes.Length);
            if (await Task.WhenAny(write, Task.Delay(ReadyTimeout)).ConfigureAwait(false) != write) Dispose(); // Ends the write too.
            await write.ConfigureAwait(false);
        }
        catch (Exception error) when (IsClosing(error))
        {
            // A refusal that is already on its way in explains more than "the pipe is closed".
            await Task.WhenAny(ready.Task, Task.Delay(500)).ConfigureAwait(false);
            Dispose();
            if (!ready.Task.IsFaulted) throw new DiscordException(Trouble.NotOpen, "Discord closed the connection.");
        }
        finally
        {
            writing.Release();
        }
    }

    private async Task ReadAsync()
    {
        var problem = new DiscordException(Trouble.NotOpen, "Discord closed the connection.");
        try
        {
            var buffer = new byte[16 * 1024];
            var frames = new Frames();
            int count;
            while ((count = await pipe.ReadAsync(buffer, 0, buffer.Length).ConfigureAwait(false)) > 0)
            {
                foreach (var frame in frames.Add(buffer, count)) await HandleAsync(frame).ConfigureAwait(false);
            }
        }
        catch (DiscordException error)
        {
            problem = error;
        }
        catch (Exception error) when (IsClosing(error))
        {
            // The connection ended.
        }
        catch (Exception)
        {
            problem = new DiscordException(Trouble.NoAnswer, "Discord sent something this app can't read.");
        }
        ready.TrySetException(problem);
        _ = ready.Task.Exception; // Seen, even if nobody is waiting any more.
        Dispose();
    }

    private async Task HandleAsync(Frame frame)
    {
        if (frame.Kind == Op.Ping)
        {
            await SendAsync(Frames.EncodeRaw(Op.Pong, frame.Body)).ConfigureAwait(false);
            return;
        }
        var body = frame.Read();
        if (frame.Kind == Op.Close)
        {
            var message = body.Text("message") ?? "Discord closed the connection.";
            var unknown = body.Number("code") == InvalidClientId || message.IndexOf("client id", StringComparison.OrdinalIgnoreCase) >= 0;
            throw new DiscordException(unknown ? Trouble.UnknownId : Trouble.NoAnswer, message);
        }
        if (body.Text("evt") == "READY") ready.TrySetResult(true);
        else if (body.Text("evt") == "ERROR")
        {
            var data = body.Get("data") as IDictionary<string, object?>;
            answer?.TrySetResult(data?.Text("message") ?? "No reason given.");
        }
        else if (body.Text("cmd") == "SET_ACTIVITY") answer?.TrySetResult(null);
    }

    private static bool IsClosing(Exception error) =>
        error is IOException or ObjectDisposedException or OperationCanceledException or InvalidOperationException;

    /// <summary>Discord removes the card when the connection ends.</summary>
    public void Dispose()
    {
        closed = true;
        pipe.Dispose();
        answer?.TrySetResult(null);
    }
}
