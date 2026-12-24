// The icon by the clock. Its shape says how things are: a full dot, a ring, or an exclamation mark.
using System;
using System.Drawing;
using System.Reflection;
using System.Windows.Forms;

namespace ClaudePresence;

internal sealed class Tray : IDisposable
{
    private readonly Icon on = Draw("tray-on.ico"), resting = Draw("tray-resting.ico"), help = Draw("tray-help.ico");
    private readonly NotifyIcon icon;
    private readonly ToolStripMenuItem line, card;

    public Tray(Action open, Action<bool> turn, Action quit)
    {
        line = new ToolStripMenuItem { Enabled = false };
        card = new ToolStripMenuItem("Show my card on Discord") { CheckOnClick = true };
        card.Click += (_, _) => turn(card.Checked);
        var menu = new ContextMenuStrip();
        menu.Items.Add(line);
        menu.Items.Add(new ToolStripSeparator());
        var first = menu.Items.Add("Open Claude Presence", null, (_, _) => open());
        first.Font = new Font(first.Font, FontStyle.Bold);
        menu.Items.Add(card);
        menu.Items.Add(new ToolStripSeparator());
        menu.Items.Add("Quit", null, (_, _) => quit());

        icon = new NotifyIcon { Icon = resting, ContextMenuStrip = menu, Visible = true };
        icon.MouseClick += (_, click) => { if (click.Button == MouseButtons.Left) open(); };
        icon.BalloonTipClicked += (_, _) => open();
    }

    private static Icon Draw(string name)
    {
        using var stream = Assembly.GetExecutingAssembly().GetManifestResourceStream(name)!;
        return new Icon(stream, SystemInformation.SmallIconSize);
    }

    public void Update(Settings settings, Status status)
    {
        line.Text = status.Headline;
        card.Checked = settings.On;
        icon.Icon = status.IsOn ? on : status.NeedsHelp ? help : resting;
        icon.Text = $"Claude Presence: {status.Headline}"; // Windows allows 63 letters.
    }

    public void SayStillHere() => icon.ShowBalloonTip(
        5000, "I'm still here", "You find me by the clock. If you don't see my icon, press the small arrow there. Right-click it to quit.", ToolTipIcon.None);

    public void Dispose()
    {
        icon.Visible = false;
        icon.Dispose();
        foreach (var picture in new[] { on, resting, help }) picture.Dispose();
    }
}
