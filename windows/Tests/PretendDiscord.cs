// Stands in for Discord: a real Windows pipe that writes down what it hears.
using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Pipes;
using System.Linq;
using System.Threading.Tasks;

namespace ClaudePresence;

internal sealed class PretendDiscord : IDisposable
{
    private readonly string name;
    private readonly Func<Frame, byte[]?> reply;
    private readonly List<Frame> heard = new();
    private NamedPipeServerStream? pipe;
    private volatile bool stopped;

    public PretendDiscord(string pipeName, int number, Func<Frame, byte[]?> reply)
    {
        name = pipeName + number;
        this.reply = reply;
        pipe = Open();
        _ = ListenAsync();
    }

    public int Connections { get; private set; }
    public int Lost { get; private set; }

    public List<Frame> Heard
    {
        get { lock (heard) return heard.ToList(); }
    }

    /// <summary>The words of every card, in order.</summary>
    public List<string> Cards => Heard.Where(frame => frame.Kind == Op.Frame).Select(frame => Activity(frame).Text("details")!).ToList();

    public static IDictionary<string, object?> Activity(Frame frame) =>
        (IDictionary<string, object?>)((IDictionary<string, object?>)frame.Read().Get("args")!).Get("activity")!;

    public static byte[] Ready => Frames.Encode(Op.Frame, new Dictionary<string, object?> { ["cmd"] = "DISPATCH", ["evt"] = "READY" });

    /// <summary>Accepts the number and every card.</summary>
    public static byte[]? Friendly(Frame frame) => frame.Kind switch
    {
        Op.Handshake => Ready,
        Op.Frame => Frames.Encode(Op.Frame, new Dictionary<string, object?> { ["cmd"] = "SET_ACTIVITY", ["evt"] = null, ["data"] = null }),
        _ => null,
    };

    private NamedPipeServerStream Open() => new(name, PipeDirection.InOut, 1, PipeTransmissionMode.Byte, PipeOptions.Asynchronous);

    private async Task ListenAsync()
    {
        var buffer = new byte[4096];
        while (!stopped)
        {
            try
            {
                var open = pipe!;
                await open.WaitForConnectionAsync();
                Connections++;
                var frames = new Frames();
                int count;
                while ((count = await open.ReadAsync(buffer, 0, buffer.Length)) > 0)
                {
                    foreach (var frame in frames.Add(buffer, count))
                    {
                        lock (heard) heard.Add(frame);
                        if (reply(frame) is not { } answer) continue;
                        await open.WriteAsync(answer, 0, answer.Length);
                    }
                }
            }
            catch (Exception error) when (error is IOException or ObjectDisposedException or InvalidOperationException) { }
            Lost++;
            pipe!.Dispose();
            if (!stopped) pipe = Open();
        }
    }

    /// <summary>Drops the connection, like Discord closing.</summary>
    public void Dispose()
    {
        stopped = true;
        pipe?.Dispose();
    }
}
