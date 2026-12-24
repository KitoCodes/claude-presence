import AppKit
import SwiftUI

/// A window that is always exactly as big as its content.
///
/// It sets its own size, between two rounds of drawing. SwiftUI can do this too, but it resizes
/// in the middle of a round, and macOS stops the app when the content changes size too often.
final class PanelWindow: NSWindow {
    init(title: String, content: some View) {
        super.init(contentRect: .zero, styleMask: [.titled, .closable, .miniaturizable], backing: .buffered, defer: false)
        self.title = title
        isReleasedWhenClosed = false
        let host = NSHostingView(rootView: content.fixedSize().onGeometryChange(for: CGSize.self) { $0.size } action: { [weak self] size in
            DispatchQueue.main.async { self?.fit(size) }
        })
        let size = host.fittingSize // it needs its real size to be centred, and there is none without sizing options
        host.sizingOptions = []
        contentView = host
        setContentSize(size)
        center()
    }

    /// Grows and shrinks at the bottom, so the title bar stays where you put it.
    private func fit(_ size: CGSize) {
        guard size.height > 0, size != contentLayoutRect.size else { return }
        var frame = frameRect(forContentRect: CGRect(origin: .zero, size: size))
        frame.origin = CGPoint(x: self.frame.minX, y: self.frame.maxY - frame.height)
        // Unless it would reach below the screen.
        if let screen = screen?.visibleFrame, frame.minY < screen.minY { frame.origin.y = min(screen.minY, screen.maxY - frame.height) }
        setFrame(frame, display: true)
    }
}
