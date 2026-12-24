// What someone typed, tidied up, and what to say when it can't be right.
using System.Linq;
using System.Windows.Controls;

namespace ClaudePresence;

internal static class Entry
{
    public static string Name(TextBox box) => box.Text.Trim();

    /// <summary>Copying can bring spaces or line ends along.</summary>
    public static string Id(TextBox box) => string.Concat(box.Text.Where(letter => !char.IsWhiteSpace(letter)));

    public static string NameProblem(TextBox box) =>
        Settings.IsName(Name(box)) ? "" : $"A name has 1 to {Settings.LongestName} letters.";

    public static string IdProblem(TextBox box)
    {
        var id = Id(box);
        if (Settings.IsApplicationId(id)) return "";
        if (id.Length == 0) return "Paste your Application ID here.";
        return id.All(letter => letter is >= '0' and <= '9')
            ? $"An Application ID has 17 to 20 digits. This one has {id.Length}."
            : "An Application ID has only digits, 17 to 20 of them.";
    }
}
