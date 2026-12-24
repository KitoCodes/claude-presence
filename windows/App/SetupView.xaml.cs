// The first start: your name, your number, and on.
using System;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Input;

namespace ClaudePresence;

public partial class SetupView : UserControl
{
    private readonly Desk desk;
    private readonly Action done;
    private int step;

    internal SetupView(Desk desk, Action done)
    {
        this.desk = desk;
        this.done = done;
        InitializeComponent();
        NameBox.Text = desk.Settings.Name;
        IdBox.Text = desk.Settings.ApplicationId;
        Loaded += (_, _) => FocusStep();
        Go(0);
    }

    internal void Go(int next)
    {
        step = next;
        NameStep.Visibility = Seen(0);
        IdStep.Visibility = Seen(1);
        LastStep.Visibility = Seen(2);
        BackButton.Visibility = step > 0 ? Visibility.Visible : Visibility.Collapsed;
        NextButton.Content = step < 2 ? "_Next" : "_Turn on the card";
        Progress.Text = $"Step {step + 1} of 3";
        Summary.Text = $"Nice to meet you, {Entry.Name(NameBox)}. The card shows up on your profile while Discord and Claude Code are both open on this PC.";
        ShowPreview();
        FocusStep();
    }

    private Visibility Seen(int number) => step == number ? Visibility.Visible : Visibility.Collapsed;

    private void FocusStep()
    {
        if (!IsLoaded) return;
        UpdateLayout();
        Keyboard.Focus(step == 0 ? NameBox : step == 1 ? IdBox : NextButton);
    }

    private void ShowPreview()
    {
        var name = Entry.Name(NameBox);
        Preview.Show(step < 2 ? Mood.Waiting : Mood.Working, name.Length > 0 ? name : "you", TimeSpan.Zero);
    }

    private void Typed(object sender, TextChangedEventArgs e)
    {
        if (!IsInitialized) return;
        NameProblem.Text = IdProblem.Text = "";
        ShowPreview();
    }

    internal void NextClicked(object sender, RoutedEventArgs e)
    {
        if (step == 0)
        {
            NameProblem.Text = Entry.NameProblem(NameBox);
            if (NameProblem.Text.Length == 0) Go(1);
        }
        else if (step == 1)
        {
            IdProblem.Text = Entry.IdProblem(IdBox);
            if (IdProblem.Text.Length == 0) Go(2);
        }
        else
        {
            var (name, id) = (Entry.Name(NameBox), Entry.Id(IdBox));
            if (SignIn.IsChecked != desk.OpensAtSignIn) desk.OpenAtSignIn(SignIn.IsChecked == true);
            desk.Change(now => now with { Name = name, ApplicationId = id, On = true });
            done();
        }
    }

    private void BackClicked(object sender, RoutedEventArgs e) => Go(step - 1);
}
