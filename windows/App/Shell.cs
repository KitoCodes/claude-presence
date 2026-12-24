// Ties the parts together: the window, the tray icon, the saved choices and the card.
using System;
using System.Windows;
using Microsoft.Win32;

namespace ClaudePresence;

internal sealed class Shell : IDisposable
{
    private readonly Application app;
    private readonly Desk desk;
    private readonly Keeper keeper;
    private readonly Tray tray;
    private MainWindow? window;
    private Settings applied;
    private bool quitting;

    public Shell(Application app, Settings settings)
    {
        this.app = app;
        applied = settings;
        Styles.Load(app);
        Theme.Apply(app, Theme.IsDark(settings.Look));
        desk = new Desk(settings, next => next.Save(Program.SettingsFile), Startup.IsOn, Startup.Set);
        keeper = new Keeper(settings, Claude.LookNow);
        keeper.Changed += status => app.Dispatcher.BeginInvoke(new Action(() => desk.Update(status)));
        tray = new Tray(ShowWindow, on => desk.Change(now => now with { On = on }), Quit);
        desk.Changed += Refresh;
        SystemEvents.UserPreferenceChanged += SystemChanged;
    }

    public void Start(bool quietly)
    {
        try { Startup.FollowFile(); }
        catch (Exception error) when (error is UnauthorizedAccessException or System.Security.SecurityException) { } // It keeps the old place.
        Refresh();
        keeper.Start();
        if (!quietly || !desk.Settings.IsComplete) ShowWindow();
    }

    private void Refresh()
    {
        tray.Update(desk.Settings, desk.Status);
        if (applied == desk.Settings) return;
        applied = desk.Settings;
        keeper.Use(applied);
        ApplyTheme();
    }

    private void SystemChanged(object sender, UserPreferenceChangedEventArgs change) => app.Dispatcher.BeginInvoke(new Action(ApplyTheme));

    private void ApplyTheme()
    {
        var dark = Theme.IsDark(desk.Settings.Look);
        Theme.Apply(app, dark);
        window?.DarkenTitle(dark);
    }

    public void ShowWindow()
    {
        if (window == null)
        {
            window = new MainWindow(desk, Quit);
            window.Closed += (_, _) =>
            {
                window = null;
                if (quitting || desk.Settings.KnowsAboutTray) return;
                tray.SayStillHere();
                desk.Change(now => now with { KnowsAboutTray = true });
            };
            window.Show();
            ApplyTheme();
        }
        if (window.WindowState == WindowState.Minimized) window.WindowState = WindowState.Normal;
        window.Activate();
    }

    public void Quit()
    {
        quitting = true;
        app.Shutdown();
    }

    public void Dispose()
    {
        SystemEvents.UserPreferenceChanged -= SystemChanged;
        keeper.Dispose();
        tray.Dispose();
    }
}
