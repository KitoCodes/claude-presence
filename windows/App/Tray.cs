// The icon by the clock.
using System;
using System.Drawing;
using System.Reflection;
using System.Windows.Forms;

namespace ClaudePresence;

internal sealed class Tray : IDisposable
{
    private readonly Icon picture;
    private readonly NotifyIcon icon;
    private readonly ToolStripMenuItem line, card;

    public Tray(Action open, Action<bool> turn, Action quit)
    {
        using var stream = Assembly.GetExecutingAssembly().GetManifestResourceStream("app.ico")!;
        picture = new Icon(stream, SystemInformation.SmallIconSize);

        line = new ToolStripMenuItem { Enabled = false };
        card = new ToolStripMenuItem("Show the card") { CheckOnClick = true };
        card.Click += (_, _) => turn(card.Checked);
        var menu = new ContextMenuStrip();
        menu.Items.Add(line);
        menu.Items.Add(new ToolStripSeparator());
        var first = menu.Items.Add("Open Claude Presence", null, (_, _) => open());
        first.Font = new Font(first.Font, FontStyle.Bold);
        menu.Items.Add(card);
        menu.Items.Add(new ToolStripSeparator());
        menu.Items.Add("Quit", null, (_, _) => quit());

        icon = new NotifyIcon { Icon = picture, ContextMenuStrip = menu, Visible = true };
        icon.MouseClick += (_, click) => { if (click.Button == MouseButtons.Left) open(); };
        icon.BalloonTipClicked += (_, _) => open();
    }

    public void Update(Settings settings, Status status)
    {
        line.Text = status.Title;
        card.Checked = settings.On;
        card.Enabled = settings.IsComplete;
        icon.Text = $"Claude Presence: {status.Title}"; // Windows allows 63 letters.
    }

    public void SayStillHere() => icon.ShowBalloonTip(
        5000, "Claude Presence is still on", "It lives by the clock. If you don't see it, press the small arrow there. Right-click it to quit.", ToolTipIcon.None);

    public void Dispose()
    {
        icon.Visible = false;
        icon.Dispose();
        picture.Dispose();
    }
}
