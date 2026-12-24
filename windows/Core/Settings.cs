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
    public const int LongestName = 40;

    public string Name { get; init; } = "";
    public string ApplicationId { get; init; } = "";
    public bool On { get; init; }
    public Look Look { get; init; }
    public bool KnowsAboutTray { get; init; }

    public bool IsComplete => IsName(Name) && IsApplicationId(ApplicationId);

    public static bool IsName(string text) =>
        text.Length is >= 1 and <= LongestName && text == text.Trim() && !text.Any(char.IsControl);

    public static bool IsApplicationId(string text) => Regex.IsMatch(text, @"^[0-9]{17,20}\z");

    public static Settings Load(string file)
    {
        try
        {
            var json = Json.ReadObject(File.ReadAllText(file));
            var name = json.Text("name") ?? "";
            var id = json.Text("applicationId") ?? "";
            return new Settings
            {
                Name = IsName(name) ? name : "",
                ApplicationId = IsApplicationId(id) ? id : "",
                On = json.Get("on") is true,
                Look = Enum.TryParse(json.Text("look"), out Look look) && Enum.IsDefined(typeof(Look), look) ? look : Look.System,
                KnowsAboutTray = json.Get("knowsAboutTray") is true,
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
            ["on"] = On,
            ["look"] = Look.ToString(),
            ["knowsAboutTray"] = KnowsAboutTray,
        }), new UTF8Encoding(false));
        if (File.Exists(file)) File.Replace(fresh, file, null);
        else File.Move(fresh, file);
    }
}
