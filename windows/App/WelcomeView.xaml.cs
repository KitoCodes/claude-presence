// Shown once, the first time Claude Presence opens: hello, your name, your number, and the switch.
using System;
using System.Windows;
using System.Windows.Automation;
using System.Windows.Controls;
using System.Windows.Input;
using System.Windows.Shapes;

namespace ClaudePresence;

public partial class WelcomeView : UserControl
{
    private readonly Desk desk;
    private readonly Action done;
    private readonly StackPanel[] pages;
    private int page;

    internal WelcomeView(Desk desk, Action done)
    {
        this.desk = desk;
        this.done = done;
        InitializeComponent();
        pages = new[] { HelloPage, NamePage, IdPage, SwitchPage };
        foreach (var _ in pages) Dots.Children.Add(new Ellipse { Width = 7, Height = 7, Margin = new Thickness(3.5, 0, 3.5, 0) });
        NameBox.Text = desk.Settings.Name;
        IdBox.Text = desk.Settings.ApplicationId;
        Loaded += (_, _) => { desk.Changed += Refresh; Focus(page); };
        Unloaded += (_, _) => desk.Changed -= Refresh;
        Go(0);
    }

    internal void Go(int next)
    {
        UseTyped();
        page = next;
        for (var i = 0; i < pages.Length; i++)
        {
            pages[i].Visibility = i == page ? Visibility.Visible : Visibility.Collapsed;
            ((Ellipse)Dots.Children[i]).SetResourceReference(Shape.FillProperty, i == page ? "Ink" : "Line");
        }
        AutomationProperties.SetName(Dots, $"Page {page + 1} of {pages.Length}");
        BackButton.Visibility = page > 0 ? Visibility.Visible : Visibility.Collapsed;
        SkipButton.Visibility = page < pages.Length - 1 ? Visibility.Visible : Visibility.Collapsed;
        NextButton.Content = page < pages.Length - 1 ? "_Continue" : "_Done";
        Refresh();
        Focus(page);
    }

    private void Focus(int number)
    {
        if (!IsLoaded) return;
        UpdateLayout();
        Keyboard.Focus(number == 1 ? NameBox : number == 2 ? IdBox : NextButton);
    }

    internal void Refresh()
    {
        var name = Entry.Name(NameBox);
        Preview.Show(Mood.Waiting, Settings.IsName(name) ? name : "Ana", TimeSpan.FromSeconds(754));
        NameHelp.SetResourceReference(ForegroundProperty, Entry.NameProblem(NameBox).Length > 0 ? "Bad" : "Muted");
        IdHelp.SetResourceReference(ForegroundProperty, Entry.IdProblem(IdBox).Length > 0 ? "Bad" : "Muted");
        NextButton.IsEnabled = page switch
        {
            1 => Settings.IsName(name),
            2 => Settings.IsApplicationId(Entry.Id(IdBox)),
            _ => true,
        };
        Power.IsChecked = desk.Settings.On;
        SignIn.IsChecked = desk.OpensAtSignIn;
        Problem.Text = desk.Problem;
        Now.Show(desk.Status);
    }

    private void Typed(object sender, TextChangedEventArgs e)
    {
        if (IsInitialized && NextButton.Content != null) Refresh();
    }

    private void UseTyped()
    {
        var (name, id) = (Entry.Name(NameBox), Entry.Id(IdBox));
        desk.Change(now => now with
        {
            Name = Settings.IsName(name) ? name : now.Name,
            ApplicationId = Settings.IsApplicationId(id) ? id : now.ApplicationId,
        });
    }

    private void NextClicked(object sender, RoutedEventArgs e)
    {
        if (page < pages.Length - 1) Go(page + 1);
        else done();
    }

    private void BackClicked(object sender, RoutedEventArgs e) => Go(page - 1);

    private void SkipClicked(object sender, RoutedEventArgs e)
    {
        UseTyped();
        done();
    }

    // Screen readers flip a switch without clicking it, so these listen for the change itself.
    private void PowerTurned(object sender, RoutedEventArgs e) => desk.Change(now => now with { On = Power.IsChecked == true });

    private void SignInTurned(object sender, RoutedEventArgs e)
    {
        if (SignIn.IsChecked != desk.OpensAtSignIn) desk.OpenAtSignIn(SignIn.IsChecked == true);
    }
}
