// The owner's choices, kept in one small file.
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;

namespace ClaudePresence;

internal enum Look { System, Light, Dark }

internal sealed record Settings
{
    public const int LongestName = 40, LongestLogo = 256;

    public string Name { get; init; } = "";
    public string ApplicationId { get; init; } = "";
    /// <summary>A link to the owner's own picture, or empty for the usual one.</summary>
    public string Logo { get; init; } = "";
    public bool On { get; init; }
    public Look Look { get; init; }
    public bool KnowsAboutTray { get; init; }
    public bool WelcomeSeen { get; init; }

    public bool IsComplete => IsName(Name) && IsApplicationId(ApplicationId);

    public static bool IsName(string text) =>
        text.Length is >= 1 and <= LongestName && text == text.Trim() && !text.Any(char.IsControl);

    public static bool IsApplicationId(string text) => Regex.IsMatch(text, @"^[0-9]{17,20}\z");

    /// <summary>An https link of up to 256 letters.</summary>
    public static bool IsLogo(string text) =>
        text.Length <= LongestLogo && !text.Any(char.IsWhiteSpace)
        && Uri.TryCreate(text, UriKind.Absolute, out var link) && link.Scheme == Uri.UriSchemeHttps && link.Host.Length > 0;

    public static Settings Load(string file)
    {
        try
        {
            var json = Json.ReadObject(File.ReadAllText(file));
            var name = json.Text("name") ?? "";
            var id = json.Text("applicationId") ?? "";
            var logo = json.Text("logo") ?? "";
            return new Settings
            {
                Name = IsName(name) ? name : "",
                ApplicationId = IsApplicationId(id) ? id : "",
                Logo = IsLogo(logo) ? logo : "",
                On = json.Get("on") is true,
                Look = Enum.TryParse(json.Text("look"), out Look look) && Enum.IsDefined(typeof(Look), look) ? look : Look.System,
                KnowsAboutTray = json.Get("knowsAboutTray") is true,
                WelcomeSeen = json.Get("welcomeSeen") is true,
            };
        }
        catch (Exception error) when (error is IOException or InvalidDataException or UnauthorizedAccessException or ArgumentException or InvalidOperationException)
        {
            return new Settings(); // No file yet, or a broken one: start with the short setup.
        }
    }

    /// <summary>Writes a second file first, so a crash can't leave half a file behind.</summary>
    public void Save(string file)
    {
        Directory.CreateDirectory(Path.GetDirectoryName(file)!);
        var fresh = file + ".new";
        File.WriteAllText(fresh, Json.Write(new Dictionary<string, object?>
        {
            ["name"] = Name,
            ["applicationId"] = ApplicationId,
            ["logo"] = Logo,
            ["on"] = On,
            ["look"] = Look.ToString(),
            ["knowsAboutTray"] = KnowsAboutTray,
            ["welcomeSeen"] = WelcomeSeen,
        }), new UTF8Encoding(false));
        if (File.Exists(file)) File.Replace(fresh, file, null);
        else File.Move(fresh, file);
    }
}
