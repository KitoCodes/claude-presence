import Foundation

// MARK: - Claude

@MainActor func whatClaudeIsDoing() {
    typealias Session = ClaudeWatch.Session
    typealias Program = ClaudeWatch.RunningProgram
    let start = "Wed Dec 23 10:00:00 2026"
    let now = ClaudeWatch.date("Wed Dec 23 12:00:00 2026")!
    let app = [1: Program(start: start, command: "/Applications/Claude.app/Contents/MacOS/Claude")]
    let terminal = [2: Program(start: start, command: "claude")]
    let both = app.merging(terminal) { first, _ in first }
    func chat(_ status: String?, minutesAgo: Double = 0, start: String? = start) -> Session {
        Session(pid: 2, status: status, statusUpdatedAt: now.addingTimeInterval(-minutesAgo * 60), procStart: start)
    }
    func mood(_ chats: [Session], _ programs: [Int: Program]) -> Mood? { ClaudeWatch.mood(sessions: chats, programs: programs, now: now) }

    check("one busy chat is working, even after hours", mood([chat("busy", minutesAgo: 300)], both) == .working)
    check("everything else is your turn", ["idle", "waiting", "shell", nil].allSatisfy { mood([chat($0)], both) == .waiting })
    check("one busy and one quiet chat is working", mood([chat("busy"), chat("idle")], terminal) == .working)
    check("two busy chats are a swarm", mood([chat("busy"), chat("busy")], terminal) == .swarming)
    check("nothing open means no card", mood([], [:]) == nil)
    check("a leftover file means no card", mood([chat("busy")], [:]) == nil)
    check("the Claude app alone is waiting", mood([], app) == .waiting)
    check("a quiet terminal stays for 59 minutes", mood([chat("idle", minutesAgo: 59)], terminal) == .waiting)
    check("a quiet terminal is gone after an hour", mood([chat("idle", minutesAgo: 60)], terminal) == nil)
    check("a chat without a time doesn't keep the card up", mood([Session(pid: 2, status: "idle", statusUpdatedAt: nil, procStart: start)], terminal) == nil)
    check("a reused number of another program is not Claude", mood([chat("busy")], [2: Program(start: start, command: "/bin/zsh")]) == nil)
    check("a reused number of a newer Claude is not this chat", mood([chat("busy", start: "Wed Dec 23 09:00:00 2026")], terminal) == nil)
    check("one second apart is the same start", mood([chat("busy", start: "Wed Dec 23 10:00:01 2026")], terminal) == .working)
    check("two seconds apart is not", mood([chat("busy", start: "Wed Dec 23 10:00:02 2026")], terminal) == nil)
    check("a file without a start time still counts", mood([chat("busy", start: nil)], terminal) == .working)

    let list = ClaudeWatch.programs(in: "  7 Sun Dec  6 09:08:07 2026     /A b/claude\nrubbish\n")
    check("reads the list of programs, with spaces in paths", list == [7: Program(start: "Sun Dec 6 09:08:07 2026", command: "/A b/claude")])
    check("reads a day with one digit", ClaudeWatch.date("Sun Dec  6 09:08:07 2026") == ClaudeWatch.date("Sun Dec 6 09:08:07 2026") && ClaudeWatch.date("Sun Dec  6 09:08:07 2026") != nil)
    let me = Int(ProcessInfo.processInfo.processIdentifier)
    let mine = (try? ClaudeWatch.listPrograms()).flatMap { ClaudeWatch.programs(in: $0)[me] }
    check("finds this test in the Mac's own list, on UTC", mine.flatMap { ClaudeWatch.date($0.start) }.map { abs($0.timeIntervalSinceNow) < 120 } == true)

    let folder = newFolder("sessions")
    try! Data(#"{"pid":2,"status":"busy","statusUpdatedAt":1766491200000,"procStart":"Wed Dec 23 10:00:00 2026","cwd":"/secret"}"#.utf8).write(to: folder.appendingPathComponent("2.json"))
    try! Data(#"{"pid":3,"sta"#.utf8).write(to: folder.appendingPathComponent("3.json"))
    try! Data(#"{"pid":4,"status":"busy"}"#.utf8).write(to: folder.appendingPathComponent("4.key"))
    let read = try? ClaudeWatch.sessions(in: folder)
    check("reads status files, and skips half-written and other files", read?.map(\.pid) == [2] && read?[0].status == "busy")
    check("no folder means no chats", (try? ClaudeWatch.sessions(in: folder.appendingPathComponent("none")))?.isEmpty == true)
}

// MARK: - Discord's messages

@MainActor func messages() {
    let bytes = DiscordMessage.encode(1, ["a": "ქ"]) + DiscordMessage.encode(3, [:])
    var allGood = true
    for cut in 0...bytes.count {
        var waiting = Data(bytes.prefix(cut))
        guard let first = try? DiscordMessage.decode(&waiting) else { allGood = false; continue }
        waiting.append(bytes.dropFirst(cut))
        guard let second = try? DiscordMessage.decode(&waiting) else { allGood = false; continue }
        let all = first + second
        allGood = allGood && all.map(\.kind) == [1, 3] && all[0].fields["a"] as? String == "ქ" && waiting.isEmpty
    }
    check("messages survive being cut at every byte", allGood)
    check("the header is little-endian", Array(DiscordMessage.encode(1, Data("{}".utf8))) == [1, 0, 0, 0, 2, 0, 0, 0, 123, 125])
    func isBroken(_ bytes: [UInt8]) -> Bool { var data = Data(bytes); return (try? DiscordMessage.decode(&data)) == nil }
    check("a message over 1 MB is refused before it arrives", isBroken([1, 0, 0, 0, 1, 0, 16, 0]))
    check("a message of exactly 1 MB may arrive", !isBroken([1, 0, 0, 0, 0, 0, 16, 0]))
    check("rubbish is refused", isBroken([1, 0, 0, 0, 2, 0, 0, 0, 33, 33]))
}

// MARK: - The card and your settings

@MainActor func cardsAndSettings() {
    check("the three lines", Mood.allCases.map { Card(mood: $0, name: "Ana", logo: nil).words }
        == ["Claude is working", "Ana is swarming agents in Claude", "Claude is waiting for Ana"])
    let activity = Card(mood: .working, name: "Ana", logo: "https://a.b/c.png").activity(since: Date(timeIntervalSince1970: 1234.5))
    let expected: NSDictionary = ["name": "Claude", "details": "Claude is working", "assets": ["large_image": "https://a.b/c.png", "large_text": "Claude Code"],
                                  "timestamps": ["start": 1_234_500], "instance": false]
    check("the card says only that Claude is working, never on what", expected.isEqual(to: activity))
    check("the usual logo is the one in this project", Card(mood: .working, name: "Ana", logo: nil).logo.hasSuffix("KitoCodes/claude-presence/main/docs/icon.png?v=2"))

    check("a name of 1 to 40 letters", Settings.name(from: "A") == "A" && Settings.name(from: String(repeating: "a", count: 40)) != nil)
    check("no empty name, and not 41 letters", Settings.name(from: "  ") == nil && Settings.name(from: String(repeating: "a", count: 41)) == nil)
    check("a name stays on one line", Settings.name(from: " Ana\n  Lee ") == "Ana Lee")
    check("an ID of 17 to 20 digits", [17, 18, 19, 20].allSatisfy { Settings.applicationID(from: String(repeating: "1", count: $0)) != nil })
    check("not 16 or 21 digits, letters or other digits", [String(repeating: "1", count: 16), String(repeating: "1", count: 21), "12345678901234567a", String(repeating: "١", count: 18)]
        .allSatisfy { Settings.applicationID(from: $0) == nil })
    check("spaces around a pasted ID are fine", Settings.applicationID(from: " \(myID)\n") == myID)
    check("a logo is an https link", Settings.logo(from: "https://a.b/c.png") != nil)
    check("not http, a file, half a link or a very long one", ["http://a.b/c.png", "file:///a.png", "https://", "https://a b", "https://a.b/" + String(repeating: "c", count: 256)]
        .allSatisfy { Settings.logo(from: $0) == nil })

    let place = "ge.kito.claude-presence.test-\(ProcessInfo.processInfo.processIdentifier)"
    let store = UserDefaults(suiteName: place)!
    let mine = Settings(isOn: true, name: "Ana", applicationID: myID, logo: "https://a.b/c.png", appearance: .dark)
    mine.save(to: store)
    check("settings come back the same", Settings(from: store) == mine)
    store.set("12", forKey: "applicationID")
    store.set("purple", forKey: "appearance")
    check("broken saved settings are ignored", Settings(from: store).applicationID == nil && Settings(from: store).appearance == .automatic)
    store.removePersistentDomain(forName: place)

    let app = URL(fileURLWithPath: "/Applications/Claude Presence.app"), other = URL(fileURLWithPath: "/Users/ana/Applications/Claude Presence.app")
    check("opened from the download", FirstOpen.problem(app: app, isReadOnly: true, openCopies: [app]) == .notInstalled)
    check("opened twice", FirstOpen.problem(app: app, isReadOnly: false, openCopies: [app]) == .alreadyOpen)
    check("two copies", FirstOpen.problem(app: app, isReadOnly: false, openCopies: [other]) == .otherCopyOpen(other))
    check("a normal start", FirstOpen.problem(app: app, isReadOnly: false, openCopies: []) == nil)
}

// MARK: - Talking to Discord

@MainActor func conversations() async {
    var events: [DiscordConnection.Event] = []
    func connect(_ discord: PretendDiscord, answerWithin: Duration = .seconds(5)) -> DiscordConnection? {
        events = []
        return try? DiscordConnection(folder: discord.folder, applicationID: myID, answerWithin: answerWithin) { events.append($0) }
    }

    let friendly = PretendDiscord(.friendly, in: newFolder("a"))
    check("a closed Discord", connect(friendly) == nil)
    friendly.open()
    let talk = connect(friendly)
    check("Discord accepts the ID", await soon { events == [.ready] })
    let hello = friendly.received.first
    check("the first message is right", hello?.kind == 0 && hello?.fields["v"] as? Int == 1 && hello?.fields["client_id"] as? String == myID)
    check("answers a ping with the same words", await soon { friendly.received.contains { $0.kind == 4 && $0.fields["n"] as? Int == 7 } })
    check("it connects only once", friendly.arrivals == 1)
    talk?.close()
    check("closing is noticed, and stays quiet here", await soon { friendly.goodbyes == 1 } && events == [.ready])
    friendly.close()
    check("a socket nobody listens to", connect(friendly) == nil)

    let strict = PretendDiscord(.refusesID, in: newFolder("b"))
    strict.open()
    let refused = connect(strict)
    check("a refused ID", await soon { events == [.ended(.unknownID)] })
    refused?.close()
    strict.close()

    let silent = PretendDiscord(.silent, in: newFolder("c"))
    silent.open()
    let ignored = connect(silent, answerWithin: .milliseconds(100))
    check("gives up when Discord doesn't answer", await soon { events == [.ended(.noAnswer)] })
    ignored?.close()
    silent.close()

    let odd = PretendDiscord(.sendsRubbish, in: newFolder("d"))
    odd.open()
    let puzzled = connect(odd)
    check("stops listening to a message that is too big", await soon { events == [.ended(.noAnswer)] })
    puzzled?.close()
    odd.close()
}

/// What the pretend Claude is doing.
final class PretendClaude: @unchecked Sendable {
    private let lock = NSLock()
    private var answer: Result<Mood?, Error> = .success(nil)
    var mood: Result<Mood?, Error> {
        get { lock.withLock { answer } }
        set { lock.withLock { answer = newValue } }
    }
}

// MARK: - The whole thing, sped up

@MainActor func keepingInStep() async {
    let claude = PretendClaude()
    let discord = PretendDiscord(.friendly, in: newFolder("e"))
    var saved: [Settings] = []
    let controller = PresenceController(settings: Settings(), surroundings: .init(
        look: { try claude.mood.get() }, discordFolder: discord.folder, save: { saved.append($0) },
        checkEvery: .milliseconds(20), betweenCards: 0, answerWithin: .milliseconds(300), afterRefusal: 0.4))
    controller.start()
    check("starts switched off", controller.status == .off)
    controller.change { $0.isOn = true }
    check("asks for what is missing", controller.status == .needsSetup)
    controller.change { $0.name = "Ana"; $0.applicationID = myID }
    check("says that Claude is closed", await soon { controller.status == .claudeClosed })
    claude.mood = .success(.waiting)
    check("says that Discord is closed", await soon { controller.status == .discordClosed })

    let before = Date.now
    discord.open()
    check("connects by itself, and the card is on", await soon { controller.status == .on && discord.lines == ["Claude is waiting for Ana"] })
    let start = (discord.cards.first?["timestamps"] as? [String: Any])?["start"] as? Int ?? 0
    check("counts from when Claude opened", abs(Double(start) / 1000 - before.timeIntervalSince1970) < 2)
    claude.mood = .success(.working)
    check("changes the card", await soon { discord.lines.last == "Claude is working" })
    claude.mood = .success(.swarming)
    check("swarming has your name", await soon { discord.lines.last == "Ana is swarming agents in Claude" })
    let count = discord.cards.count
    try? await Task.sleep(for: .milliseconds(200))
    check("doesn't repeat the same card", discord.cards.count == count)
    check("the time doesn't start over", discord.cards.allSatisfy { ($0["timestamps"] as? [String: Any])?["start"] as? Int == start })

    discord.close()
    check("notices that Discord quit", await soon { controller.status == .discordClosed })
    discord.open(number: 0)
    check("comes back after Discord does", await soon { controller.status == .on && discord.cards.count > count })
    let goodbyes = discord.goodbyes
    claude.mood = .success(nil)
    check("takes the card away when Claude closes", await soon { controller.status == .claudeClosed && discord.goodbyes == goodbyes + 1 })
    claude.mood = .failure(ClaudeWatch.CantLook())
    check("says when it can't look", await soon { controller.status == .cantLook })
    claude.mood = .success(.working)
    check("and recovers", await soon { controller.status == .on })

    controller.change { $0.isOn = false }
    check("the switch takes the card away", await soon { controller.status == .off && discord.goodbyes == goodbyes + 2 })
    check("the switch is remembered", saved.last?.isOn == false && saved.last?.name == "Ana")

    discord.manners = .refusesID
    var arrivals = discord.arrivals
    controller.change { $0.isOn = true }
    check("says when Discord doesn't know the number", await soon { controller.status == .unknownID })
    try? await Task.sleep(for: .milliseconds(200))
    check("doesn't keep asking about a wrong number", discord.arrivals == arrivals + 1 && controller.status == .unknownID)
    discord.manners = .friendly
    arrivals = discord.arrivals
    controller.change { $0.applicationID = "987654321098765432" }
    check("tries a new number at once", await soon(within: 0.3) { controller.status == .on })
    check("with the new number", discord.received.last { $0.kind == 0 }?.fields["client_id"] as? String == "987654321098765432")

    discord.manners = .refusesCards
    controller.change { $0.logo = "https://a.b/broken.png" }
    check("says when Discord refuses the card", await soon { controller.status == .cardRefused })
    discord.manners = .leavesAfterFirstCard
    controller.change { $0.logo = nil }
    check("connects again after Discord hangs up", await soon { controller.status == .on && discord.manners == .friendly })
    discord.manners = .silent
    controller.change { $0.logo = "https://a.b/c.png" }
    check("says when Discord doesn't answer", await soon { controller.status == .noAnswer })
    discord.manners = .friendly
    check("and tries again", await soon { controller.status == .on })
    check("your own logo reaches the card", await soon { (discord.cards.last?["assets"] as? [String: Any])?["large_image"] as? String == "https://a.b/c.png" })

    let farewells = discord.goodbyes
    controller.stop()
    check("quitting takes the card away", await soon { discord.goodbyes == farewells + 1 })
    discord.close(number: 0)

    // Discord allows about five changes every 20 seconds.
    let hurried = PretendDiscord(.friendly, in: newFolder("f"))
    hurried.open()
    let calm = PresenceController(settings: Settings(isOn: true, name: "Ana", applicationID: myID), surroundings: .init(
        look: { try claude.mood.get() }, discordFolder: hurried.folder, checkEvery: .milliseconds(20), betweenCards: 0.5))
    calm.start()
    _ = await soon { hurried.cards.count == 1 }
    claude.mood = .success(.waiting)
    try? await Task.sleep(for: .milliseconds(200))
    check("waits between two cards", hurried.cards.count == 1)
    check("then shows the newest", await soon { hurried.lines == ["Claude is working", "Claude is waiting for Ana"] })

    // What you type
    var login = false
    let form = PresenceForm(controller: calm, login: (isOn: { login }, set: { login = $0; return nil }))
    form.applicationID = "12345"
    form.name = "Bo"
    check("half-typed words wait", calm.settings.name == "Ana")
    form.apply()
    check("a good name is used, and half a number is not", calm.settings.name == "Bo" && calm.settings.applicationID == myID)
    form.refresh()
    check("the window forgets half a number", form.applicationID == myID)
    form.setOpensAtLogin(true)
    check("open at login follows macOS", form.opensAtLogin && login)
    calm.stop()
    hurried.close()
}

@MainActor func words() {
    let all = Status.allCases.flatMap { [$0.headline, $0.advice] }
    check("every state has its own words", Set(all).count == all.count)
    check("no long dashes", !all.contains { $0.contains("\u{2014}") || $0.contains("\u{2013}") })
    check("the time looks like Discord's", [5, 245, 3845].map { CardView.time(from: .init(timeIntervalSince1970: 0), to: .init(timeIntervalSince1970: $0)) } == ["0:05", "4:05", "1:04:05"])
}

// MARK: - The built app

/// Runs the real app with a pretend Discord and two pretend chats.
@MainActor func tryTheApp(_ path: String) async {
    let discord = PretendDiscord(.friendly, in: newFolder("d"))
    discord.open(number: 0)
    let sessions = newFolder("s")
    // A program that only waits, called "claude".
    let link = newFolder("bin").appendingPathComponent("claude")
    try! FileManager.default.createSymbolicLink(at: link, withDestinationURL: URL(fileURLWithPath: "/bin/sleep"))
    let chats = (0..<2).map { _ in
        let chat = Process()
        chat.executableURL = link
        chat.arguments = ["120"]
        try! chat.run()
        return chat
    }
    defer { chats.forEach { $0.terminate() } }
    let programs = ClaudeWatch.programs(in: try! ClaudeWatch.listPrograms())
    func say(_ statuses: String...) {
        for (chat, status) in zip(chats, statuses) {
            let pid = Int(chat.processIdentifier)
            let file: [String: Any] = ["pid": pid, "status": status, "statusUpdatedAt": Date.now.timeIntervalSince1970 * 1000,
                                       "procStart": programs[pid]?.start ?? "", "cwd": "/Users/ana/top-secret", "name": "top-secret plan"]
            try! JSONSerialization.data(withJSONObject: file).write(to: sessions.appendingPathComponent("\(pid).json"), options: .atomic)
        }
    }
    say("busy", "busy")

    func open() -> (app: Process, input: Pipe) {
        let app = Process(), input = Pipe()
        app.executableURL = URL(fileURLWithPath: path)
        app.arguments = ["--try-out", discord.folder.path, sessions.path, myID, "Ana"]
        app.standardInput = input
        try! app.run()
        return (app, input)
    }
    let (app, input) = open()
    check("the app says hello with the ID", await soon(within: 20) { discord.received.first?.fields["client_id"] as? String == myID })
    check("the app shows a swarm", await soon(within: 10) { discord.lines == ["Ana is swarming agents in Claude"] })
    let message = discord.received.first { $0.fields["cmd"] as? String == "SET_ACTIVITY" }
    let arguments = message?.fields["args"] as? [String: Any]
    check("with its own process number", arguments?["pid"] as? Int == Int(app.processIdentifier))
    let card = discord.cards.first ?? [:]
    check("and nothing else on the card", Set(card.keys) == ["name", "details", "assets", "timestamps", "instance"] && card["name"] as? String == "Claude"
        && card["assets"] as? [String: String] == ["large_image": Card.defaultLogo, "large_text": "Claude Code"])
    say("busy", "idle")
    check("then that Claude is working", await soon(within: 12) { discord.lines.last == "Claude is working" })
    say("idle", "idle")
    check("then that it's your turn", await soon(within: 12) { discord.lines.last == "Claude is waiting for Ana" })
    check("no private word ever reached Discord", !discord.received.contains { String(decoding: $0.body, as: UTF8.self).contains("secret") })
    discord.close(number: 0)
    try? await Task.sleep(for: .milliseconds(300))
    discord.open(number: 0)
    check("the app comes back after Discord restarts", await soon(within: 12) { discord.arrivals == 2 && discord.lines.count == 4 })
    check("it is still running", app.isRunning)
    let goodbyes = discord.goodbyes
    try? input.fileHandleForWriting.close()
    check("quitting takes the card away", await soon(within: 5) { discord.goodbyes == goodbyes + 1 && !app.isRunning })
    check("and ends cleanly", !app.isRunning && app.terminationStatus == 0)

    let crash = open()
    _ = await soon(within: 20) { discord.lines.count == 5 }
    kill(crash.app.processIdentifier, SIGKILL)
    check("a crash takes the card away too", await soon(within: 5) { discord.lines.count == 5 && discord.goodbyes == goodbyes + 2 })
    discord.close(number: 0)
}
