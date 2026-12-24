// A tiny test runner: every test is a line in Program.cs.
using System;
using System.Collections;
using System.Diagnostics;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;

namespace ClaudePresence;

internal static class Check
{
    public static int Failed { get; private set; }
    public static int Passed { get; private set; }

    public static void Test(string name, Action body) => Test(name, () => { body(); return Task.CompletedTask; });

    public static void Test(string name, Func<Task> body)
    {
        try
        {
            if (!Task.Run(body).Wait(TimeSpan.FromSeconds(30))) throw new TimeoutException("Took too long");
            Passed++;
            Console.WriteLine($"ok    {name}");
        }
        catch (Exception error)
        {
            Failed++;
            Console.WriteLine($"FAIL  {name}\n      {(error is AggregateException { InnerException: { } inner } ? inner : error)}");
        }
    }

    public static void Equal(object? expected, object? actual)
    {
        var same = expected is IEnumerable a and not string && actual is IEnumerable b
            ? a.Cast<object>().SequenceEqual(b.Cast<object>())
            : Equals(expected, actual);
        if (!same) throw new Exception($"Expected {Show(expected)}, got {Show(actual)}");
    }

    public static void True(bool value, string what)
    {
        if (!value) throw new Exception(what);
    }

    public static async Task Until(Func<bool> happens, string what)
    {
        var clock = Stopwatch.StartNew();
        while (!happens())
        {
            if (clock.Elapsed > TimeSpan.FromSeconds(15)) throw new TimeoutException($"Never happened: {what}");
            await Task.Delay(10);
        }
    }

    public static async Task<Exception> Throws(Func<Task> body)
    {
        try { await body(); }
        catch (Exception error) { return error; }
        throw new Exception("Expected an error");
    }

    private static string Show(object? value) => value switch
    {
        null => "nothing",
        IEnumerable list and not string => $"[{string.Join(", ", list.Cast<object>())}]",
        _ => value.ToString(),
    };
}
