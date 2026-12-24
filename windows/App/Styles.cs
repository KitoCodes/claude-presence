// Loads Styles.xaml, which gives buttons, boxes and texts their looks.
using System;
using System.Windows;

namespace ClaudePresence;

internal static class Styles
{
    public static void Load(Application app) => app.Resources.MergedDictionaries.Add(new ResourceDictionary
    {
        Source = new Uri("/Claude-Presence;component/Styles.xaml", UriKind.Relative),
    });
}
