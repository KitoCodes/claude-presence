import AppKit

/// The menu bar version of the logo. The dot tells the state, because macOS picks the colour:
/// full when the card is on, a ring when it isn't, an exclamation mark when it needs you.
enum MenuBarGlyph {
    enum Shape: CaseIterable { case resting, on, needsYou }

    static func shape(for status: Status) -> Shape { status == .on ? .on : status.needsYou ? .needsYou : .resting }

    static func image(_ shape: Shape) -> NSImage {
        let image = NSImage(size: NSSize(width: 18, height: 18), flipped: true) { _ in
            draw(shape)
            return true
        }
        image.isTemplate = true
        return image
    }

    private static func draw(_ shape: Shape) {
        guard let context = NSGraphicsContext.current else { return }
        NSColor.black.setFill()
        NSColor.black.setStroke()
        NSBezierPath(roundedRect: NSRect(x: 1, y: 2.5, width: 15, height: 12), xRadius: 2.8, yRadius: 2.8).fill()

        // The prompt and the room around the dot are cut out of the window.
        context.compositingOperation = .destinationOut
        let prompt = NSBezierPath()
        prompt.move(to: NSPoint(x: 4, y: 5.6))
        prompt.line(to: NSPoint(x: 6.4, y: 7.8))
        prompt.line(to: NSPoint(x: 4, y: 10))
        prompt.lineWidth = 1.6
        prompt.lineCapStyle = .round
        prompt.lineJoinStyle = .round
        prompt.stroke()
        let dot = NSPoint(x: 13.9, y: 12.9)
        circle(dot, 4.6).fill()
        context.compositingOperation = .sourceOver
        switch shape {
        case .on: circle(dot, 3.1).fill()
        case .resting:
            let ring = circle(dot, 2.4)
            ring.lineWidth = 1.4
            ring.stroke()
        case .needsYou:
            NSBezierPath(roundedRect: NSRect(x: 13, y: 9.2, width: 1.8, height: 4.8), xRadius: 0.9, yRadius: 0.9).fill()
            circle(NSPoint(x: 13.9, y: 15.8), 1.05).fill()
        }
    }

    private static func circle(_ center: NSPoint, _ radius: Double) -> NSBezierPath {
        NSBezierPath(ovalIn: NSRect(x: center.x - radius, y: center.y - radius, width: radius * 2, height: radius * 2))
    }
}
