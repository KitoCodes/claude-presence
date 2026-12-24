// Draws the banner, the icon and the example cards into docs/. Run it with Tools/pictures.sh.
import AppKit
import SwiftUI

let folder = URL(fileURLWithPath: CommandLine.arguments[1])

extension Color {
    init(_ hex: UInt32) {
        self.init(red: Double(hex >> 16 & 255) / 255, green: Double(hex >> 8 & 255) / 255, blue: Double(hex & 255) / 255)
    }
    static let ink = Color(0x2B2140)
}

/// The parrot, 100 by 120 points: chatting, waiting for you, or part of a swarm.
struct Parrot: View {
    enum Face { case chatting, waiting, swarming }
    var face: Face
    var feathers = [Color(0xFF7A66), Color(0xE8483F)]
    var wings = [Color(0x3FA9F5), Color(0x2673D9)]

    var body: some View {
        ZStack {
            // Tail and crest sit behind the body.
            Capsule().fill(wings[1]).frame(width: 13, height: 40).rotationEffect(.degrees(12)).position(x: 40, y: 98)
            Capsule().fill(feathers[1]).frame(width: 13, height: 44).position(x: 50, y: 98)
            Capsule().fill(Color(0xFFC63D)).frame(width: 13, height: 40).rotationEffect(.degrees(-12)).position(x: 60, y: 98)
            ForEach([-24.0, 0, 24], id: \.self) { angle in
                Capsule().fill(Color(0xFFC63D)).frame(width: 8, height: 24)
                    .rotationEffect(.degrees(face == .waiting ? angle * 1.6 : angle), anchor: .bottom).position(x: 50, y: 10)
            }
            Capsule(style: .circular).fill(LinearGradient(colors: feathers, startPoint: .top, endPoint: .bottom))
                .frame(width: 72, height: 92).position(x: 50, y: 58)
            ForEach([-1.0, 1], id: \.self) { side in
                Ellipse().fill(LinearGradient(colors: wings, startPoint: .top, endPoint: .bottom))
                    .frame(width: 20, height: 46)
                    .rotationEffect(.degrees(side * (face == .swarming ? -58 : -10)), anchor: .top)
                    .position(x: 50 + side * 35, y: 78)
                Ellipse().fill(.white).frame(width: 25, height: 29).position(x: 50 + side * 14, y: 39)
                eye.position(x: 50 + side * 12, y: 40)
            }
            Beak(open: face != .waiting).frame(width: 24, height: 26).position(x: 50, y: 61)
        }
        .frame(width: 100, height: 120)
    }

    private var eye: some View {
        Capsule().fill(Color.ink).frame(width: 8, height: 13).offset(y: face == .waiting ? -4 : 0)
    }
}

struct Beak: View {
    var open: Bool
    var body: some View {
        ZStack(alignment: .top) {
            if open { Ellipse().fill(Color.ink).frame(width: 14, height: 17).offset(y: 9) }
            Path { path in
                path.move(to: CGPoint(x: 1, y: 8))
                path.addQuadCurve(to: CGPoint(x: 23, y: 8), control: CGPoint(x: 12, y: -8))
                path.addQuadCurve(to: CGPoint(x: 12, y: 21), control: CGPoint(x: 21, y: 17))
                path.addQuadCurve(to: CGPoint(x: 1, y: 8), control: CGPoint(x: 3, y: 17))
            }
            .fill(LinearGradient(colors: [Color(0xFFD65A), Color(0xF7A325)], startPoint: .top, endPoint: .bottom))
        }
    }
}

/// The parrot with two friends in other colours.
struct Swarm: View {
    var body: some View {
        ZStack {
            Parrot(face: .swarming, feathers: [Color(0x6FD08C), Color(0x35A866)], wings: [Color(0xFFC63D), Color(0xF7A325)])
                .scaleEffect(0.72).offset(x: -84, y: 12)
            Parrot(face: .swarming, feathers: [Color(0x62B6F7), Color(0x2F82DD)], wings: [Color(0xFF7A66), Color(0xE8483F)])
                .scaleEffect(0.72).offset(x: 84, y: 12)
            Parrot(face: .chatting)
        }
    }
}

let sky = LinearGradient(colors: [Color(0x8E8BF5), Color(0x5A54D6)], startPoint: .top, endPoint: .bottom)

struct Icon: View {
    var body: some View {
        ZStack {
            sky
            Parrot(face: .chatting).scaleEffect(7.4).offset(y: 30)
        }
        .frame(width: 1024, height: 1024)
    }
}

struct Bubble: Shape {
    func path(in rect: CGRect) -> Path {
        var tip = Path()
        tip.move(to: CGPoint(x: rect.minX + 6, y: rect.maxY - 40))
        tip.addLine(to: CGPoint(x: rect.minX - 20, y: rect.maxY - 12))
        tip.addLine(to: CGPoint(x: rect.minX + 26, y: rect.maxY - 8))
        tip.closeSubpath()
        return Path(roundedRect: rect, cornerRadius: 26, style: .continuous).union(tip)
    }
}

/// The picture at the top of the GitHub page.
struct Banner: View {
    var body: some View {
        ZStack(alignment: .leading) {
            sky
            Parrot(face: .chatting).scaleEffect(2.35).position(x: 850, y: 186)
            VStack(alignment: .leading, spacing: 3) {
                Text("Claude is working").fontWeight(.bold)
                Text("Editing files")
            }
            .font(.system(size: 24, design: .rounded)).foregroundStyle(Color.ink)
            .padding(.horizontal, 22).padding(.vertical, 18)
            .background(Bubble().fill(.white))
            .position(x: 1112, y: 112)
            VStack(alignment: .leading, spacing: 10) {
                Text("Chatty Parrot").font(.system(size: 84, weight: .bold, design: .rounded))
                Text("Tells your Discord friends\nwhat Claude is up to.")
                    .font(.system(size: 31, weight: .medium, design: .rounded)).lineSpacing(4)
            }
            .foregroundStyle(.white)
            .padding(.leading, 72)
        }
        .frame(width: 1280, height: 340)
        .clipShape(RoundedRectangle(cornerRadius: 44, style: .continuous))
    }
}

/// An example of the card, with the mood shown big above it.
struct Card<Art: View>: View {
    var first: String, second: String?, time: String
    @ViewBuilder var art: Art
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(spacing: 0) {
            ZStack { sky; art.offset(y: 14) }.frame(height: 164).clipped()
            VStack(alignment: .leading, spacing: 8) {
                Text("Playing").font(.system(size: 12, weight: .semibold))
                HStack(spacing: 12) {
                    Icon().scaleEffect(56.0 / 1024).frame(width: 56, height: 56).clipShape(RoundedRectangle(cornerRadius: 10))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Claude").font(.system(size: 14, weight: .bold))
                        Text(first).font(.system(size: 13))
                        Text(second ?? " ").font(.system(size: 13))
                        Text(time).font(.system(size: 12, weight: .semibold, design: .monospaced))
                            .foregroundStyle(scheme == .dark ? Color(0x5BC98A) : Color(0x1F7A48))
                    }
                    .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
        }
        .foregroundStyle(scheme == .dark ? .white : Color.ink)
        .frame(width: 330)
        .background(scheme == .dark ? Color(0x232329) : Color(0xF3F2FA))
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
    }
}

@MainActor func png(_ view: some View, scale: CGFloat = 2, dark: Bool = false, _ name: String) throws {
    let renderer = ImageRenderer(content: view.environment(\.colorScheme, dark ? .dark : .light))
    renderer.scale = scale
    let bitmap = NSBitmapImageRep(cgImage: renderer.cgImage!)
    try bitmap.representation(using: .png, properties: [:])!.write(to: folder.appendingPathComponent("\(name).png"))
}

try png(Banner(), "banner")
try png(Icon(), scale: 1, "icon")
for dark in [false, true] {
    let look = dark ? "dark" : "light"
    try png(Card(first: "Claude is working", second: "Editing files · Opus 5.6", time: "12:34") { Parrot(face: .chatting) }, dark: dark, "working-\(look)")
    try png(Card(first: "Claude is waiting for Ana", second: "It has a question", time: "20:08") { Parrot(face: .waiting) }, dark: dark, "waiting-\(look)")
    try png(Card(first: "Ana is swarming agents in Claude", second: "3 chats at once · Opus 5.6", time: "41:15") { Swarm() }, dark: dark, "swarm-\(look)")
}
