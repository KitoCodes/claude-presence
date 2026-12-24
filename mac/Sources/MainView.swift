import SwiftUI

/// The window.
struct MainView: View {
    @ObservedObject var controller: PresenceController
    @ObservedObject var form: PresenceForm
    var quit: @MainActor () -> Void = {}
    @State private var showsGuide = false
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(spacing: 0) {
            Preview(status: controller.status, mood: controller.mood, openedAt: controller.openedAt,
                    name: form.goodName ?? controller.settings.name ?? "Ana", hasOwnLogo: controller.settings.logo != nil)
            VStack(alignment: .leading, spacing: 14) {
                StatusRow(status: controller.status)
                CardSwitch(isOn: Binding(get: { controller.settings.isOn }, set: { on in form.apply(); controller.change { $0.isOn = on } }))
                VStack(alignment: .leading, spacing: 10) {
                    Field(title: "Your name", example: "Ana", text: $form.name, isWrong: !form.name.isEmpty && form.goodName == nil,
                          help: form.name.isEmpty || form.goodName != nil ? nil : "A name has 1 to 40 letters.", isBeside: true)
                    Field(title: "Application ID", example: "123456789012345678", text: $form.applicationID,
                          isWrong: !form.applicationID.isEmpty && form.goodID == nil,
                          help: form.applicationID.isEmpty || form.goodID != nil ? nil : "It has 17 to 20 digits, and nothing else.", isBeside: true)
                    Button("Where do I find this?") { showsGuide = true }
                        .buttonStyle(.plain).foregroundStyle(Look.link(scheme)).underline()
                        .popover(isPresented: $showsGuide, arrowEdge: .trailing) { IDGuide().padding(18).frame(width: 320) }
                        .padding(.leading, 106)
                    Field(title: "Your own logo", example: "https://… (can be empty)", text: $form.logo,
                          isWrong: !form.hasNoLogo && form.goodLogo == nil,
                          help: form.hasNoLogo || form.goodLogo != nil ? nil : "Use a link to a picture that starts with https://", isBeside: true)
                }
                .box()
                VStack(spacing: 10) {
                    LoginToggle(isOn: Binding(get: { form.opensAtLogin }, set: { form.setOpensAtLogin($0) }), problem: form.loginProblem)
                    Divider()
                    HStack {
                        Text("Light or dark")
                        Spacer()
                        Picker("Light or dark", selection: Binding(get: { controller.settings.appearance }, set: { new in controller.change { $0.appearance = new } })) {
                            ForEach(Appearance.allCases, id: \.self) { Text($0.name).tag($0) }
                        }
                        .labelsHidden().fixedSize()
                    }
                }
                .box()
                HStack {
                    Text("Friends never see what you're working on.").font(.callout).foregroundStyle(.secondary)
                    Spacer()
                    Button("Quit", action: quit).help("Takes your card away too")
                }
            }
            .padding(18)
        }
        .frame(width: 400)
        .windowBackground()
    }
}
