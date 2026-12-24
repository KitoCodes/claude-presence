import SwiftUI

/// What is in the window right now. Half-typed words stay here, and only good ones go on to the controller.
@MainActor
final class PresenceForm: ObservableObject {
    @Published var name: String { didSet { if name != oldValue { applySoon() } } }
    @Published var applicationID: String { didSet { if applicationID != oldValue { applySoon() } } }
    @Published var logo: String { didSet { if logo != oldValue { applySoon() } } }
    @Published private(set) var opensAtLogin: Bool
    @Published private(set) var loginProblem: String?

    let controller: PresenceController
    private let login: (isOn: () -> Bool, set: (Bool) -> String?)
    private var applying: Task<Void, Never>?

    init(controller: PresenceController, login: (isOn: () -> Bool, set: (Bool) -> String?) = (LoginItem.isTurnedOn, LoginItem.set)) {
        self.controller = controller
        self.login = login
        name = controller.settings.name ?? ""
        applicationID = controller.settings.applicationID ?? ""
        logo = controller.settings.logo ?? ""
        opensAtLogin = login.isOn()
    }

    var goodName: String? { Settings.name(from: name) }
    var goodID: String? { Settings.applicationID(from: applicationID) }
    var goodLogo: String? { Settings.logo(from: logo) }
    var hasNoLogo: Bool { logo.trimmingCharacters(in: .whitespaces).isEmpty }

    func setOpensAtLogin(_ on: Bool) {
        loginProblem = login.set(on)
        opensAtLogin = login.isOn()
    }

    /// Waits until you stop typing, so Discord never hears about half a number.
    private func applySoon() {
        applying?.cancel()
        applying = Task { [weak self] in
            try? await Task.sleep(for: .seconds(1))
            if !Task.isCancelled { self?.apply() }
        }
    }

    func apply() {
        applying?.cancel()
        controller.change {
            if let goodName { $0.name = goodName }
            if let goodID { $0.applicationID = goodID }
            if let goodLogo { $0.logo = goodLogo } else if hasNoLogo { $0.logo = nil }
        }
    }

    /// Call when a window opens: forgets what was typed but never used, and asks macOS about the login setting again.
    func refresh() {
        apply()
        name = controller.settings.name ?? ""
        applicationID = controller.settings.applicationID ?? ""
        logo = controller.settings.logo ?? ""
        opensAtLogin = login.isOn()
        loginProblem = nil
    }
}
