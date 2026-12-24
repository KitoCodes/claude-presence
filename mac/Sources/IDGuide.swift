import SwiftUI

/// How to get the Application ID. The window and the setup both show it.
struct IDGuide: View {
    static let page = URL(string: "https://discord.com/developers/applications")!

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            BigButton("Open Discord's Page") { NSWorkspace.shared.open(Self.page) }
            step(1, "Sign in, and press **New Application**.")
            step(2, "Call it something like **My AI**. Discord refuses names with “Claude” in them, but your card will still say Claude.")
            step(3, "Find **Application ID** and press **Copy**.")
            step(4, "Paste it here. It's public, so that's safe. Never share a token or your password.")
        }
    }

    private func step(_ number: Int, _ text: LocalizedStringKey) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text("\(number)").font(.callout.weight(.bold)).foregroundStyle(.white)
                .frame(width: 22, height: 22).background(Look.button, in: Circle())
            Text(text).fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}
