// Draws the icon, the documentation's pictures and every screen, light and dark. Run it with ./build.sh pictures.
import AppKit
import SwiftUI

let folder = URL(fileURLWithPath: CommandLine.arguments[1])

/// Switches and buttons only have their colour in the window you are using.
final class ActiveWindow: NSWindow {
    override var isKeyWindow: Bool { true }
    override var isMainWindow: Bool { true }
}

@MainActor func png(_ view: some View, scale: CGFloat = 2, dark: Bool = false, _ name: String) throws {
    let host = NSHostingView(rootView: view.environment(\.controlActiveState, .key))
    // Controls only draw their real look inside a window.
    let window = ActiveWindow(contentRect: .zero, styleMask: .borderless, backing: .buffered, defer: false)
    window.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
    window.backgroundColor = .clear
    window.contentView = host
    let size = host.fittingSize
    window.setContentSize(size)
    host.layoutSubtreeIfNeeded()
    RunLoop.main.run(until: .now + 0.1)
    let bitmap = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(size.width * scale), pixelsHigh: Int(size.height * scale),
                                  bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                  colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    bitmap.size = size
    host.cacheDisplay(in: host.bounds, to: bitmap)
    try bitmap.representation(using: .png, properties: [:])!.write(to: folder.appendingPathComponent("\(name).png"))
}

@MainActor func bothLooks(_ view: some View, _ name: String) throws {
    for dark in [false, true] { try png(view.clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous)), dark: dark, "\(name)-\(dark ? "dark" : "light")") }
}

/// The menu bar icon in every state, on light and dark menu bars.
struct GlyphSheet: View {
    var body: some View {
        VStack(spacing: 0) {
            ForEach([Color.white, Color.black], id: \.self) { bar in
                HStack(spacing: 18) {
                    ForEach(MenuBarGlyph.Shape.allCases, id: \.self) { Image(nsImage: MenuBarGlyph.image($0)) }
                }
                .foregroundStyle(bar == .white ? .black : .white)
                .padding(8)
                .background(bar)
            }
        }
    }
}

/// A window in some moment. Nothing here talks to Discord or looks at Claude.
@MainActor func moment(_ status: Status, _ mood: Mood? = nil, settings: Settings = ana) -> (PresenceController, PresenceForm) {
    var settings = settings
    settings.isOn = status != .off
    let controller = PresenceController(settings: settings, surroundings: .init(look: { nil }, discordFolder: folder), status: status, mood: mood,
                                        openedAt: mood == nil ? nil : .now.addingTimeInterval(-754))
    return (controller, PresenceForm(controller: controller, login: (isOn: { status == .on }, set: { _ in nil })))
}

let ana = Settings(name: "Ana", applicationID: "123456789012345678")
_ = NSApplication.shared

try png(Logo(size: 1024), scale: 1, "icon")
try png(Banner(), "banner")
for (name, mood, time) in [("working", Mood.working, "12:34"), ("waiting", .waiting, "20:08"), ("swarm", .swarming, "41:15")] {
    try bothLooks(CardView(words: Card(mood: mood, name: "Ana", logo: nil).words, time: time), name)
}
for step in OpenStep.Step.allCases {
    for dark in [false, true] { try png(OpenStep(step: step, app: "Claude Presence"), dark: dark, "open-\(step.rawValue)-\(dark ? "dark" : "light")") }
}
for scale in [1, 2] { try png(DiskImageView(), scale: CGFloat(scale), "disk-image@\(scale)x") }
try png(GlyphSheet(), scale: 6, "menu-bar")

let windows: [(String, Status, Mood?)] = [
    ("on", .on, .working), ("on-waiting", .on, .waiting), ("on-swarm", .on, .swarming), ("off", .off, nil), ("claude-closed", .claudeClosed, nil),
    ("discord-closed", .discordClosed, .working), ("connecting", .connecting, .working), ("unknown-id", .unknownID, .working),
    ("no-answer", .noAnswer, .working), ("card-refused", .cardRefused, .working), ("cant-look", .cantLook, nil),
]
for (name, status, mood) in windows {
    let (controller, form) = moment(status, mood)
    try bothLooks(MainView(controller: controller, form: form), "window-\(name)")
}
do {
    let (controller, form) = moment(.needsSetup, settings: Settings())
    try bothLooks(MainView(controller: controller, form: form), "window-needs-setup")
}
do {
    // The longest name there can be, everything typed wrong, and a logo of your own.
    var settings = ana
    settings.name = String(repeating: "Wilhelmina ", count: 3) + "Ana Lee"
    settings.logo = "https://example.com/logo.png"
    let (controller, form) = moment(.on, .swarming, settings: settings)
    try bothLooks(MainView(controller: controller, form: form), "window-long-name")
    form.name = String(repeating: "Ana ", count: 11)
    form.applicationID = "12345"
    form.logo = "http://example.com"
    try bothLooks(MainView(controller: controller, form: form), "window-wrong")
}
for (name, step, status, mood) in [("hello", 0, Status.off, Mood?.none), ("name", 1, .off, nil), ("id", 2, .off, nil), ("off", 3, .off, nil), ("on", 3, .on, .working)] {
    let (controller, form) = moment(status, mood)
    try bothLooks(WelcomeView(controller: controller, form: form, step: step), "welcome-\(name)")
}
do {
    let (controller, form) = moment(.off, settings: Settings())
    try bothLooks(WelcomeView(controller: controller, form: form, step: 1), "welcome-name-empty")
}
try bothLooks(IDGuide().padding(18).frame(width: 320).background(Color(nsColor: .windowBackgroundColor)), "guide")

try FileManager.default.createDirectory(at: folder.appendingPathComponent("AppIcon.iconset"), withIntermediateDirectories: true)
for points in [16, 32, 128, 256, 512] {
    for scale in [1, 2] { try png(AppIconView(), scale: CGFloat(points * scale) / 1024, "AppIcon.iconset/icon_\(points)x\(points)\(scale == 2 ? "@2x" : "")") }
}
