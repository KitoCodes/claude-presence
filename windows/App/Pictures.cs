// Draws the real views in every state, so a person can check how they look. Not used by the app itself.
using System;
using System.IO;
using System.Linq;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Media.Imaging;
using System.Windows.Threading;

namespace ClaudePresence;

internal static class Pictures
{
    private const double Width = 440, Scale = 2;
    private static readonly Settings Ana = new() { Name = "Ana", ApplicationId = "123456789012345678", On = true, Look = Look.Light };

    public static int Draw(string folder)
    {
        Directory.CreateDirectory(folder);
        var app = new Application();
        Styles.Load(app);
        foreach (var look in new[] { Look.Light, Look.Dark })
        {
            Theme.Apply(app, Theme.IsDark(look));
            var ana = Ana with { Look = look };
            void Page(string name, FrameworkElement view) => Save(view, Path.Combine(folder, $"{name}-{look.ToString().ToLowerInvariant()}.png"));

            foreach (var (name, status) in new (string, Status)[]
            {
                ("home-working", On(Mood.Working, 754)),
                ("home-waiting", On(Mood.Waiting, 1208)),
                ("home-swarming", On(Mood.Swarming, 5025)),
                ("home-discord-closed", new Status(State.DiscordClosed, Mood.Working)),
                ("home-unknown-number", new Status(State.UnknownId, Mood.Working)),
                ("home-claude-closed", new Status(State.ClaudeClosed)),
                ("home-kept-out", new Status(State.DiscordKeptOut)),
                ("home-refused", new Status(State.Refused, Mood.Working, null, "child \"activity\" fails")),
                ("home-trouble", new Status(State.Trouble, null, null, "Discord did not answer.")),
                ("home-checking", new Status(State.Checking, Mood.Working)),
            }) Page(name, Home(ana, status));

            Page("home-off", Home(ana with { On = false }, new Status(State.Off, Mood.Working)));
            Page("home-long-name", Home(ana with { Name = new string('W', Settings.LongestName) }, On(Mood.Swarming, 754)));

            var mistakes = Home(ana, On(Mood.Working, 754));
            mistakes.NameBox.Text = " ";
            mistakes.IdBox.Text = "12345";
            mistakes.UseTyped();
            mistakes.GuideButton.IsChecked = true;
            mistakes.GuideClicked(mistakes, new RoutedEventArgs());
            Page("home-mistakes-and-guide", mistakes);

            var setup = new SetupView(DeskWith(new Settings { Look = look }, new Status(State.NotSetUp)), () => { });
            Page("setup-1", setup);
            setup.NextClicked(setup, new RoutedEventArgs());
            Page("setup-1-mistake", setup);
            setup.NameBox.Text = "Ana";
            setup.NextClicked(setup, new RoutedEventArgs());
            Page("setup-2", setup);
            setup.IdBox.Text = "my number";
            setup.NextClicked(setup, new RoutedEventArgs());
            Page("setup-2-mistake", setup);
            setup.IdBox.Text = " 123456789012345678 ";
            setup.NextClicked(setup, new RoutedEventArgs());
            Page("setup-3", setup);

            foreach (var mood in Enum.GetValues(typeof(Mood)).Cast<Mood>())
            {
                var card = new CardView();
                card.Show(mood, "Ana", TimeSpan.FromSeconds(754));
                Page($"card-{mood.ToString().ToLowerInvariant()}", card);
            }
        }
        return 0;
    }

    private static Status On(Mood mood, int seconds) => new(State.On, mood, DateTimeOffset.UtcNow.AddSeconds(-seconds));

    private static Desk DeskWith(Settings settings, Status status)
    {
        var desk = new Desk(settings, _ => { }, () => true, _ => { });
        desk.Update(status);
        return desk;
    }

    private static HomeView Home(Settings settings, Status status) => new(DeskWith(settings, status), () => { });

    private static void Save(FrameworkElement view, string file)
    {
        // The same surroundings as in MainWindow.
        var page = new Border { Child = view, Width = Width, UseLayoutRounding = true };
        page.SetResourceReference(Border.BackgroundProperty, "Page");
        System.Windows.Documents.TextElement.SetFontFamily(page, new FontFamily("Segoe UI Variable Text, Segoe UI"));
        page.Measure(new Size(Width, double.PositiveInfinity));
        page.Arrange(new Rect(page.DesiredSize));
        page.UpdateLayout();
        page.Dispatcher.Invoke(() => { }, DispatcherPriority.ContextIdle);

        var bitmap = new RenderTargetBitmap((int)(page.ActualWidth * Scale), (int)(page.ActualHeight * Scale), 96 * Scale, 96 * Scale, PixelFormats.Pbgra32);
        bitmap.Render(page);
        page.Child = null; // So the next picture can use the same view.
        var png = new PngBitmapEncoder();
        png.Frames.Add(BitmapFrame.Create(bitmap));
        using var stream = File.Create(file);
        png.Save(stream);
    }
}
