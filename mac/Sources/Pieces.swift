import SwiftUI

/// The headline and the sentence that say what is happening.
struct StatusRow: View {
    var status: Status
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // The shape tells the answer as well as the colour.
            Image(systemName: symbol).font(.system(size: 24)).foregroundStyle(color).frame(width: 28).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(status.headline).font(.title3.weight(.semibold))
                Text(status.advice).foregroundStyle(.secondary)
            }
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }

    private var symbol: String {
        switch status {
        case .on: "checkmark.circle.fill"
        case .off: "moon.circle.fill"
        case .connecting: "ellipsis.circle.fill"
        case .claudeClosed, .discordClosed: "pause.circle.fill"
        case .needsSetup: "pencil.circle.fill"
        case .unknownID, .noAnswer, .cardRefused, .cantLook: "exclamationmark.circle.fill"
        }
    }

    private var color: Color {
        switch status {
        case .on: Look.good(scheme)
        case .unknownID, .noAnswer, .cardRefused, .cantLook: Look.bad(scheme)
        case .needsSetup: Look.link(scheme)
        default: .secondary
        }
    }
}

/// A switch in our own orange. macOS turns its own switches grey when you click another window.
struct OrangeSwitch: ToggleStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        Button { configuration.isOn.toggle() } label: {
            HStack {
                configuration.label
                Capsule()
                    .fill(configuration.isOn ? AnyShapeStyle(Look.accent) : AnyShapeStyle(.tertiary))
                    .frame(width: 42, height: 24)
                    .overlay(alignment: configuration.isOn ? .trailing : .leading) { Circle().fill(.white).padding(2.5) }
                    .animation(reduceMotion ? nil : .easeInOut(duration: 0.18), value: configuration.isOn)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation { Toggle(isOn: configuration.$isOn) { configuration.label } }
    }
}

/// The one big switch. The window and the setup both show it.
struct CardSwitch: View {
    @Binding var isOn: Bool

    var body: some View {
        Toggle(isOn: $isOn) {
            Text("Show my card on Discord").font(.body.weight(.medium)).frame(maxWidth: .infinity, alignment: .leading)
        }
        .toggleStyle(OrangeSwitch())
        .box()
    }
}

/// A place to type, with its name above it or beside it, and help under it.
struct Field: View {
    var title: String
    var example: String
    @Binding var text: String
    var isWrong: Bool
    var help: String?
    var isBeside = false
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        let layout = isBeside ? AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 10)) : AnyLayout(VStackLayout(alignment: .leading, spacing: 5))
        layout {
            Text(title).font(.body.weight(isBeside ? .regular : .medium)).frame(width: isBeside ? 96 : nil, alignment: .leading).accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 5) { input }
        }
    }

    @ViewBuilder private var input: some View {
        TextField(title, text: $text, prompt: Text(example))
            .labelsHidden().textFieldStyle(.roundedBorder).controlSize(.large).autocorrectionDisabled()
            .accessibilityHint(help ?? "")
        if let help {
            Text(help).font(.callout).foregroundStyle(isWrong ? AnyShapeStyle(Look.bad(scheme)) : AnyShapeStyle(.secondary))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct BigButton: View {
    var title: String
    var action: @MainActor () -> Void

    init(_ title: String, action: @escaping @MainActor () -> Void) {
        self.title = title
        self.action = action
    }

    var body: some View {
        Button(action: action) { Text(title).frame(maxWidth: .infinity) }
            .buttonStyle(.borderedProminent).tint(Look.button).controlSize(.large)
    }
}

/// macOS keeps this setting itself, so it is asked again every time the window shows.
struct LoginToggle: View {
    @Binding var isOn: Bool
    var problem: String?
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Toggle(isOn: $isOn) { Text("Open when I log in").frame(maxWidth: .infinity, alignment: .leading) }
                .toggleStyle(OrangeSwitch())
            if let problem {
                Text(problem).font(.callout).foregroundStyle(Look.bad(scheme)).fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

private struct Box: ViewModifier {
    @Environment(\.colorScheme) private var scheme

    func body(content: Content) -> some View {
        content.padding(.horizontal, 14).padding(.vertical, 12)
            .background(Look.box(scheme), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(.quaternary) }
    }
}

private struct WindowBackground: ViewModifier {
    @Environment(\.colorScheme) private var scheme
    func body(content: Content) -> some View { content.background(Look.window(scheme)) }
}

extension View {
    /// The soft box around things that belong together.
    func box() -> some View { modifier(Box()) }
    func windowBackground() -> some View { modifier(WindowBackground()) }
}
