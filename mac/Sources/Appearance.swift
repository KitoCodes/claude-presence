import SwiftUI

enum Appearance: String, CaseIterable {
    case automatic, light, dark

    var name: String { self == .automatic ? "Same as Mac" : rawValue.capitalized }

    /// nil follows the Mac.
    var native: NSAppearance? {
        switch self {
        case .automatic: nil
        case .light: NSAppearance(named: .aqua)
        case .dark: NSAppearance(named: .darkAqua)
        }
    }
}

/// Makes the surrounding window light or dark. Not `NSApp.appearance`: that could also reach the menu bar icon,
/// which has to match the menu bar and not the window.
struct WindowAppearance: NSViewRepresentable {
    var appearance: Appearance

    func makeNSView(context: Context) -> Probe { Probe() }
    func updateNSView(_ view: Probe, context: Context) { view.wanted = appearance }

    final class Probe: NSView {
        var wanted = Appearance.automatic { didSet { apply() } }
        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            apply()
        }
        private func apply() { window?.appearance = wanted.native }
    }
}
