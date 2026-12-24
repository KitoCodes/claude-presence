// What someone typed, tidied up, and what to say when it can't be right.
using System;
using System.Linq;
using System.Windows.Controls;

namespace ClaudePresence;

internal static class Entry
{
    public static string Name(TextBox box) => string.Join(" ", box.Text.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries));

    /// <summary>Copying can bring spaces or line ends along.</summary>
    public static string Id(TextBox box) => string.Concat(box.Text.Where(letter => !char.IsWhiteSpace(letter)));

    public static string Logo(TextBox box) => box.Text.Trim();

    // An empty box isn't a mistake. "Almost ready" says what is missing.
    public static string NameProblem(TextBox box) =>
        Name(box) is var name && (name.Length == 0 || Settings.IsName(name)) ? "" : "A name has 1 to 40 letters.";

    public static string IdProblem(TextBox box) =>
        Id(box) is var id && (id.Length == 0 || Settings.IsApplicationId(id)) ? "" : "It has 17 to 20 digits, and nothing else.";

    public static string LogoProblem(TextBox box) =>
        Logo(box) is var logo && (logo.Length == 0 || Settings.IsLogo(logo)) ? "" : "Use a link to a picture that starts with https://";
}
