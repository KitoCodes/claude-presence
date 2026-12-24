// How to get a Discord Application ID.
using System;
using System.ComponentModel;
using System.Diagnostics;
using System.Windows;
using System.Windows.Controls;

namespace ClaudePresence;

public partial class IdGuide : UserControl
{
    private const string Page = "https://discord.com/developers/applications";

    public IdGuide() => InitializeComponent();

    private void OpenPageClicked(object sender, RoutedEventArgs e)
    {
        try
        {
            using var _ = Process.Start(new ProcessStartInfo(Page) { UseShellExecute = true });
            Problem.Text = "";
        }
        catch (Exception error) when (error is Win32Exception or InvalidOperationException)
        {
            Problem.Text = $"I couldn't open your browser. Go to {Page}";
        }
    }
}
