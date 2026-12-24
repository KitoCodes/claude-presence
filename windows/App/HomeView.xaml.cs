// The everyday page: the card, what is happening, and the few things you can change.
using System;
using System.Windows;
using System.Windows.Controls;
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
        LogoBox.Text = desk.Settings.Logo;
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
        Band.SetResourceReference(BackgroundProperty, status.IsOn ? "Live" : "Resting");
        Caption.Text = status.IsOn ? "What your friends see" : "An example. Friends see nothing right now.";
        OwnLogo.Visibility = settings.Logo.Length > 0 ? Visibility.Visible : Visibility.Collapsed;
        Now.Show(status);
        Power.IsChecked = settings.On;
        SignIn.IsChecked = desk.OpensAtSignIn;
        SystemLook.IsChecked = settings.Look == Look.System;
        LightLook.IsChecked = settings.Look == Look.Light;
        DarkLook.IsChecked = settings.Look == Look.Dark;
        Problem.Text = desk.Problem;
        ShowPreview();
    }

    private void ShowPreview()
    {
        var (name, status) = (desk.Settings.Name.Length > 0 ? desk.Settings.Name : "Ana", desk.Status);
        if (status is { IsOn: true, Mood: { } mood, OpenedAt: { } opened }) Preview.Show(mood, name, DateTimeOffset.UtcNow - opened);
        else Preview.Show(Mood.Working, name, TimeSpan.FromSeconds(754));
    }

    private void Typed(object sender, TextChangedEventArgs e)
    {
        if (!IsInitialized) return;
        LogoExample.Visibility = LogoBox.Text.Length == 0 ? Visibility.Visible : Visibility.Collapsed;
        typing.Stop();
        typing.Start(); // Wait until they stop typing.
    }

    private void LeftBox(object sender, RoutedEventArgs e) => UseTyped();

    /// <summary>Keeps the last good words while something can't be right.</summary>
    internal void UseTyped()
    {
        typing.Stop();
        NameProblem.Text = Entry.NameProblem(NameBox);
        IdProblem.Text = Entry.IdProblem(IdBox);
        LogoProblem.Text = Entry.LogoProblem(LogoBox);
        var (name, id, logo) = (Entry.Name(NameBox), Entry.Id(IdBox), Entry.Logo(LogoBox));
        desk.Change(now => now with
        {
            Name = Settings.IsName(name) ? name : now.Name,
            ApplicationId = Settings.IsApplicationId(id) ? id : now.ApplicationId,
            Logo = LogoProblem.Text.Length == 0 ? logo : now.Logo,
        });
    }

    // Screen readers flip a switch without clicking it, so these listen for the change itself.
    private void PowerTurned(object sender, RoutedEventArgs e)
    {
        if (Power.IsChecked == desk.Settings.On) return;
        UseTyped();
        desk.Change(now => now with { On = Power.IsChecked == true });
    }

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
