// What every view shares: the owner's choices, what is happening now, and how to change things.
using System;

namespace ClaudePresence;

internal sealed class Desk
{
    private readonly Action<Settings> save;
    private readonly Func<bool> readStartup;
    private readonly Action<bool> writeStartup;

    public Desk(Settings settings, Action<Settings> save, Func<bool> readStartup, Action<bool> writeStartup)
    {
        Settings = settings;
        this.save = save;
        this.readStartup = readStartup;
        this.writeStartup = writeStartup;
    }

    public Settings Settings { get; private set; }
    public Status Status { get; private set; } = new(State.Connecting);

    /// <summary>What went wrong with the last change, or an empty text.</summary>
    public string Problem { get; private set; } = "";
    public bool OpensAtSignIn => readStartup();

    public event Action? Changed;

    public void Change(Func<Settings, Settings> edit)
    {
        var next = edit(Settings);
        if (next == Settings) return;
        Settings = next;
        Try(() => save(next), "I couldn't save that. It works until you quit.");
        Changed?.Invoke();
    }

    public void OpenAtSignIn(bool open)
    {
        Try(() => writeStartup(open), "Windows didn't let me change that.");
        Changed?.Invoke();
    }

    public void Update(Status status)
    {
        Status = status;
        Changed?.Invoke();
    }

    private void Try(Action action, string problem)
    {
        try
        {
            action();
            Problem = "";
        }
        catch (Exception error) when (error is System.IO.IOException or UnauthorizedAccessException or System.Security.SecurityException)
        {
            Problem = problem;
        }
    }
}
