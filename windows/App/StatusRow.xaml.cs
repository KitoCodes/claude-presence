// The headline and the sentence that say what is happening.
using System.Windows.Automation.Peers;
using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Shapes;

namespace ClaudePresence;

public partial class StatusRow : UserControl
{
    public StatusRow() => InitializeComponent();

    internal void Show(Status status)
    {
        // The shape tells the answer as well as the colour.
        Sign.Data = Geometry.Parse(status.State switch
        {
            State.On => "M7.5,13.5 L11.5,17.5 L18.5,9",
            State.Off => "M8,13 L18,13",
            State.Connecting => "M7.5,13 L7.51,13 M13,13 L13.01,13 M18.5,13 L18.51,13",
            State.ClaudeClosed or State.DiscordClosed => "M10,9 L10,17 M16,9 L16,17",
            State.NotSetUp => "M8,18 L9,14.5 L16,7.5 L18.5,10 L11.5,17 Z",
            _ => "M13,7 L13,13.5 M13,18.5 L13.01,18.5",
        });
        Round.SetResourceReference(Shape.FillProperty, status switch
        {
            { IsOn: true } => "Good",
            { State: State.NotSetUp } => "Link",
            { NeedsHelp: true } => "Bad",
            _ => "Edge",
        });
        if (Headline.Text == status.Headline) return;
        Headline.Text = status.Headline;
        Advice.Text = status.Advice;
        UIElementAutomationPeer.FromElement(Advice)?.RaiseAutomationEvent(AutomationEvents.LiveRegionChanged);
    }
}
