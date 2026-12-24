// The live preview of the card, laid out like Discord's.
using System;
using System.Windows.Automation;
using System.Windows.Controls;

namespace ClaudePresence;

public partial class CardView : UserControl
{
    public CardView() => InitializeComponent();

    internal void Show(Mood mood, string name, TimeSpan elapsed)
    {
        Words.Text = Card.Words(mood, name);
        Time.Text = Card.Elapsed(elapsed);
        AutomationProperties.SetName(this, $"Preview of the card: {Words.Text}");
    }
}
