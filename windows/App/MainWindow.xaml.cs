// The one window: a short welcome the first time, the everyday page after that.
using System;
using System.Runtime.InteropServices;
using System.Windows;
using System.Windows.Interop;
using System.Windows.Media;
using System.Windows.Media.Imaging;

namespace ClaudePresence;

public partial class MainWindow : Window
{
    private const int DarkTitleBar = 20;
    private readonly Desk desk;
    private readonly Action quit;

    internal MainWindow(Desk desk, Action quit)
    {
        this.desk = desk;
        this.quit = quit;
        InitializeComponent();
        MaxHeight = SystemParameters.WorkArea.Height;
        using (var icon = GetType().Assembly.GetManifestResourceStream("app.ico"))
            Icon = BitmapFrame.Create(icon!, BitmapCreateOptions.None, BitmapCacheOption.OnLoad);
        if (desk.Settings.WelcomeSeen || desk.Settings.IsComplete) GoHome();
        else Root.Child = new WelcomeView(desk, WelcomeDone);
        SizeChanged += (_, _) => StayOnScreen();
    }

    /// <summary>The pages differ in height, and a taller one shouldn't reach below the taskbar.</summary>
    private void StayOnScreen()
    {
        if (!IsLoaded || WindowState != WindowState.Normal) return;
        var screen = System.Windows.Forms.Screen.FromHandle(new WindowInteropHelper(this).Handle).WorkingArea;
        var pixels = VisualTreeHelper.GetDpi(this).DpiScaleY;
        MaxHeight = screen.Height / pixels;
        Top = Math.Max(screen.Top / pixels, Math.Min(Top, screen.Bottom / pixels - ActualHeight));
    }

    private void WelcomeDone()
    {
        desk.Change(now => now with { WelcomeSeen = true });
        GoHome();
    }

    private void GoHome() => Root.Child = new HomeView(desk, quit);

    internal void DarkenTitle(bool dark)
    {
        var value = dark ? 1 : 0;
        // Older versions of Windows 10 don't know this wish and leave the title bar as it is.
        _ = DwmSetWindowAttribute(new WindowInteropHelper(this).Handle, DarkTitleBar, ref value, sizeof(int));
    }

    [DllImport("dwmapi.dll")]
    private static extern int DwmSetWindowAttribute(IntPtr window, int attribute, ref int value, int size);
}
