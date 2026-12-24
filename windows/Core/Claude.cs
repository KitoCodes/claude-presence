// Works out what Claude Code is doing on this PC from its status files and the running programs.
using System;
using System.Collections.Generic;
using System.Globalization;
using System.IO;
using System.Linq;
using System.Text.RegularExpressions;

namespace ClaudePresence;

/// <summary>What one status file says. Nothing else in the file is kept.</summary>
internal sealed record Session(long Pid, string? Status, long? StatusUpdatedAt, string? ProcStart, string? PidDomain);

/// <summary>A running program. Started is a Windows FILETIME, or null when Windows won't tell.</summary>
internal sealed record RunningProgram(string Name, long? Started, string? Path);

internal static class Claude
{
    private static readonly TimeSpan QuietAfter = TimeSpan.FromHours(1);
    private static readonly long StartSlack = TimeSpan.FromSeconds(2).Ticks;
    private const int SwarmSize = 2;
    private const int MaxFileSize = 256 * 1024;

    // The Claude app and Claude Code are both called claude.exe, so only the folder tells them apart.
    // Seen with version 6.28899.6 of the app, which Windows installs as a package.
    private static readonly Regex DesktopApp = new(
        @"\\WindowsApps\\Claude_[^\\]*_pzs8sxrjxfjjc\\app\\claude\.exe$",
        RegexOptions.IgnoreCase | RegexOptions.CultureInvariant);

    public static string SessionsFolder =>
        Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.UserProfile), ".claude", "sessions");

    public static bool IsDesktopApp(string? path) => path != null && DesktopApp.IsMatch(path);

    /// <summary>A status file can outlive its session, and Windows can give its number to another program.</summary>
    private static bool IsAlive(Session session, IReadOnlyDictionary<long, RunningProgram> programs)
    {
        // Sessions inside WSL count their programs separately, so they can't be checked from here.
        if (session.PidDomain != null && !session.PidDomain.StartsWith("win32:", StringComparison.Ordinal)) return false;
        if (!programs.TryGetValue(session.Pid, out var found)) return false;
        if (!found.Name.StartsWith("claude", StringComparison.OrdinalIgnoreCase)) return false;
        if (found.Started is not { } started) return true;
        if (!long.TryParse(session.ProcStart, NumberStyles.None, CultureInfo.InvariantCulture, out var recorded)) return true;
        return Math.Abs(recorded - started) <= StartSlack;
    }

    /// <summary>Returns null when Claude is closed.</summary>
    public static Mood? Look(IEnumerable<Session> sessions, IReadOnlyDictionary<long, RunningProgram> programs, DateTimeOffset now)
    {
        var alive = sessions.Where(session => IsAlive(session, programs)).ToList();
        var busy = alive.Count(session => session.Status == "busy");
        if (busy > 0) return busy >= SwarmSize ? Mood.Swarming : Mood.Working;
        // A terminal left open for days shouldn't keep the card up.
        var quietSince = (now - QuietAfter).ToUnixTimeMilliseconds();
        var usedLately = alive.Any(session => session.StatusUpdatedAt > quietSince);
        return usedLately || programs.Values.Any(program => IsDesktopApp(program.Path)) ? Mood.Waiting : null;
    }

    /// <summary>Reads only files named after a process number. The others in that folder can hold secrets.</summary>
    public static List<Session> ReadSessions(string folder)
    {
        var sessions = new List<Session>();
        string[] files;
        try
        {
            files = Directory.GetFiles(folder, "*.json");
        }
        catch (DirectoryNotFoundException)
        {
            return sessions; // Claude Code has never run here.
        }
        foreach (var file in files)
        {
            if (!Regex.IsMatch(Path.GetFileName(file), @"^[0-9]+\.json\z")) continue;
            if (ReadSession(file) is { } session) sessions.Add(session);
        }
        return sessions;
    }

    private static Session? ReadSession(string file)
    {
        try
        {
            using var stream = new FileStream(file, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete);
            if (stream.Length > MaxFileSize) return null;
            using var reader = new StreamReader(stream);
            var json = Json.ReadObject(reader.ReadToEnd());
            if (json.Number("pid") is not { } pid) return null;
            return new Session(pid, json.Text("status"), json.Number("statusUpdatedAt"), json.Text("procStart"), json.Text("pidDomain"));
        }
        catch (Exception error) when (error is IOException or InvalidDataException or UnauthorizedAccessException or ArgumentException or InvalidOperationException)
        {
            return null; // Claude was rewriting or removing it; the next look will catch up.
        }
    }

    public static Mood? LookNow() => Look(ReadSessions(SessionsFolder), Programs.NamedClaude(), DateTimeOffset.UtcNow);
}
