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

            foreach (Mood mood in Enum.GetValues(typeof(Mood))) Page($"window-{mood.ToString().ToLowerInvariant()}", Home(ana, On(mood)));
            foreach (State state in Enum.GetValues(typeof(State)))
            {
                if (state != State.On) Page($"window-{state.ToString().ToLowerInvariant()}", Home(ana with { On = state != State.Off }, new Status(state)));
            }
            Page("window-long-name", Home(ana with { Name = "Maximiliana Konstantina von Hohenzollern", Logo = "https://example.com/my-own-logo.png" }, On(Mood.Swarming)));

            var mistakes = Home(ana, On(Mood.Working));
            mistakes.NameBox.Text = new string('a', 41);
            mistakes.IdBox.Text = "12345";
            mistakes.LogoBox.Text = "my picture";
            mistakes.UseTyped();
            mistakes.GuideButton.IsChecked = true;
            Page("window-mistakes-and-guide", mistakes);

            var welcome = new WelcomeView(DeskWith(new Settings { Look = look }, new Status(State.ClaudeClosed)), () => { });
            Page("welcome-hello", welcome);
            welcome.Go(1);
            Page("welcome-name-empty", welcome);
            welcome.NameBox.Text = new string('a', 41);
            Page("welcome-name-mistake", welcome);
            welcome.NameBox.Text = "Ana";
            Page("welcome-name", welcome);
            welcome.Go(2);
            welcome.IdBox.Text = "my number";
            Page("welcome-id-mistake", welcome);
            welcome.IdBox.Text = " 123456789012345678 ";
            Page("welcome-id", welcome);
            welcome.Go(3);
            Page("welcome-switch", welcome);
            var ready = new WelcomeView(DeskWith(ana, On(Mood.Working)), () => { });
            ready.Go(3);
            Page("welcome-on", ready);

            foreach (var mood in Enum.GetValues(typeof(Mood)).Cast<Mood>())
            {
                var card = new CardView();
                card.Show(mood, "Ana", TimeSpan.FromSeconds(754));
                Page($"card-{mood.ToString().ToLowerInvariant()}", card);
            }
        }
        return 0;
    }

    private static Status On(Mood mood) => new(State.On, mood, DateTimeOffset.UtcNow.AddSeconds(-754));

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
