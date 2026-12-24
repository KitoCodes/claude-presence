import ServiceManagement

/// Whether macOS opens this app when you log in. macOS keeps the setting, so ask it every time.
enum LoginItem {
    static func isTurnedOn() -> Bool { SMAppService.mainApp.status == .enabled }

    /// Returns what to tell the user when it didn't work.
    static func set(_ on: Bool) -> String? {
        do {
            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        } catch {
            return "macOS didn't allow it: \(error.localizedDescription)"
        }
        guard on, !isTurnedOn() else { return nil }
        return "Allow Claude Presence in System Settings, under General, then Login Items."
    }
}
