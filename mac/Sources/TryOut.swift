import AppKit

/// Lets the tests run the real app with a pretend Discord and pretend chats:
///
///     ClaudePresence --try-out <Discord folder> <sessions folder> <application ID> <name>
///
/// It has no windows, reads and saves no settings, and quits like normal when its input ends.
@MainActor
struct TryOut {
    private let controller: PresenceController

    init?(arguments: [String]) {
        guard arguments.dropFirst().first == "--try-out" else { return nil }
        guard arguments.count == 6, let id = Settings.applicationID(from: arguments[4]), let name = Settings.name(from: arguments[5]) else {
            print("Usage: --try-out <Discord folder> <sessions folder> <application ID> <name>")
            exit(1)
        }
        let sessions = URL(fileURLWithPath: arguments[3])
        controller = PresenceController(settings: Settings(isOn: true, name: name, applicationID: id), surroundings: .init(
            look: { try await ClaudeWatch.look(in: sessions) }, discordFolder: URL(fileURLWithPath: arguments[2])
        ))
    }

    func run() {
        let app = NSApplication.shared
        let delegate = AppDelegate(controller: controller, hasWindows: false)
        app.delegate = delegate
        app.setActivationPolicy(.prohibited)
        FileHandle.standardInput.readabilityHandler = { input in
            guard input.availableData.isEmpty else { return }
            input.readabilityHandler = nil
            DispatchQueue.main.async { NSApp.terminate(nil) }
        }
        withExtendedLifetime(delegate) { app.run() }
    }
}
