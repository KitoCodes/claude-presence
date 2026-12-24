// What is happening right now, and the plain words for it.
using System;

namespace ClaudePresence;

internal enum State { Off, NotSetUp, Checking, DiscordClosed, DiscordKeptOut, UnknownId, Refused, ClaudeClosed, On, Trouble }

/// <summary>Mood is what Claude is doing, even when the card is not up. Detail is what Discord or Windows said.</summary>
internal sealed record Status(State State, Mood? Mood = null, DateTimeOffset? OpenedAt = null, string Detail = "")
{
    public bool IsOn => State == State.On;
    public bool NeedsHelp => State is State.DiscordKeptOut or State.UnknownId or State.Refused or State.Trouble;

    public string Title => State switch
    {
        State.Off => "The card is off",
        State.NotSetUp => "Almost ready",
        State.Checking => "Checking with Discord",
        State.DiscordClosed => "Discord isn't open",
        State.DiscordKeptOut => "Discord didn't let this app in",
        State.UnknownId => "Discord doesn't know that number",
        State.Refused => "Discord refused the card",
        State.ClaudeClosed => "Claude Code isn't open",
        State.On => "The card is on",
        _ => "Something went wrong",
    };

    public string Advice(string name) => State switch
    {
        State.Off => "Friends see nothing. Turn the switch on to show the card.",
        State.NotSetUp => "Fill in your name and your Application ID below.",
        State.Checking => "This takes a few seconds.",
        State.DiscordClosed => "Open the Discord app on this PC. The card then shows up by itself.",
        State.DiscordKeptOut => "Discord may be running as administrator. Quit Discord, then open it the normal way.",
        State.UnknownId => "Copy the Application ID again and paste it below.",
        State.Refused => $"Discord said: {Detail}",
        State.ClaudeClosed => "Open it, and the card shows up by itself.",
        State.On when Mood is { } mood => $"Friends see: {Card.Words(mood, name)}",
        _ => $"{Detail} Trying again by itself.".TrimStart(),
    };
}
