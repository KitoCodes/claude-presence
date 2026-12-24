import Foundation

/// Works out what Claude Code is doing on this Mac, from its small status files and the list of running programs.
/// It never opens a chat.
enum ClaudeWatch {
    static let sessionsFolder = FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent(".claude/sessions")
    static let desktopApp = "/Applications/Claude.app/Contents/MacOS/Claude"
    /// A terminal left open for days shouldn't keep the card up.
    static let quietAfter: TimeInterval = 60 * 60
    static let swarmSize = 2

    /// The only four things it takes from a status file.
    struct Session {
        var pid: Int
        var status: String?
        var statusUpdatedAt: Date?
        var procStart: String?

        init(pid: Int, status: String?, statusUpdatedAt: Date?, procStart: String?) {
            self.pid = pid
            self.status = status
            self.statusUpdatedAt = statusUpdatedAt
            self.procStart = procStart
        }

        init?(file: Data) {
            guard let fields = try? JSONSerialization.jsonObject(with: file) as? [String: Any], let pid = fields["pid"] as? Int else { return nil }
            self.init(pid: pid, status: fields["status"] as? String,
                      statusUpdatedAt: (fields["statusUpdatedAt"] as? Double).map { Date(timeIntervalSince1970: $0 / 1000) },
                      procStart: fields["procStart"] as? String)
        }
    }

    struct RunningProgram: Equatable {
        var start: String
        var command: String
    }

    /// nil when Claude is closed.
    static func mood(sessions: [Session], programs: [Int: RunningProgram], now: Date) -> Mood? {
        let alive = sessions.filter { isAlive($0, programs) }
        let busy = alive.filter { $0.status == "busy" }.count
        if busy > 0 { return busy >= swarmSize ? .swarming : .working }
        let usedLately = alive.contains { session in session.statusUpdatedAt.map { now.timeIntervalSince($0) < quietAfter } ?? false }
        let appIsOpen = programs.values.contains { $0.command == desktopApp }
        return appIsOpen || usedLately ? .waiting : nil
    }

    /// A status file can outlive its chat, and macOS can give its number to another program.
    private static func isAlive(_ session: Session, _ programs: [Int: RunningProgram]) -> Bool {
        guard let program = programs[session.pid],
              (program.command as NSString).lastPathComponent.lowercased().hasPrefix("claude") else { return false }
        guard let recorded = session.procStart.flatMap(date) else { return true }
        guard let started = date(program.start) else { return false }
        return abs(recorded.timeIntervalSince(started)) < 2
    }

    /// Reads a time like "Wed Dec 23 10:00:00 2026", which is always in UTC here.
    static func date(_ text: String) -> Date? {
        let format = DateFormatter()
        format.locale = Locale(identifier: "en_US_POSIX")
        format.timeZone = TimeZone(identifier: "UTC")
        format.dateFormat = "EEE MMM d HH:mm:ss yyyy"
        return format.date(from: text.split(separator: " ").joined(separator: " "))
    }

    /// Reads the answer of `ps -axo pid=,lstart=,comm=`. The start takes five words, and the command may have spaces.
    static func programs(in text: String) -> [Int: RunningProgram] {
        var programs: [Int: RunningProgram] = [:]
        for line in text.split(separator: "\n") {
            let words = line.split(separator: " ", maxSplits: 6, omittingEmptySubsequences: true)
            guard words.count == 7, let pid = Int(words[0]) else { continue }
            programs[pid] = RunningProgram(start: words[1...5].joined(separator: " "), command: words[6].trimmingCharacters(in: .whitespaces))
        }
        return programs
    }

    static func sessions(in folder: URL) throws -> [Session] {
        let files: [URL]
        do {
            files = try FileManager.default.contentsOfDirectory(at: folder, includingPropertiesForKeys: nil)
        } catch CocoaError.fileReadNoSuchFile {
            return [] // Claude Code was never used here
        }
        // A file that can't be read was just being rewritten or removed. The next look catches up.
        return files.filter { $0.pathExtension == "json" }.compactMap { file in (try? Data(contentsOf: file)).flatMap(Session.init) }
    }

    struct CantLook: Error {}

    static func listPrograms() throws -> String {
        let ps = Process()
        let output = Pipe()
        ps.executableURL = URL(fileURLWithPath: "/bin/ps")
        ps.arguments = ["-axo", "pid=,lstart=,comm="]
        ps.environment = ["LC_ALL": "C", "TZ": "UTC"] // the status files use the same words and the same clock
        ps.standardOutput = output
        ps.standardError = FileHandle.nullDevice
        try ps.run()
        let pid = ps.processIdentifier
        let timeout = DispatchWorkItem { kill(pid, SIGKILL) }
        DispatchQueue.global().asyncAfter(deadline: .now() + 10, execute: timeout)
        let data = try output.fileHandleForReading.readToEnd() ?? Data()
        timeout.cancel()
        ps.waitUntilExit()
        guard ps.terminationStatus == 0 else { throw CantLook() }
        return String(decoding: data, as: UTF8.self)
    }

    /// Looks once, away from the main thread, so the window never stutters.
    static func look(in folder: URL = sessionsFolder) async throws -> Mood? {
        try await withCheckedThrowingContinuation { continuation in
            DispatchQueue.global(qos: .utility).async {
                continuation.resume(with: Result {
                    mood(sessions: try sessions(in: folder), programs: programs(in: try listPrograms()), now: .now)
                })
            }
        }
    }
}
