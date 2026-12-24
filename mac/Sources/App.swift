import SwiftUI

@main
enum Start {
    static func main() {
        if let tryOut = TryOut(arguments: CommandLine.arguments) { tryOut.run() } else { ClaudePresenceApp.main() }
    }
}

struct ClaudePresenceApp: App {
    @NSApplicationDelegateAdaptor private var delegate: AppDelegate

    var body: some Scene {
        MenuBarExtra {
            MenuBarMenu(controller: delegate.controller, open: delegate.showWindow)
        } label: {
            MenuBarIcon(controller: delegate.controller)
        }
        .menuBarExtraStyle(.menu)
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    let controller: PresenceController
    private let hasWindows: Bool
    private lazy var form = PresenceForm(controller: controller)
    private var window: NSWindow?
    private var welcomeWindow: NSWindow?

    override convenience init() {
        self.init(controller: PresenceController(settings: Settings(from: .standard), surroundings: .init(
            look: { try await ClaudeWatch.look() },
            discordFolder: FileManager.default.temporaryDirectory,
            save: { $0.save(to: .standard) }
        )))
    }

    init(controller: PresenceController, hasWindows: Bool = true) {
        self.controller = controller
        self.hasWindows = hasWindows
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard hasWindows else { return controller.start() }
        if let problem = FirstOpen.currentProblem() {
            FirstOpen.explain(problem)
            exit(0) // a second copy would show a second card
        }
        controller.start()
        if FirstOpen.needsWelcome() { showWelcome() } else if !FirstOpen.openedAtLogin { showWindow() }
    }

    /// Opening the app again shows the window, because the notch can hide menu bar icons.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        showWindow()
        return false
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { false }

    func applicationWillTerminate(_ notification: Notification) {
        if hasWindows { form.apply() }
        controller.stop()
    }

    func showWindow() {
        if let welcomeWindow { return show(welcomeWindow) }
        form.refresh()
        let window = window ?? PanelWindow(title: "Claude Presence", content: MainView(controller: controller, form: form, quit: { NSApp.terminate(nil) })
            .modifier(ChosenAppearance(controller: controller)))
        window.delegate = self
        self.window = window
        show(window)
    }

    private func showWelcome() {
        let window = PanelWindow(title: "Welcome", content: WelcomeView(controller: controller, form: form) { [weak self] in self?.welcomeWindow?.close() }
            .modifier(ChosenAppearance(controller: controller)))
        window.delegate = self
        welcomeWindow = window
        show(window)
    }

    func windowWillClose(_ notification: Notification) {
        form.apply()
        guard notification.object as? NSWindow === welcomeWindow else { return }
        // Finishing, skipping and closing the welcome all end here.
        FirstOpen.welcomeSeen()
        // The window is still closing, so let that finish first.
        DispatchQueue.main.async {
            self.welcomeWindow = nil
            self.showWindow()
        }
    }

    private func show(_ window: NSWindow) {
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
        window.orderFrontRegardless() // an app without a Dock icon may not be allowed to come forward by itself
    }
}

private struct MenuBarIcon: View {
    @ObservedObject var controller: PresenceController

    var body: some View {
        Image(nsImage: MenuBarGlyph.image(MenuBarGlyph.shape(for: controller.status)))
            .accessibilityLabel("Claude Presence: \(controller.status.headline)")
    }
}

private struct MenuBarMenu: View {
    @ObservedObject var controller: PresenceController
    var open: @MainActor () -> Void

    var body: some View {
        Text(controller.status.headline)
        Toggle("Show My Card on Discord", isOn: Binding(get: { controller.settings.isOn }, set: { on in controller.change { $0.isOn = on } }))
        Divider()
        Button("Open Claude Presence", action: open)
        Button("Quit") { NSApp.terminate(nil) }
    }
}

private struct ChosenAppearance: ViewModifier {
    @ObservedObject var controller: PresenceController

    func body(content: Content) -> some View { content.background(WindowAppearance(appearance: controller.settings.appearance)) }
}
