// Run with: dotnet run --project windows/Tests
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using ClaudePresence;
using static ClaudePresence.Check;

var now = new DateTimeOffset(2026, 12, 24, 12, 0, 0, TimeSpan.Zero);
var start = now.AddHours(-2).ToFileTime();
const string desktopPath = @"C:\Program Files\WindowsApps\Claude_6.28899.6.0_x64__pzs8sxrjxfjjc\app\Claude.exe";
var chat = new RunningProgram("claude", start, @"C:\Users\ana\.local\bin\claude.exe");
var app = new RunningProgram("Claude", start, desktopPath);
Session Chat(string? status, double minutesAgo = 0, long pid = 2) =>
    new(pid, status, now.AddMinutes(-minutesAgo).ToUnixTimeMilliseconds(), start.ToString(), "win32:pc");
Mood? Decide(IEnumerable<Session> sessions, params (long, RunningProgram)[] programs) =>
    Claude.Look(sessions, programs.ToDictionary(one => one.Item1, one => one.Item2), now);

// What Claude is doing

Test("busy means working, everything else means your turn", () =>
{
    Equal(Mood.Working, Decide(new[] { Chat("busy", 300) }, (2, chat)));
    foreach (var status in new[] { "idle", "waiting", "shell", null }) Equal(Mood.Waiting, Decide(new[] { Chat(status) }, (2, chat)));
});
Test("two busy chats at once are a swarm", () =>
{
    Equal(Mood.Working, Decide(new[] { Chat("busy"), Chat("idle", 0, 3) }, (2, chat), (3, chat)));
    Equal(Mood.Swarming, Decide(new[] { Chat("busy"), Chat("busy", 0, 3) }, (2, chat), (3, chat)));
});
Test("nothing shows when Claude is closed or a terminal was forgotten for an hour", () =>
{
    Equal(null, Decide(new Session[0]));
    Equal(null, Decide(new[] { Chat("busy") }));
    Equal(Mood.Waiting, Decide(new[] { Chat("idle", 59) }, (2, chat)));
    Equal(null, Decide(new[] { Chat("idle", 61) }, (2, chat)));
    Equal(null, Decide(new[] { Chat("idle") with { StatusUpdatedAt = null } }, (2, chat)));
});
Test("the open Claude app keeps the card up, Claude Code's own program does not", () =>
{
    Equal(Mood.Waiting, Decide(new Session[0], (1, app)));
    Equal(Mood.Waiting, Decide(new[] { Chat("idle", 61) }, (1, app), (2, chat)));
    Equal(null, Decide(new Session[0], (2, chat)));
    Equal(false, Claude.IsDesktopApp(@"C:\Users\ana\AppData\Roaming\Claude\claude-code\2.1.357\claude.exe"));
    Equal(false, Claude.IsDesktopApp(@"C:\Program Files\WindowsApps\Claude_1.0.0.0_x64__somebodyelse\app\claude.exe"));
    Equal(false, Claude.IsDesktopApp(null));
});
Test("start times match within two seconds, whatever the last digits", () =>
{
    Session Started(string? procStart) => Chat("busy") with { ProcStart = procStart };
    var real = new RunningProgram("claude", 134425459321775970, null);
    Equal(Mood.Working, Decide(new[] { Started("134425459321775976") }, (2, real)));
    Equal(Mood.Working, Decide(new[] { Started("134425459341775970") }, (2, real)));
    Equal(null, Decide(new[] { Started("134425459341775971") }, (2, real)));
    foreach (var unreadable in new[] { "Wed Dec 23 10:00:00 2026", "", null }) Equal(Mood.Working, Decide(new[] { Started(unreadable) }, (2, real)));
    Equal(Mood.Working, Decide(new[] { Started("1") }, (2, real with { Started = null })));
});
Test("a reused process number is not Claude", () =>
{
    Equal(null, Decide(new[] { Chat("busy") }, (2, chat with { Name = "notepad" })));
    Equal(null, Decide(new[] { Chat("busy") }, (2, chat with { Started = now.ToFileTime() })));
});
Test("chats inside WSL are left out", () =>
{
    Equal(null, Decide(new[] { Chat("busy") with { PidDomain = "linux:pc" } }, (2, chat)));
    Equal(Mood.Working, Decide(new[] { Chat("busy") with { PidDomain = null } }, (2, chat)));
});
Test("reads only the numbered files, and skips broken ones", () => InFolder(folder =>
{
    File.WriteAllText(Path.Combine(folder, "5488.json"), @"{""pid"":5488,""sessionId"":""x"",""cwd"":""C:\\Secret"",""procStart"":""134425459321775976"",""pidDomain"":""win32:pc"",""status"":""busy"",""statusUpdatedAt"":1798072332871}");
    File.WriteAllText(Path.Combine(folder, "7.json"), "{\"pid\":7,");
    File.WriteAllText(Path.Combine(folder, "8.json"), "");
    File.WriteAllText(Path.Combine(folder, "9.json"), "[]");
    File.WriteAllText(Path.Combine(folder, "5488.abc.key"), "secret");
    // Held open by nobody else: reading either of these would fail the test.
    using var token = new FileStream(Path.Combine(folder, "5488.abc.json"), FileMode.Create, FileAccess.Write, FileShare.None);
    Equal(new[] { new Session(5488, "busy", 1798072332871, "134425459321775976", "win32:pc") }, Claude.ReadSessions(folder));
    Equal(new Session[0], Claude.ReadSessions(Path.Combine(folder, "missing")));
}));
Test("Windows gives a real program's start time and path", () =>
{
    using var me = Process.GetCurrentProcess();
    var found = Programs.Describe(me.Id, me.ProcessName);
    True(Math.Abs(found.Started!.Value - me.StartTime.ToFileTimeUtc()) < TimeSpan.FromSeconds(1).Ticks, "Wrong start time");
    Equal(me.MainModule!.FileName.ToLowerInvariant(), found.Path!.ToLowerInvariant());
    True(Programs.NamedClaude().Values.All(program => program.Name.StartsWith("claude", StringComparison.OrdinalIgnoreCase)), "Found another program");
});

// The card

Test("the card has three lines, and says only that Claude is working, never on what", () =>
{
    Equal("Claude is working", Card.Words(Mood.Working, "Ana"));
    Equal("Ana is swarming agents in Claude", Card.Words(Mood.Swarming, "Ana"));
    Equal("Claude is waiting for Ana", Card.Words(Mood.Waiting, "Ana"));
    Equal(
        @"{""name"":""Claude"",""details"":""Claude is working"",""assets"":{""large_image"":""https://raw.githubusercontent.com/KitoCodes/claude-presence/main/docs/icon.png?v=2"",""large_text"":""Claude Code""},""timestamps"":{""start"":" + now.ToUnixTimeMilliseconds() + @"},""instance"":false}",
        Json.Write(Card.Activity(Mood.Working, "Ana", "", now)));
});
Test("time is written like Discord writes it", () =>
{
    Equal("0:00", Card.Elapsed(TimeSpan.FromSeconds(-5)));
    Equal("12:34", Card.Elapsed(TimeSpan.FromSeconds(754)));
    Equal("4:05", Card.Elapsed(TimeSpan.FromSeconds(245)));
    Equal("1:02:03", Card.Elapsed(TimeSpan.FromSeconds(3723)));
    Equal("30:00:00", Card.Elapsed(TimeSpan.FromHours(30)));
});

// The choices

Test("a logo is an https link of up to 256 letters", () =>
{
    foreach (var good in new[] { "https://a.b/c.png", "https://a.b/" + new string('c', 244) }) True(Settings.IsLogo(good), good);
    foreach (var bad in new[] { "", "http://a.b/c.png", "file:///c:/a.png", "https://", "a.b/c.png", "https://a.b/my pic.png", "https://a.b/" + new string('c', 245) }) True(!Settings.IsLogo(bad), bad);
});
Test("names have 1 to 40 letters and numbers have 17 to 20 digits", () =>
{
    foreach (var good in new[] { "A", "Ana Lee", "ქეთი", new string('a', 40) }) True(Settings.IsName(good), good);
    foreach (var bad in new[] { "", " ", " Ana", new string('a', 41), "A\nB" }) True(!Settings.IsName(bad), bad);
    foreach (var good in new[] { new string('1', 17), new string('1', 20) }) True(Settings.IsApplicationId(good), good);
    foreach (var bad in new[] { "", new string('1', 16), new string('1', 21), "12345678901234567a", "123456789012345678\n", new string('١', 18) }) True(!Settings.IsApplicationId(bad), bad);
});
Test("choices survive saving, and a broken file starts over", () => InFolder(folder =>
{
    var file = Path.Combine(folder, "new folder", "settings.json");
    Equal(new Settings(), Settings.Load(file));
    var mine = new Settings { Name = "Ana \"ქ\" & Bo", ApplicationId = "123456789012345678", On = true, Look = Look.Dark, Logo = "https://a.b/c.png", KnowsAboutTray = true, WelcomeSeen = true };
    mine.Save(file);
    (mine with { On = false }).Save(file);
    Equal(mine with { On = false }, Settings.Load(file));
    Equal(1, Directory.GetFiles(Path.GetDirectoryName(file)!).Length);
    foreach (var broken in new[] { "", "{", "[]", "null", "{\"name\":7,\"applicationId\":\"12\",\"look\":\"99\",\"on\":\"yes\"}" })
    {
        File.WriteAllText(file, broken);
        Equal(new Settings(), Settings.Load(file));
    }
}));
Test("every state has plain words", () =>
{
    foreach (State state in Enum.GetValues(typeof(State)))
    {
        var status = new Status(state);
        True(status.Headline.Length is > 0 and <= 45, $"{state} doesn't fit in the tray");
        True(status.Advice.Length > 0, $"{state} has no advice");
        True(!(status.Headline + status.Advice).Contains("\u2014"), $"{state} has a long dash");
    }
});

// Talking to Discord

Test("messages survive being cut at every byte", () =>
{
    var bytes = Frames.Encode(Op.Frame, new Dictionary<string, object?> { ["a"] = "ქ" }).Concat(Frames.EncodeRaw(Op.Ping, Encoding.UTF8.GetBytes("{}"))).ToArray();
    Equal(new byte[] { 1, 0, 0, 0 }, bytes.Take(4));
    for (var cut = 0; cut <= bytes.Length; cut++)
    {
        var frames = new Frames();
        var got = frames.Add(bytes, cut).Concat(frames.Add(bytes.Skip(cut).ToArray(), bytes.Length - cut)).ToList();
        Equal(new[] { Op.Frame, Op.Ping }, got.Select(frame => frame.Kind));
        Equal("ქ", got[0].Read().Text("a"));
    }
    var slow = new Frames();
    Equal(2, bytes.Sum(one => slow.Add(new[] { one }, 1).Count));
});
Test("a message over 1 MiB is refused, one of exactly 1 MiB is not", () =>
{
    Equal(1, new Frames().Add(Frames.EncodeRaw(Op.Frame, new byte[Frames.MaxMessage]), 8 + Frames.MaxMessage).Count);
    Equal(0, new Frames().Add(new byte[] { 1, 0, 0, 0, 0, 0, 16, 0 }, 8).Count);
    try { new Frames().Add(new byte[] { 1, 0, 0, 0, 1, 0, 16, 0 }, 8); }
    catch (InvalidDataException) { return; }
    throw new Exception("It was accepted");
});
Test("connects, answers pings, shows a card and notices Discord closing", async () =>
{
    var pipe = NewPipe();
    using var discord = new PretendDiscord(pipe, 3, frame => frame.Kind == Op.Handshake
        ? PretendDiscord.Ready.Concat(Frames.EncodeRaw(Op.Ping, Encoding.UTF8.GetBytes("{\"n\":1}"))).ToArray()
        : PretendDiscord.Friendly(frame));
    using var link = await DiscordLink.OpenAsync("123", pipe);
    Equal(null, await link.ShowAsync(Card.Activity(Mood.Working, "Ana", "", now)));
    Equal("{\"v\":1,\"client_id\":\"123\"}", Encoding.UTF8.GetString(discord.Heard[0].Body));
    await Until(() => discord.Heard.Any(frame => frame.Kind == Op.Pong && frame.Read().Number("n") == 1), "the ping was answered");
    Equal(new[] { "Claude is working" }, discord.Cards);
    var args = (IDictionary<string, object?>)discord.Heard.First(frame => frame.Kind == Op.Frame).Read().Get("args")!;
    Equal((long)Process.GetCurrentProcess().Id, args.Number("pid"));
    discord.Dispose();
    await Until(() => !link.IsOpen, "the link noticed");
});
Test("explains a refused number, a refused card and a closed Discord", async () =>
{
    var pipe = NewPipe();
    Equal(Trouble.NotOpen, ((DiscordException)await Throws(() => DiscordLink.OpenAsync("123", pipe))).Trouble);
    using (new PretendDiscord(pipe, 0, _ => Refusal())) Equal(Trouble.UnknownId, ((DiscordException)await Throws(() => DiscordLink.OpenAsync("123", pipe))).Trouble);
    using (new PretendDiscord(pipe + "b", 0, _ => Frames.EncodeRaw(Op.Frame, Encoding.UTF8.GetBytes("rubbish"))))
        Equal(Trouble.NoAnswer, ((DiscordException)await Throws(() => DiscordLink.OpenAsync("123", pipe + "b"))).Trouble);
    using var strict = new PretendDiscord(pipe + "c", 9, frame => frame.Kind == Op.Handshake ? PretendDiscord.Ready
        : Encoded(@"{""cmd"":""SET_ACTIVITY"",""evt"":""ERROR"",""data"":{""code"":4000,""message"":""Too long""}}"));
    using var link = await DiscordLink.OpenAsync("123", pipe + "c");
    Equal("Too long", await link.ShowAsync("x"));
    Equal(true, link.IsOpen);
});

// The whole thing, at ten times the speed

var ana = new Settings { Name = "Ana", ApplicationId = "123456789012345678", On = true };
Test("follows Claude, keeps one start time, and takes the card away when Claude closes", async () =>
{
    var pipe = NewPipe();
    Mood? mood = null;
    using var discord = new PretendDiscord(pipe, 0, PretendDiscord.Friendly);
    using var keeper = Watch(ana, () => mood, pipe, out var states);
    await Until(() => states.LastOrDefault()?.State == State.ClaudeClosed, "Claude closed");
    Equal(0, discord.Cards.Count);
    foreach (var next in new[] { Mood.Working, Mood.Swarming, Mood.Waiting })
    {
        mood = next;
        await Until(() => states.Last().IsOn && states.Last().Mood == next, $"{next}");
    }
    Equal(new[] { "Claude is working", "Ana is swarming agents in Claude", "Claude is waiting for Ana" }, discord.Cards);
    Equal(1, discord.Heard.Where(frame => frame.Kind == Op.Frame)
        .Select(frame => ((IDictionary<string, object?>)PretendDiscord.Activity(frame).Get("timestamps")!).Number("start")).Distinct().Count());
    var lost = discord.Lost;
    mood = null;
    await Until(() => discord.Lost == lost + 1, "the card went away");
    await Until(() => states.Last().State == State.ClaudeClosed, "Claude closed again");
});
Test("comes back by itself after Discord closes", async () =>
{
    var pipe = NewPipe();
    var first = new PretendDiscord(pipe, 0, PretendDiscord.Friendly);
    using var keeper = Watch(ana, () => Mood.Working, pipe, out var states);
    await Until(() => states.LastOrDefault()?.IsOn == true, "on");
    var opened = states.Last().OpenedAt;
    first.Dispose();
    await Until(() => states.Last().State == State.DiscordClosed, "Discord closed");
    using var second = new PretendDiscord(pipe, 1, PretendDiscord.Friendly);
    await Until(() => states.Last().IsOn, "on again");
    Equal(new[] { "Claude is working" }, second.Cards);
    Equal(opened, states.Last().OpenedAt);
});
Test("a wrong number is explained, not asked over and over, and a new one works at once", async () =>
{
    var pipe = NewPipe();
    using var discord = new PretendDiscord(pipe, 0, frame =>
        frame.Kind == Op.Handshake && frame.Read().Text("client_id") == ana.ApplicationId ? Refusal() : PretendDiscord.Friendly(frame));
    using var keeper = Watch(ana, () => null, pipe, out var states); // Checked even while Claude is closed.
    await Until(() => states.LastOrDefault()?.State == State.UnknownId, "unknown number");
    await Task.Delay(1500);
    Equal(1, discord.Connections);
    keeper.Use(ana with { ApplicationId = "876543210987654321" });
    await Until(() => states.Last().State == State.ClaudeClosed, "the new number is fine");
});
Test("the switch and quitting take the card away, and a new name goes on it", async () =>
{
    var pipe = NewPipe();
    using var discord = new PretendDiscord(pipe, 0, PretendDiscord.Friendly);
    var keeper = Watch(ana, () => Mood.Waiting, pipe, out var states);
    await Until(() => states.LastOrDefault()?.IsOn == true, "on");
    keeper.Use(ana with { Name = "Bo" });
    await Until(() => discord.Cards.LastOrDefault() == "Claude is waiting for Bo", "the new name");
    keeper.Use(ana with { On = false });
    await Until(() => discord.Lost == 1 && states.Last().State == State.Off, "off");
    keeper.Use(ana);
    await Until(() => discord.Cards.LastOrDefault() == "Claude is waiting for Ana", "on again");
    keeper.Dispose();
    await Until(() => discord.Lost == 2, "gone after quitting");
});
Test("many quick changes don't flood Discord", async () =>
{
    var pipe = NewPipe();
    using var discord = new PretendDiscord(pipe, 0, PretendDiscord.Friendly);
    using var keeper = Watch(ana, () => Mood.Waiting, pipe, out var states);
    var clock = Stopwatch.StartNew();
    for (var i = 0; i < 60; i++)
    {
        keeper.Use(ana with { Name = $"Ana {i}" });
        await Task.Delay(20);
    }
    await Until(() => discord.Cards.LastOrDefault() == "Claude is waiting for Ana 59", "the last name");
    True(discord.Cards.Count <= clock.Elapsed.TotalSeconds / 0.4 + 1, $"{discord.Cards.Count} cards in {clock.Elapsed.TotalSeconds} seconds");
});
Test("a refused card is explained", async () =>
{
    var pipe = NewPipe();
    using var discord = new PretendDiscord(pipe, 0, frame => frame.Kind == Op.Handshake ? PretendDiscord.Ready
        : Encoded(@"{""cmd"":""SET_ACTIVITY"",""evt"":""ERROR"",""data"":{""message"":""No""}}"));
    using var keeper = Watch(ana, () => Mood.Working, pipe, out var states);
    await Until(() => states.LastOrDefault()?.State == State.CardRefused, "refused");
    keeper.Use(ana with { Logo = "https://a.b/c.png" });
    await Until(() => discord.Cards.Count == 2, "a new logo is tried");
    var assets = (IDictionary<string, object?>)PretendDiscord.Activity(discord.Heard.Last()).Get("assets")!;
    Equal("https://a.b/c.png", assets.Text("large_image"));
});

Test("says so when Claude's files can't be read, and when something is missing", async () =>
{
    var pipe = NewPipe();
    var broken = false;
    using var discord = new PretendDiscord(pipe, 0, PretendDiscord.Friendly);
    using var keeper = Watch(ana, () => broken ? throw new IOException("No") : Mood.Working, pipe, out var states);
    await Until(() => states.LastOrDefault()?.IsOn == true, "on");
    broken = true;
    await Until(() => states.Last().State == State.CantLook && discord.Lost == 1, "the old card went away");
    keeper.Use(ana with { Name = "" });
    await Until(() => states.Last().State == State.NotSetUp, "almost ready");
});

Console.WriteLine($"\n{Passed} passed, {Failed} failed");
return Failed == 0 ? 0 : 1;

static string NewPipe() => $"claude-presence-test-{Guid.NewGuid():N}-";
static byte[] Encoded(string json) => Frames.EncodeRaw(Op.Frame, Encoding.UTF8.GetBytes(json));
static byte[] Refusal() => Frames.Encode(Op.Close, new Dictionary<string, object?> { ["code"] = 4000, ["message"] = "Invalid Client ID" });

static Keeper Watch(Settings settings, Func<Mood?> look, string pipe, out List<Status> states)
{
    var seen = new SafeList();
    states = seen;
    var keeper = new Keeper(settings, look, pipe, pace: 0.1);
    keeper.Changed += seen.Add;
    keeper.Start();
    return keeper;
}

static void InFolder(Action<string> body)
{
    var folder = Path.Combine(Path.GetTempPath(), "claude-presence-" + Guid.NewGuid().ToString("N"));
    Directory.CreateDirectory(folder);
    try { body(folder); }
    finally { Directory.Delete(folder, true); }
}

/// <summary>Has room from the start, so reading while another thread adds is fine.</summary>
internal sealed class SafeList : List<Status>
{
    public SafeList() : base(1024) { }
}
