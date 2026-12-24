// Starts the app. Only one copy runs at a time; a second one asks the first to show itself, or to quit.
using System;
using System.IO;
using System.Linq;
using System.Threading;
using System.Windows;

namespace ClaudePresence;

internal static class Program
{
    private const string Id = @"Local\KitoCodes.ClaudePresence";

    public static string SettingsFile => Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "Claude Presence", "settings.json");

    // --quiet      start in the tray, without the window (used at sign-in)
    // --quit       ask the running copy to quit, and wait until it has
    // --pictures   draw every state of the window into a folder, for checking
    [STAThread]
    public static int Main(string[] arguments)
    {
        if (arguments.Length == 2 && arguments[0] == "--pictures") return Pictures.Draw(arguments[1]);

        using var only = new Mutex(false, Id);
        using var show = new EventWaitHandle(false, EventResetMode.AutoReset, Id + ".show");
        using var quit = new EventWaitHandle(false, EventResetMode.AutoReset, Id + ".quit");
        var first = Take(only, TimeSpan.Zero);
        if (arguments.Contains("--quit"))
        {
            if (first) return 0;
            quit.Set();
            return Take(only, TimeSpan.FromSeconds(10)) ? 0 : 1;
        }
        if (!first)
        {
            show.Set();
            return 0;
        }
        quit.Reset(); // Nobody was listening to an older request.

        var app = new Application { ShutdownMode = ShutdownMode.OnExplicitShutdown };
        using var shell = new Shell(app, Settings.Load(SettingsFile));
        using var showing = Listen(show, app, shell.ShowWindow);
        using var quitting = Listen(quit, app, shell.Quit);
        app.SessionEnding += (_, _) => shell.Quit();
        shell.Start(quietly: arguments.Contains("--quiet"));
        app.Run();
        return 0;
    }

    private static bool Take(Mutex mutex, TimeSpan patience)
    {
        try { return mutex.WaitOne(patience); }
        catch (AbandonedMutexException) { return true; } // The other copy ended without letting go.
    }

    private static Listener Listen(WaitHandle signal, Application app, Action action) =>
        new(ThreadPool.RegisterWaitForSingleObject(signal, (_, _) => app.Dispatcher.BeginInvoke(action), null, Timeout.Infinite, false));

    private sealed class Listener : IDisposable
    {
        private readonly RegisteredWaitHandle handle;
        public Listener(RegisteredWaitHandle handle) => this.handle = handle;
        public void Dispose() => handle.Unregister(null);
    }
}
