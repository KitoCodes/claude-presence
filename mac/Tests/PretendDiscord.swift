import Foundation

/// Listens like the Discord app does, in a folder of its own. It never goes near the real one.
@MainActor
final class PretendDiscord {
    enum Manners { case friendly, refusesID, refusesCards, silent, leavesAfterFirstCard, sendsRubbish }

    let folder: URL
    var manners: Manners
    private(set) var received: [DiscordMessage.Received] = []
    private(set) var arrivals = 0
    private(set) var goodbyes = 0
    private var listener: (socket: Int32, source: DispatchSourceRead)?
    private var guests: [Int32: DispatchSourceRead] = [:]
    private var unread: [Int32: Data] = [:]

    init(_ manners: Manners, in folder: URL) {
        self.manners = manners
        self.folder = folder
    }

    var cards: [[String: Any]] {
        received.filter { $0.fields["cmd"] as? String == "SET_ACTIVITY" }.compactMap { ($0.fields["args"] as? [String: Any])?["activity"] as? [String: Any] }
    }
    var lines: [String] { cards.compactMap { $0["details"] as? String } }

    func open(number: Int = 3) {
        let path = folder.appendingPathComponent("discord-ipc-\(number)").path
        unlink(path)
        var address = sockaddr_un()
        address.sun_family = sa_family_t(AF_UNIX)
        precondition(path.utf8.count < 104)
        withUnsafeMutableBytes(of: &address.sun_path) { $0.copyBytes(from: Array(path.utf8)) }
        let socket = Darwin.socket(AF_UNIX, SOCK_STREAM, 0)
        let bound = withUnsafePointer(to: &address) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { bind(socket, $0, socklen_t(MemoryLayout<sockaddr_un>.size)) }
        }
        precondition(bound == 0 && listen(socket, 8) == 0)
        let source = DispatchSource.makeReadSource(fileDescriptor: socket, queue: .main)
        source.setEventHandler { [weak self] in MainActor.assumeIsolated { self?.greet(accept(socket, nil, nil)) } }
        source.setCancelHandler { Darwin.close(socket) }
        source.activate()
        listener = (socket, source)
    }

    /// Like quitting Discord.
    func close(number: Int = 3) {
        listener?.source.cancel()
        listener = nil
        for guest in guests.keys { leave(guest) }
        unlink(folder.appendingPathComponent("discord-ipc-\(number)").path)
    }

    private func greet(_ guest: Int32) {
        guard guest >= 0 else { return }
        arrivals += 1
        var yes: Int32 = 1
        setsockopt(guest, SOL_SOCKET, SO_NOSIGPIPE, &yes, socklen_t(MemoryLayout<Int32>.size))
        let source = DispatchSource.makeReadSource(fileDescriptor: guest, queue: .main)
        source.setEventHandler { [weak self] in MainActor.assumeIsolated { self?.listenTo(guest) } }
        source.setCancelHandler { Darwin.close(guest) }
        guests[guest] = source
        unread[guest] = Data()
        source.activate()
    }

    private func leave(_ guest: Int32) {
        shutdown(guest, SHUT_RDWR)
        guests.removeValue(forKey: guest)?.cancel()
        unread[guest] = nil
    }

    private func send(_ guest: Int32, _ kind: UInt32, _ fields: [String: Any]) {
        let message = DiscordMessage.encode(kind, fields)
        // In two halves, because real sockets cut messages anywhere.
        for half in [message.prefix(5), message.dropFirst(5)] { _ = half.withUnsafeBytes { write(guest, $0.baseAddress, $0.count) } }
    }

    private func listenTo(_ guest: Int32) {
        var chunk = [UInt8](repeating: 0, count: 65536)
        let count = read(guest, &chunk, chunk.count)
        guard count > 0 else {
            goodbyes += 1
            return leave(guest)
        }
        unread[guest]?.append(contentsOf: chunk[..<count])
        guard var bytes = unread[guest], let messages = try? DiscordMessage.decode(&bytes) else { return }
        unread[guest] = bytes
        for message in messages where guests[guest] != nil {
            received.append(message)
            answer(guest, message)
        }
    }

    private func answer(_ guest: Int32, _ message: DiscordMessage.Received) {
        switch (message.kind, manners) {
        case (_, .silent): break
        case (0, .refusesID):
            send(guest, 2, ["code": 4000, "message": "Invalid Client ID"])
            leave(guest)
        case (0, .sendsRubbish):
            _ = Data([1, 0, 0, 0, 255, 255, 255, 255]).withUnsafeBytes { write(guest, $0.baseAddress, $0.count) }
        case (0, _):
            send(guest, 1, ["cmd": "DISPATCH", "evt": "READY", "data": ["v": 1]])
            send(guest, 3, ["n": 7])
        case (1, .refusesCards): send(guest, 1, ["cmd": "SET_ACTIVITY", "evt": "ERROR", "data": ["message": "no"]])
        case (1, .leavesAfterFirstCard):
            manners = .friendly
            leave(guest)
        case (1, _): send(guest, 1, ["cmd": "SET_ACTIVITY", "evt": NSNull(), "data": [String: Any]()])
        default: break
        }
    }
}

/// Waits for something that happens a moment later.
@MainActor func soon(within seconds: Double = 3, _ done: () -> Bool) async -> Bool {
    let end = Date.now.addingTimeInterval(seconds)
    while !done() {
        if Date.now > end { return false }
        try? await Task.sleep(for: .milliseconds(10))
    }
    return true
}
