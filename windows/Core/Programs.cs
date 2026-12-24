// Asks Windows which running programs are called "claude", when they started and where they live.
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Text;

namespace ClaudePresence;

internal static class Programs
{
    private const uint QueryLimitedInformation = 0x1000; // Enough for start time and path, and needs no extra rights.

    public static Dictionary<long, RunningProgram> NamedClaude()
    {
        var found = new Dictionary<long, RunningProgram>();
        foreach (var process in Process.GetProcesses())
        {
            using (process)
            {
                try
                {
                    var name = process.ProcessName;
                    if (!name.StartsWith("claude", StringComparison.OrdinalIgnoreCase)) continue;
                    // This app has "Claude" in its own name.
                    if (name.StartsWith("claude-presence", StringComparison.OrdinalIgnoreCase)) continue;
                    found[process.Id] = Describe(process.Id, name);
                }
                catch (InvalidOperationException)
                {
                    // It closed while we were looking.
                }
            }
        }
        return found;
    }

    public static RunningProgram Describe(int pid, string name)
    {
        var handle = OpenProcess(QueryLimitedInformation, false, pid);
        if (handle == IntPtr.Zero) return new RunningProgram(name, null, null);
        try
        {
            long? started = GetProcessTimes(handle, out var created, out _, out _, out _) ? created : null;
            var path = new StringBuilder(1024);
            var length = path.Capacity;
            return new RunningProgram(name, started, QueryFullProcessImageName(handle, 0, path, ref length) ? path.ToString() : null);
        }
        finally
        {
            CloseHandle(handle);
        }
    }

    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern IntPtr OpenProcess(uint access, bool inherit, int pid);

    [DllImport("kernel32.dll", SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool GetProcessTimes(IntPtr process, out long created, out long ended, out long kernel, out long user);

    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool QueryFullProcessImageName(IntPtr process, int flags, StringBuilder path, ref int length);

    [DllImport("kernel32.dll", SetLastError = true)]
    [return: MarshalAs(UnmanagedType.Bool)]
    private static extern bool CloseHandle(IntPtr handle);
}
