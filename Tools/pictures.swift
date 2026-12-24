// Draws the logo, the banner, the pictures on the card and the examples into docs/. Run it with Tools/pictures.sh.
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

/// One square picture for the card: a few letters, or a drawing on a 100 by 100 grid.
struct Tile: View {
    var name: String, colors: [Color], ink = Color.white, letters: String?
    var draw: @MainActor (inout Path) -> Void = { _ in }

    var body: some View {
        ZStack {
            fade(colors)
            if let letters {
                Text(letters).font(.system(size: letters.count > 3 ? 29 : letters.count > 2 ? 36 : 52, weight: .heavy, design: .rounded)).foregroundStyle(ink)
            } else {
                Path { draw(&$0) }.stroke(ink, style: StrokeStyle(lineWidth: 8, lineCap: .round, lineJoin: .round))
            }
        }
        .frame(width: 100, height: 100)
    }
}

@MainActor func word(_ name: String, _ letters: String, _ top: UInt32, _ bottom: UInt32, ink: Color = .white) -> Tile {
    Tile(name: name, colors: [Color(top), Color(bottom)], ink: ink, letters: letters)
}
@MainActor func drawing(_ name: String, _ top: UInt32, _ bottom: UInt32, _ draw: @escaping @MainActor (inout Path) -> Void) -> Tile {
    Tile(name: name, colors: [Color(top), Color(bottom)], letters: nil, draw: draw)
}
func line(_ path: inout Path, _ points: (Double, Double)..., close: Bool = false) {
    path.addLines(points.map { CGPoint(x: $0.0, y: $0.1) })
    if close { path.closeSubpath() }
}
func circle(_ path: inout Path, _ x: Double, _ y: Double, _ radius: Double) {
    path.addEllipse(in: CGRect(x: x - radius, y: y - radius, width: radius * 2, height: radius * 2))
}
func window(_ path: inout Path, _ rect: CGRect) { path.addRoundedRect(in: rect, cornerSize: CGSize(width: 9, height: 9)) }

let tiles = [
    drawing("working", 0xF08A64, 0xD45D3A) { window(&$0, CGRect(x: 20, y: 26, width: 60, height: 48)); line(&$0, (34, 42), (42, 50), (34, 58)); line(&$0, (52, 58), (64, 58)) },
    drawing("waiting", 0x7C86A8, 0x515A7C) { circle(&$0, 50, 50, 28); line(&$0, (50, 34), (50, 51), (62, 58)) },
    drawing("question", 0xF5B740, 0xDE8E16) {
        $0.move(to: CGPoint(x: 37, y: 39))
        $0.addCurve(to: CGPoint(x: 50, y: 58), control1: CGPoint(x: 38, y: 16), control2: CGPoint(x: 78, y: 32))
        line(&$0, (50, 75), (50, 75.1))
    },
    drawing("swarming", 0xA875F5, 0x7440D0) {
        for (x, y) in [(20.0, 20.0), (56, 20), (20, 56), (56, 56)] { window(&$0, CGRect(x: x, y: y, width: 24, height: 24)) }
    },
    drawing("thinking", 0x8B93F8, 0x5A62DC) { for x in [28.0, 50, 72] { circle(&$0, x, 50, 2.5) } },
    drawing("editing", 0x3FB6E8, 0x1C83C4) { line(&$0, (26, 74), (30, 57), (61, 26), (74, 39), (43, 70), close: true); line(&$0, (52, 35), (65, 48)) },
    drawing("reading", 0x45C2A5, 0x1F9279) { window(&$0, CGRect(x: 27, y: 20, width: 46, height: 60)); for y in [38.0, 50, 62] { line(&$0, (41, y), (59, y)) } },
    drawing("commands", 0x4A4E69, 0x26283A) { line(&$0, (26, 32), (44, 50), (26, 68)); line(&$0, (53, 68), (75, 68)) },
    drawing("helpers", 0xEE7FB2, 0xCB4A87) { line(&$0, (50, 37), (30, 61)); line(&$0, (50, 37), (70, 61)); circle(&$0, 50, 29, 8); circle(&$0, 27, 68, 8); circle(&$0, 73, 68, 8) },
    drawing("searching", 0x57B8F0, 0x2C7FD6) { circle(&$0, 45, 45, 20); line(&$0, (60, 60), (76, 76)) },
    drawing("browser", 0x4FA3F7, 0x2A6BDB) { window(&$0, CGRect(x: 18, y: 24, width: 64, height: 52)); line(&$0, (18, 41), (82, 41)) },
    drawing("mac", 0x9AA1B5, 0x656C82) { line(&$0, (34, 22), (34, 70), (46, 59), (54, 77), (62, 73), (54, 56), (70, 54), close: true) },
    word("js", "JS", 0xFBE45A, 0xF0CB1E, ink: .ink), word("ts", "TS", 0x4A90DC, 0x2D6DB5), word("react", "JSX", 0x2F3546, 0x1B1F2B, ink: Color(0x67DCF8)),
    word("py", "PY", 0x4C8CC4, 0x2F6493, ink: Color(0xFFD94F)), word("swift", "SW", 0xFA8A4B, 0xEE4F32), word("html", "HTML", 0xF2794B, 0xDB4A22),
    word("css", "CSS", 0x8A5BD0, 0x62369E), word("json", "{ }", 0x5B6072, 0x363A49), word("yaml", "YML", 0xD85B6A, 0xAF3040), word("md", "MD", 0x5F6F86, 0x3C495D),
    word("sh", "SH", 0x5AAE5C, 0x34803A), word("java", "JV", 0xE58A3A, 0xBC5D18), word("kt", "KT", 0xB06CF0, 0x7746DB), word("cs", "C#", 0x9A5FCB, 0x6B3A9C),
    word("c", "C", 0x7590C8, 0x4B659E), word("cpp", "C++", 0x4C86C6, 0x265A97), word("go", "GO", 0x35BEDD, 0x078FB0), word("rs", "RS", 0xC98A63, 0x94573A),
    word("lua", "LUA", 0x3F4FC0, 0x20297F), word("rb", "RB", 0xDC4C4C, 0xA82626), word("php", "PHP", 0x8C93C8, 0x5F679F), word("sql", "SQL", 0x3E9BB0, 0x226E82),
]
@MainActor func tile(_ name: String) -> Tile { tiles.first { $0.name == name }! }

/// An example of the card, laid out like Discord's.
struct Card: View {
    var picture: String, first: String, second: String, time: String
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let dark = scheme == .dark
        VStack(alignment: .leading, spacing: 10) {
            Text("Playing").font(.system(size: 12, weight: .semibold))
            HStack(spacing: 14) {
                ZStack(alignment: .bottomTrailing) {
                    tile(picture).scaleEffect(0.8).frame(width: 80, height: 80).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    Logo().scaleEffect(26.0 / 1024).frame(width: 26, height: 26).clipShape(Circle())
                        .padding(3).background(dark ? Color(0x232428) : Color(0xF2F3F7), in: Circle()).offset(x: 7, y: 7)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Claude").font(.system(size: 15, weight: .bold))
                    Text(first).font(.system(size: 13))
                    Text(second).font(.system(size: 13))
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
            Card(picture: "js", first: "Claude is working", second: "Editing JavaScript · Opus 5.6", time: "12:34")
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

/// Every picture side by side.
struct Sheet: View {
    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.fixed(64), spacing: 12), count: 10), spacing: 12) {
            ForEach(tiles, id: \.name) { $0.scaleEffect(0.64).frame(width: 64, height: 64).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous)) }
        }
        .frame(width: 748)
    }
}

@MainActor func png(_ view: some View, scale: CGFloat = 2, dark: Bool = false, _ name: String) throws {
    let renderer = ImageRenderer(content: view.environment(\.colorScheme, dark ? .dark : .light))
    renderer.scale = scale
    let bitmap = NSBitmapImageRep(cgImage: renderer.cgImage!)
    try bitmap.representation(using: .png, properties: [:])!.write(to: folder.appendingPathComponent("\(name).png"))
}

try FileManager.default.createDirectory(at: folder.appendingPathComponent("card"), withIntermediateDirectories: true)
for tile in tiles { try png(tile, scale: 5.12, "card/\(tile.name)") }
try png(Logo(), scale: 0.5, "card/logo")
try png(Logo(), scale: 1, "icon")
try png(Banner(), "banner")
try png(Sheet(), "pictures")
for dark in [false, true] {
    let look = dark ? "dark" : "light"
    try png(Card(picture: "py", first: "Claude is working", second: "Editing Python · Opus 5.6", time: "12:34"), dark: dark, "working-\(look)")
    try png(Card(picture: "question", first: "Claude is waiting for Ana", second: "It has a question", time: "20:08"), dark: dark, "waiting-\(look)")
    try png(Card(picture: "swarming", first: "Ana is swarming agents in Claude", second: "3 chats at once · Opus 5.6", time: "41:15"), dark: dark, "swarm-\(look)")
}
