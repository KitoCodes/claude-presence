// Reads and writes JSON with what Windows already has.
using System.Collections.Generic;
using System.IO;
using System.Web.Script.Serialization;

namespace ClaudePresence;

internal static class Json
{
    public static string Write(object value) => new JavaScriptSerializer().Serialize(value);

    /// <summary>Throws when the text isn't one JSON object.</summary>
    public static IDictionary<string, object?> ReadObject(string text) =>
        new JavaScriptSerializer().DeserializeObject(text) as IDictionary<string, object?>
        ?? throw new InvalidDataException("This is not a JSON object");

    public static object? Get(this IDictionary<string, object?> json, string key) =>
        json.TryGetValue(key, out var value) ? value : null;

    public static string? Text(this IDictionary<string, object?> json, string key) => json.Get(key) as string;

    public static long? Number(this IDictionary<string, object?> json, string key) => json.Get(key) switch
    {
        int number => number,
        long number => number,
        decimal number when number > long.MinValue && number < long.MaxValue => (long)number,
        _ => null,
    };
}
