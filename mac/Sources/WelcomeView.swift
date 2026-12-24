import SwiftUI

/// Shown once, the first time Claude Presence opens.
struct WelcomeView: View {
    @ObservedObject var controller: PresenceController
    @ObservedObject var form: PresenceForm
    var finish: @MainActor () -> Void = {}
    @State var step = 0
    static let steps = 4

    var body: some View {
        WelcomeFrame(step: $step, count: Self.steps, canContinue: canContinue, lastButton: "Done", finish: finish) {
            VStack(spacing: 20) {
                switch step {
                case 0: hello
                case 1: name
                case 2: applicationID
                default: turnOn
                }
            }
        }
        .windowBackground()
        .onChange(of: step) { form.apply() }
    }

    private var canContinue: Bool {
        switch step {
        case 1: form.goodName != nil
        case 2: form.goodID != nil
        default: true
        }
    }

    @ViewBuilder private var hello: some View {
        Logo(size: 112).clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous)).padding(.top, 52).accessibilityHidden(true)
        WelcomeTitle(title: "Welcome to Claude Presence", text: "Your Discord friends see when\nClaude is working.")
        Text("Three small steps, and you're ready.").foregroundStyle(.secondary)
    }

    @ViewBuilder private var name: some View {
        WelcomeTitle(title: "What's your name?", text: "It goes on your card, like this.")
        CardView(words: Card(mood: .waiting, name: form.goodName ?? "Ana", logo: nil).words, time: "12:34")
            .overlay { RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(.quaternary) }
        Field(title: "Your name", example: "Ana", text: $form.name, isWrong: !form.name.isEmpty && form.goodName == nil,
              help: "1 to 40 letters. Your friends can see it.")
        Text("The card never says what you're working on.").foregroundStyle(.secondary)
    }

    @ViewBuilder private var applicationID: some View {
        WelcomeTitle(title: "Get a number from Discord", text: "Your card needs its own free ID. You do this once.")
        IDGuide().box()
        Field(title: "Application ID", example: "123456789012345678", text: $form.applicationID,
              isWrong: !form.applicationID.isEmpty && form.goodID == nil, help: "17 to 20 digits.")
    }

    @ViewBuilder private var turnOn: some View {
        WelcomeTitle(title: "Flip the switch", text: "Then look at your Discord profile.")
        CardSwitch(isOn: Binding(get: { controller.settings.isOn }, set: { on in form.apply(); controller.change { $0.isOn = on } }))
        StatusRow(status: controller.status).padding(.horizontal, 14)
        LoginToggle(isOn: Binding(get: { form.opensAtLogin }, set: { form.setOpensAtLogin($0) }), problem: form.loginProblem).box()
        WelcomeRow(title: "I live in your menu bar", text: "You can close this window. To open it again, click my icon at the top of the screen.") {
            Image(nsImage: MenuBarGlyph.image(.on)).resizable().renderingMode(.template).frame(width: 30, height: 30)
        }
        .padding(.horizontal, 14)
    }
}
