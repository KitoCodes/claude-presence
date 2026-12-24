// Keeps the Discord card in step with Claude.
using System;
using System.Threading;
using System.Threading.Tasks;

namespace ClaudePresence;

internal sealed class Keeper : IDisposable
{
    private readonly Func<Mood?> look;
    private readonly string pipeName;
    private readonly TimeSpan every, betweenCards, afterRefusal;
    private readonly CancellationTokenSource stop = new();
    private readonly SemaphoreSlim nudge = new(0);
    private readonly object gate = new();
    private Settings settings;
    private volatile DiscordLink? link;
    private Status status = new(State.Checking);
    private Task running = Task.CompletedTask;

    private string linkedId = "", acceptedId = "", refusedId = "";
    private DateTimeOffset? openedAt;
    private DateTimeOffset lastSent, refusedAt;
    private string? shown, refusal;
    private Mood shownMood;

    /// <param name="pace">Tests run faster than real life. Discord allows about five changes every 20 seconds.</param>
    public Keeper(Settings settings, Func<Mood?> look, string pipeName = DiscordLink.PipeName, double pace = 1)
    {
        this.settings = settings;
        this.look = look;
        this.pipeName = pipeName;
        every = TimeSpan.FromSeconds(5 * pace);
        betweenCards = TimeSpan.FromSeconds(4 * pace);
        afterRefusal = TimeSpan.FromSeconds(60 * pace);
    }

    /// <summary>Runs on a background thread.</summary>
    public event Action<Status>? Changed;

    public void Start() => running = Task.Run(RunAsync);

    public void Use(Settings next)
    {
        lock (gate) settings = next;
        nudge.Release();
    }

    private async Task RunAsync()
    {
        while (!stop.IsCancellationRequested)
        {
            Status next;
            try
            {
                Settings now;
                lock (gate) now = settings;
                next = await StepAsync(now).ConfigureAwait(false);
            }
            catch (DiscordException error)
            {
                Drop();
                next = new Status(Explain(error.Trouble), Peek(), null, error.Message);
            }
            catch (Exception error)
            {
                Drop();
                next = new Status(State.Trouble, null, null, error.Message);
            }
            if (stop.IsCancellationRequested) break;
            if (next != status)
            {
                status = next;
                Changed?.Invoke(next);
            }
            try
            {
                await nudge.WaitAsync(every, stop.Token).ConfigureAwait(false);
                while (nudge.Wait(0)) { } // Several changes at once need one look.
            }
            catch (OperationCanceledException)
            {
                break;
            }
        }
        Drop();
    }

    private static State Explain(Trouble trouble) => trouble switch
    {
        Trouble.NotOpen => State.DiscordClosed,
        Trouble.KeptOut => State.DiscordKeptOut,
        Trouble.UnknownId => State.UnknownId,
        _ => State.Trouble,
    };

    private Mood? Peek()
    {
        try { return look(); }
        catch (Exception) { return null; }
    }

    private async Task<Status> StepAsync(Settings now)
    {
        if (!now.IsComplete || !now.On)
        {
            Drop();
            openedAt = null;
            refusedId = "";
            return new Status(now.IsComplete ? State.Off : State.NotSetUp, Peek());
        }
        var id = now.ApplicationId;
        if (link is { } old && (!old.IsOpen || linkedId != id)) Drop();

        var mood = look();
        if (mood == null) openedAt = null;
        else openedAt ??= DateTimeOffset.UtcNow;

        // With Claude closed there is no card to show, but the number is still worth checking once.
        if (mood == null && acceptedId == id)
        {
            Drop();
            return new Status(State.ClaudeClosed);
        }
        if (link == null)
        {
            if (refusedId == id && DateTimeOffset.UtcNow - refusedAt < afterRefusal) return new Status(State.UnknownId, mood);
            try
            {
                link = await DiscordLink.OpenAsync(id, pipeName).ConfigureAwait(false);
            }
            catch (DiscordException error) when (error.Trouble == Trouble.UnknownId)
            {
                refusedId = id;
                refusedAt = DateTimeOffset.UtcNow;
                return new Status(State.UnknownId, mood);
            }
            if (stop.IsCancellationRequested) return status;
            linkedId = acceptedId = id;
            shown = null;
        }
        if (mood is not { } visible)
        {
            Drop();
            return new Status(State.ClaudeClosed);
        }

        var wanted = Card.Words(visible, now.Name);
        if (wanted != shown)
        {
            if (DateTimeOffset.UtcNow - lastSent < betweenCards)
                return shown == null ? new Status(State.Checking, mood) : Showing();
            refusal = await link.ShowAsync(Card.Activity(visible, now.Name, openedAt!.Value)).ConfigureAwait(false);
            lastSent = DateTimeOffset.UtcNow;
            shown = wanted;
            shownMood = visible;
            if (link is not { IsOpen: true }) throw new DiscordException(Trouble.Other, "Discord closed the connection.");
        }
        return Showing();
    }

    private Status Showing() =>
        refusal == null ? new Status(State.On, shownMood, openedAt) : new Status(State.Refused, shownMood, null, refusal);

    private void Drop()
    {
        link?.Dispose();
        link = null;
        shown = null;
    }

    /// <summary>Takes the card away.</summary>
    public void Dispose()
    {
        stop.Cancel();
        link?.Dispose();
        running.Wait(TimeSpan.FromSeconds(2));
    }
}
