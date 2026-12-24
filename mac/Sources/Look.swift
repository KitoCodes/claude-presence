import SwiftUI

extension Color {
    init(_ hex: UInt32) {
        self.init(.sRGB, red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255)
    }
}

/// The colours of Claude Presence. The Windows app uses the same ones.
enum Look {
    static let fade = LinearGradient(colors: [Color(0xD97757), Color(0xB9532F)], startPoint: .top, endPoint: .bottom)
    static let ink = Color(0x2B211C)
    static let online = Color(0x2DBE6C)
    /// Switches.
    static let accent = Color(0xC4623D)
    /// Buttons and the band behind the card. White words need this darker one to read well.
    static let button = Color(0xB9532F)
    /// The band when friends see nothing.
    static let resting = Color(0x6E625A)

    static func window(_ scheme: ColorScheme) -> Color { scheme == .dark ? Color(0x262320) : Color(0xFAF6F1) }
    static func box(_ scheme: ColorScheme) -> Color { scheme == .dark ? Color(0x332F2B) : .white }
    static func link(_ scheme: ColorScheme) -> Color { scheme == .dark ? Color(0xEE9C7D) : Color(0xA94824) }
    static func good(_ scheme: ColorScheme) -> Color { scheme == .dark ? Color(0x5BC98A) : Color(0x1F7A48) }
    static func bad(_ scheme: ColorScheme) -> Color { scheme == .dark ? Color(0xFF8F86) : Color(0xB3261E) }
}

/// A terminal window with an "online" dot: Claude Code, on your profile. 100 by 100 points.
struct Mark: View {
    var body: some View {
        ZStack {
            // The window leaves a gap around the dot, so the background shows through.
            RoundedRectangle(cornerRadius: 13, style: .continuous).size(width: 76, height: 60).offset(x: 12, y: 20)
                .subtracting(Circle().size(width: 38, height: 38).offset(x: 65, y: 58))
                .fill(.white)
            Prompt().stroke(Look.ink, style: StrokeStyle(lineWidth: 8, lineCap: .round, lineJoin: .round)).frame(width: 38, height: 22).offset(x: -9, y: -6)
            Circle().fill(Look.online).frame(width: 26, height: 26).offset(x: 34, y: 27)
        }
        .frame(width: 100, height: 100)
    }
}

struct Prompt: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: rect.origin)
            path.addLine(to: CGPoint(x: rect.minX + rect.width * 0.32, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.move(to: CGPoint(x: rect.minX + rect.width * 0.58, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        }
    }
}

/// The mark on its square. Drawn at any size.
struct Logo: View {
    var size: CGFloat

    var body: some View {
        ZStack { Look.fade; Mark().scaleEffect(size * 0.00742).offset(x: size * -0.029, y: size * -0.02) }.frame(width: size, height: size)
    }
}
