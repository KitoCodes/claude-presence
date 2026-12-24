// The one window: a short setup the first time, the home page after that.
using System;
using System.Runtime.InteropServices;
using System.Windows;
using System.Windows.Interop;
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
        if (desk.Settings.IsComplete) GoHome();
        else Root.Child = new SetupView(desk, GoHome);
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
