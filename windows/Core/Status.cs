// What is happening right now, and the plain words for it. The Mac app uses the same words.
using System;

namespace ClaudePresence;

internal enum State { Off, NotSetUp, ClaudeClosed, DiscordClosed, Connecting, On, UnknownId, NoAnswer, CardRefused, KeptOut, CantLook }

/// <summary>Mood and OpenedAt are only there while friends can see the card.</summary>
internal sealed record Status(State State, Mood? Mood = null, DateTimeOffset? OpenedAt = null)
{
    public bool IsOn => State == State.On;
    public bool NeedsHelp => State is State.NotSetUp or State.UnknownId or State.NoAnswer or State.CardRefused or State.KeptOut or State.CantLook;

    public string Headline => State switch
    {
        State.Off => "Your card is off",
        State.NotSetUp => "Almost ready",
        State.ClaudeClosed => "Claude Code isn't open",
        State.DiscordClosed => "Discord isn't open",
        State.Connecting => "Talking to Discord…",
        State.On => "Your card is on",
        State.UnknownId => "Discord doesn't know that number",
        State.NoAnswer => "Discord isn't answering",
        State.CardRefused => "Discord didn't take the card",
        State.KeptOut => "Discord didn't let me in",
        _ => "I can't see what Claude is doing",
    };

    public string Advice => State switch
    {
        State.Off => "Flip the switch to show it to your friends.",
        State.NotSetUp => "Fill in your name and your Application ID.",
        State.ClaudeClosed => "Or it has been quiet for an hour. Your card shows up when you use it.",
        State.DiscordClosed => "Open the Discord app on this PC. Your card shows up by itself.",
        State.Connecting => "This takes a few seconds.",
        State.On => "Friends see it on your Discord profile.",
        State.UnknownId => "Copy the Application ID again and paste it here.",
        State.NoAnswer => "I'll keep trying. If this stays, quit Discord and open it again.",
        State.CardRefused => "Check your logo link, or clear it. Then switch the card off and on.",
        State.KeptOut => "Discord may be running as administrator. Quit it, then open it the normal way.",
        _ => "I'll keep trying. If this stays, quit me and open me again.",
    };
}
