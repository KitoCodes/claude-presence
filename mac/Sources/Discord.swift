import Foundation

/// Discord's messages: a kind and a length, four bytes each, and then JSON.
enum DiscordMessage {
    enum Kind { static let hello: UInt32 = 0, normal: UInt32 = 1, close: UInt32 = 2, ping: UInt32 = 3, pong: UInt32 = 4 }
    static let biggest = 1024 * 1024
    struct Broken: Error {}

    struct Received {
        var kind: UInt32
        var body: Data
        var fields: [String: Any]
    }

    static func encode(_ kind: UInt32, _ body: Data) -> Data {
        var message = Data()
        for number in [kind, UInt32(body.count)] { withUnsafeBytes(of: number.littleEndian) { message.append(contentsOf: $0) } }
        return message + body
    }

    static func encode(_ kind: UInt32, _ fields: [String: Any]) -> Data {
        // Only plain words and numbers from this app go in, so this can't fail.
        encode(kind, try! JSONSerialization.data(withJSONObject: fields, options: [.sortedKeys, .withoutEscapingSlashes]))
    }

    /// Takes every whole message off the front of `bytes`, and leaves the unfinished rest.
    static func decode(_ bytes: inout Data) throws -> [Received] {
        var messages: [Received] = []
        while bytes.count >= 8 {
            let head = [UInt8](bytes.prefix(8))
            func number(_ at: Int) -> UInt32 { (0..<4).reduce(0) { $0 | UInt32(head[at + $1]) << (8 * $1) } }
            let length = Int(number(4))
            guard length <= biggest else { throw Broken() }
            guard bytes.count >= 8 + length else { break }
            let body = Data(bytes.dropFirst(8).prefix(length))
            guard let json = try? JSONSerialization.jsonObject(with: body, options: .fragmentsAllowed) else { throw Broken() }
            messages.append(Received(kind: number(0), body: body, fields: json as? [String: Any] ?? [:]))
            bytes = Data(bytes.dropFirst(8 + length))
        }
        return messages
    }
}

/// One conversation with the Discord app on this Mac, through its local socket. Nothing here uses the internet.
/// Discord takes the card away when the conversation ends.
@MainActor
final class DiscordConnection {
    enum Ending: Equatable { case closed, unknownID, noAnswer }
    enum Event: Equatable { case ready, cardRefused, ended(Ending) }
    struct NotOpen: Error {}

    private(set) var isReady = false
    private let socket: Int32
    private let source: DispatchSourceRead
    private var onEvent: ((Event) -> Void)?
    private var unread = Data()
    private var timeout: Task<Void, Never>?

    /// `onEvent` gets `ended` at most once, and nothing after `close()`.
    init(folder: URL, applicationID: String, answerWithin: Duration = .seconds(10), onEvent: @escaping (Event) -> Void) throws {
        guard let socket = Self.findDiscord(in: folder) else { throw NotOpen() }
        self.socket = socket
        self.onEvent = onEvent
        source = DispatchSource.makeReadSource(fileDescriptor: socket, queue: .main)
        source.setEventHandler { [weak self] in MainActor.assumeIsolated { self?.read() } }
        source.setCancelHandler { Darwin.close(socket) }
        source.activate()
        timeout = Task { [weak self] in
            try? await Task.sleep(for: answerWithin)
            if !Task.isCancelled { self?.end(.noAnswer) }
        }
        send(DiscordMessage.encode(DiscordMessage.Kind.hello, ["v": 1, "client_id": applicationID]))
    }

    func show(_ activity: [String: Any]) {
        send(DiscordMessage.encode(DiscordMessage.Kind.normal, [
            "cmd": "SET_ACTIVITY", "nonce": UUID().uuidString.lowercased(),
            "args": ["pid": Int(ProcessInfo.processInfo.processIdentifier), "activity": activity],
        ]))
    }

    func close() {
        guard onEvent != nil else { return }
        onEvent = nil
        isReady = false
        timeout?.cancel()
        shutdown(socket, SHUT_RDWR) // right now, because the app may be about to quit
        source.cancel()
    }

    private func end(_ ending: Ending) {
        let tell = onEvent
        close()
        tell?(.ended(ending))
    }

    private func send(_ message: Data) {
        let sent = message.withUnsafeBytes { Darwin.write(socket, $0.baseAddress, $0.count) }
        // These messages are far smaller than the socket's room, so a short write means nobody is reading.
        // The end is told a moment later, because the owner may still be setting this conversation up.
        if sent != message.count { Task { [weak self] in self?.end(.closed) } }
    }

    private func read() {
        var chunk = [UInt8](repeating: 0, count: 64 * 1024)
        let count = Darwin.read(socket, &chunk, chunk.count)
        if count < 0, errno == EAGAIN || errno == EINTR { return }
        guard count > 0 else { return end(isReady ? .closed : .noAnswer) }
        unread.append(contentsOf: chunk[..<count])
        guard let messages = try? DiscordMessage.decode(&unread) else { return end(.noAnswer) }
        for message in messages where onEvent != nil { handle(message) }
    }

    private func handle(_ message: DiscordMessage.Received) {
        switch message.kind {
        case DiscordMessage.Kind.ping:
            send(DiscordMessage.encode(DiscordMessage.Kind.pong, message.body))
        case DiscordMessage.Kind.close:
            let refused = message.fields["code"] as? Int == 4000 || message.fields["message"] as? String == "Invalid Client ID"
            end(refused ? .unknownID : isReady ? .closed : .noAnswer)
        default:
            switch message.fields["evt"] as? String {
            case "READY":
                timeout?.cancel()
                isReady = true
                onEvent?(.ready)
            case "ERROR": onEvent?(.cardRefused)
            default: break
            }
        }
    }

    private static func findDiscord(in folder: URL) -> Int32? {
        for number in 0..<10 {
            if let socket = open(folder.appendingPathComponent("discord-ipc-\(number)").path) { return socket }
        }
        return nil
    }

    private static func open(_ path: String) -> Int32? {
        var address = sockaddr_un()
        address.sun_family = sa_family_t(AF_UNIX)
        let bytes = Array(path.utf8)
        guard bytes.count < MemoryLayout.size(ofValue: address.sun_path) else { return nil }
        withUnsafeMutableBytes(of: &address.sun_path) { $0.copyBytes(from: bytes) }
        let socket = Darwin.socket(AF_UNIX, SOCK_STREAM, 0)
        guard socket >= 0 else { return nil }
        let connected = withUnsafePointer(to: &address) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { Darwin.connect(socket, $0, socklen_t(MemoryLayout<sockaddr_un>.size)) }
        }
        var yes: Int32 = 1
        // Without the first option, writing to a Discord that just quit would end this app too.
        guard connected == 0, setsockopt(socket, SOL_SOCKET, SO_NOSIGPIPE, &yes, socklen_t(MemoryLayout<Int32>.size)) == 0,
              fcntl(socket, F_SETFL, O_NONBLOCK) == 0, fcntl(socket, F_SETFD, FD_CLOEXEC) == 0 else {
            Darwin.close(socket)
            return nil
        }
        return socket
    }
}
