// Draws the logo, the banner and the examples into docs/. Run it with Tools/pictures.sh.
import AppKit
import SwiftUI

let folder = URL(fileURLWithPath: CommandLine.arguments[1])

extension Color {
    init(_ hex: UInt32) {
        self.init(red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255)
    }
    static let ink = Color(0x1E1F2B), coral = Color(0xE0724F), online = Color(0x2DBE6C)
}

let blue = [Color(0x6D7BFF), Color(0x434FE0)]
func fade(_ colors: [Color]) -> LinearGradient { LinearGradient(colors: colors, startPoint: .top, endPoint: .bottom) }

/// A terminal window with an "online" dot: Claude Code, on your profile. 100 by 100 points.
struct Mark: View {
    var dot = Color.online
    var body: some View {
        ZStack {
            ZStack {
                RoundedRectangle(cornerRadius: 13, style: .continuous).fill(.white).frame(width: 76, height: 60)
                Prompt().stroke(Color.coral, style: StrokeStyle(lineWidth: 8, lineCap: .round, lineJoin: .round)).frame(width: 38, height: 22).offset(x: -9, y: -6)
                Circle().frame(width: 38, height: 38).offset(x: 34, y: 27).blendMode(.destinationOut)
            }
            .compositingGroup()
            Circle().fill(dot).frame(width: 26, height: 26).offset(x: 34, y: 27)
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

struct Logo: View {
    var body: some View {
        ZStack { fade(blue); Mark().scaleEffect(7.6).offset(x: -30, y: -20) }.frame(width: 1024, height: 1024)
    }
}

/// An example of the card, laid out like Discord's.
struct Card: View {
    var words: String, time: String
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let dark = scheme == .dark
        VStack(alignment: .leading, spacing: 10) {
            Text("Playing").font(.system(size: 12, weight: .semibold))
            HStack(spacing: 14) {
                Logo().scaleEffect(80.0 / 1024).frame(width: 80, height: 80).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Claude").font(.system(size: 15, weight: .bold))
                    Text(words).font(.system(size: 13))
                    Text(time).font(.system(size: 12, weight: .semibold, design: .monospaced)).foregroundStyle(dark ? Color(0x5BC98A) : Color(0x1F7A48))
                }
                .lineLimit(1).fixedSize()
            }
        }
        .padding(16)
        .frame(width: 344, alignment: .leading)
        .foregroundStyle(dark ? .white : Color.ink)
        .background(dark ? Color(0x232428) : Color(0xF2F3F7), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

/// The picture at the top of the GitHub page.
struct Banner: View {
    var body: some View {
        ZStack(alignment: .leading) {
            fade(blue)
            Card(words: "Claude is working", time: "12:34")
                .environment(\.colorScheme, .dark).scaleEffect(1.32)
                .shadow(color: .black.opacity(0.25), radius: 18, y: 8).position(x: 990, y: 170)
            VStack(alignment: .leading, spacing: 10) {
                Text("Claude Presence").font(.system(size: 76, weight: .bold, design: .rounded))
                Text("Show what Claude Code is doing\non your Discord profile.").font(.system(size: 30, weight: .medium, design: .rounded)).lineSpacing(4)
            }
            .foregroundStyle(.white).padding(.leading, 64)
        }
        .frame(width: 1280, height: 340)
        .clipShape(RoundedRectangle(cornerRadius: 44, style: .continuous))
    }
}

@MainActor func png(_ view: some View, scale: CGFloat = 2, dark: Bool = false, _ name: String) throws {
    let renderer = ImageRenderer(content: view.environment(\.colorScheme, dark ? .dark : .light))
    renderer.scale = scale
    let bitmap = NSBitmapImageRep(cgImage: renderer.cgImage!)
    try bitmap.representation(using: .png, properties: [:])!.write(to: folder.appendingPathComponent("\(name).png"))
}

try png(Logo(), scale: 1, "icon")
try png(Banner(), "banner")
for dark in [false, true] {
    let look = dark ? "dark" : "light"
    try png(Card(words: "Claude is working", time: "12:34"), dark: dark, "working-\(look)")
    try png(Card(words: "Claude is waiting for Ana", time: "20:08"), dark: dark, "waiting-\(look)")
    try png(Card(words: "Ana is swarming agents in Claude", time: "41:15"), dark: dark, "swarm-\(look)")
}
