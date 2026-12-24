// "Open when I sign in": one line in the owner's own part of the Windows registry.
using System.Reflection;
using Microsoft.Win32;

namespace ClaudePresence;

internal static class Startup
{
    private const string Run = @"Software\Microsoft\Windows\CurrentVersion\Run";
    private const string Approved = @"Software\Microsoft\Windows\CurrentVersion\Explorer\StartupApproved\Run";
    private const string Name = "Claude Presence";

    private static string Command => $"\"{Assembly.GetExecutingAssembly().Location}\" --quiet";

    public static bool IsOn()
    {
        using var run = Registry.CurrentUser.OpenSubKey(Run);
        if (run?.GetValue(Name) is not string) return false;
        // Task Manager's "Disable" leaves the line in place and marks it with an odd number.
        using var approved = Registry.CurrentUser.OpenSubKey(Approved);
        return approved?.GetValue(Name) is not byte[] { Length: > 0 } mark || mark[0] % 2 == 0;
    }

    public static void Set(bool on)
    {
        using var run = Registry.CurrentUser.CreateSubKey(Run);
        if (on) run.SetValue(Name, Command);
        else run.DeleteValue(Name, false);
        using var approved = Registry.CurrentUser.OpenSubKey(Approved, true);
        approved?.DeleteValue(Name, false);
    }

    /// <summary>The owner may have moved the file since the last start.</summary>
    public static void FollowFile()
    {
        using var run = Registry.CurrentUser.OpenSubKey(Run, true);
        if (run?.GetValue(Name) is string old && old != Command) run.SetValue(Name, Command);
    }
}
