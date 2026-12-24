// The words and the picture on the card. It never says what Claude is working on.
using System;
using System.Collections.Generic;

namespace ClaudePresence;

internal enum Mood { Working, Swarming, Waiting }

internal static class Card
{
    public const string Title = "Claude";
    // Discord remembers pictures by their link. The ?v= part makes it fetch a redrawn one.
    public const string UsualLogo = "https://raw.githubusercontent.com/KitoCodes/claude-presence/main/docs/icon.png?v=2";

    public static string Words(Mood mood, string name) => mood switch
    {
        Mood.Working => "Claude is working",
        Mood.Swarming => $"{name} is swarming agents in Claude",
        _ => $"Claude is waiting for {name}",
    };

    /// <summary>The card in the shape Discord wants.</summary>
    public static Dictionary<string, object?> Activity(Mood mood, string name, string logo, DateTimeOffset openedAt) => new()
    {
        ["name"] = Title, // Without it the card would show the application's name.
        ["details"] = Words(mood, name),
        ["assets"] = new Dictionary<string, object?> { ["large_image"] = logo.Length > 0 ? logo : UsualLogo, ["large_text"] = "Claude Code" },
        ["timestamps"] = new Dictionary<string, object?> { ["start"] = openedAt.ToUnixTimeMilliseconds() },
        ["instance"] = false,
    };

    /// <summary>Time since Claude opened, written like Discord writes it: 4:05, or 1:04:05.</summary>
    public static string Elapsed(TimeSpan time)
    {
        if (time < TimeSpan.Zero) time = TimeSpan.Zero;
        return time.TotalHours >= 1
            ? $"{(int)time.TotalHours}:{time.Minutes:00}:{time.Seconds:00}"
            : $"{time.Minutes}:{time.Seconds:00}";
    }
}
