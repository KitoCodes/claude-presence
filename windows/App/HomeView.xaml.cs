// The everyday page: the card, what is happening, and the few things you can change.
using System;
using System.Windows;
using System.Windows.Automation.Peers;
using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Threading;

namespace ClaudePresence;

public partial class HomeView : UserControl
{
    private readonly Desk desk;
    private readonly Action quit;
    private readonly DispatcherTimer clock = new() { Interval = TimeSpan.FromSeconds(1) };
    private readonly DispatcherTimer typing = new() { Interval = TimeSpan.FromMilliseconds(900) };

    internal HomeView(Desk desk, Action quit)
    {
        this.desk = desk;
        this.quit = quit;
        InitializeComponent();
        NameBox.Text = desk.Settings.Name;
        IdBox.Text = desk.Settings.ApplicationId;
        typing.Stop();
        clock.Tick += (_, _) => ShowPreview();
        typing.Tick += (_, _) => UseTyped();
        Loaded += (_, _) => { desk.Changed += Refresh; clock.Start(); Refresh(); };
        Unloaded += (_, _) => { desk.Changed -= Refresh; clock.Stop(); UseTyped(); };
        Refresh();
    }

    internal void Refresh()
    {
        var (settings, status) = (desk.Settings, desk.Status);
        Caption.Text = status.IsOn ? "On your profile now" : "Not on your profile right now";
        Headline.Text = status.Title;
        var advice = status.Advice(settings.Name);
        if (Advice.Text != advice)
        {
            Advice.Text = advice;
            UIElementAutomationPeer.FromElement(Advice)?.RaiseAutomationEvent(AutomationEvents.LiveRegionChanged);
        }
        if (status.NeedsHelp) Dot.SetResourceReference(System.Windows.Shapes.Shape.FillProperty, "Bad");
        else if (status.State is State.Off or State.Checking) Dot.SetResourceReference(System.Windows.Shapes.Shape.FillProperty, "Edge");
        else Dot.Fill = new SolidColorBrush((Color)ColorConverter.ConvertFromString(status.IsOn ? "#2DBE6C" : "#E0A030"));

        Power.IsChecked = settings.On;
        Power.IsEnabled = settings.IsComplete;
        SignIn.IsChecked = desk.OpensAtSignIn;
        SystemLook.IsChecked = settings.Look == Look.System;
        LightLook.IsChecked = settings.Look == Look.Light;
        DarkLook.IsChecked = settings.Look == Look.Dark;
        Problem.Text = desk.Problem;
        ShowPreview();
    }

    private void ShowPreview()
    {
        var status = desk.Status;
        var elapsed = status.IsOn && status.OpenedAt is { } opened ? DateTimeOffset.UtcNow - opened : TimeSpan.Zero;
        Preview.Show(status.Mood ?? Mood.Working, desk.Settings.Name, elapsed);
        Preview.Opacity = status.IsOn ? 1 : 0.6;
    }

    private void Typed(object sender, TextChangedEventArgs e)
    {
        if (!IsInitialized) return;
        typing.Stop();
        typing.Start(); // Wait until they stop typing.
    }

    private void LeftBox(object sender, RoutedEventArgs e) => UseTyped();

    /// <summary>Keeps the last good name and number while something can't be right.</summary>
    internal void UseTyped()
    {
        typing.Stop();
        NameProblem.Text = Entry.NameProblem(NameBox);
        IdProblem.Text = Entry.IdProblem(IdBox);
        var name = NameProblem.Text.Length == 0 ? Entry.Name(NameBox) : desk.Settings.Name;
        var id = IdProblem.Text.Length == 0 ? Entry.Id(IdBox) : desk.Settings.ApplicationId;
        desk.Change(now => now with { Name = name, ApplicationId = id });
    }

    // Screen readers flip a switch without clicking it, so these listen for the change itself.
    private void PowerTurned(object sender, RoutedEventArgs e) => desk.Change(now => now with { On = Power.IsChecked == true });

    private void SignInTurned(object sender, RoutedEventArgs e)
    {
        if (SignIn.IsChecked != desk.OpensAtSignIn) desk.OpenAtSignIn(SignIn.IsChecked == true);
    }

    private void GuideTurned(object sender, RoutedEventArgs e) =>
        Guide.Visibility = GuideButton.IsChecked == true ? Visibility.Visible : Visibility.Collapsed;

    private void LookPicked(object sender, RoutedEventArgs e)
    {
        var look = sender == LightLook ? Look.Light : sender == DarkLook ? Look.Dark : Look.System;
        desk.Change(now => now with { Look = look });
    }

    private void QuitClicked(object sender, RoutedEventArgs e) => quit();
}
