// The colours, the same as on the Mac, in light, dark and Windows' high contrast.
using System.Collections.Generic;
using System.Windows;
using System.Windows.Media;
using Microsoft.Win32;

namespace ClaudePresence;

internal static class Theme
{
    // Small text on these reads at 4.5 to 1 or better. White on Accent does not, so buttons use the darker Button.
    private static readonly Dictionary<string, string> LightColours = new()
    {
        ["Page"] = "#FAF6F1", ["Box"] = "#FFFFFF", ["Field"] = "#FFFFFF", ["Ink"] = "#2B211C", ["Muted"] = "#6B5D54", ["Line"] = "#E8DED4",
        ["Edge"] = "#8F8178", ["Accent"] = "#C4623D", ["Button"] = "#B9532F", ["ButtonOver"] = "#A34625", ["ButtonInk"] = "#FFFFFF",
        ["Link"] = "#A94824", ["Good"] = "#1F7A48", ["Bad"] = "#B3261E", ["Track"] = "#8F8178", ["Thumb"] = "#FFFFFF", ["Picked"] = "#FFFFFF",
    };

    private static readonly Dictionary<string, string> DarkColours = new()
    {
        ["Page"] = "#262320", ["Box"] = "#332F2B", ["Field"] = "#1D1A18", ["Ink"] = "#F5EEE7", ["Muted"] = "#B8ABA1", ["Line"] = "#403A35",
        ["Edge"] = "#9A8C82", ["Accent"] = "#C4623D", ["Button"] = "#B9532F", ["ButtonOver"] = "#A34625", ["ButtonInk"] = "#FFFFFF",
        ["Link"] = "#EE9C7D", ["Good"] = "#5BC98A", ["Bad"] = "#FF8F86", ["Track"] = "#7D7168", ["Thumb"] = "#FFFFFF", ["Picked"] = "#4A433D",
    };

    public static bool IsDark(Look look)
    {
        if (look != Look.System) return look == Look.Dark;
        using var key = Registry.CurrentUser.OpenSubKey(@"Software\Microsoft\Windows\CurrentVersion\Themes\Personalize");
        return key?.GetValue("AppsUseLightTheme") is 0;
    }

    public static void Apply(Application app, bool dark)
    {
        foreach (var colour in dark ? DarkColours : LightColours)
            app.Resources[colour.Key] = Brush((Color)ColorConverter.ConvertFromString(colour.Value));
        if (!SystemParameters.HighContrast) return;
        void Set(Color colour, params string[] names)
        {
            foreach (var name in names) app.Resources[name] = Brush(colour);
        }
        Set(SystemColors.WindowColor, "Page", "Box", "Field", "Thumb");
        Set(SystemColors.WindowTextColor, "Ink", "Muted", "Line", "Edge", "Bad", "Good", "Track");
        Set(SystemColors.HighlightColor, "Accent", "Button", "ButtonOver", "Picked");
        Set(SystemColors.HighlightTextColor, "ButtonInk");
        Set(SystemColors.HotTrackColor, "Link");
    }

    private static SolidColorBrush Brush(Color colour)
    {
        var brush = new SolidColorBrush(colour);
        brush.Freeze();
        return brush;
    }
}
