// The app icon, the picture at the top of the GitHub page, and the one behind the icons in the download's window.
import SwiftUI

struct AppIconView: View {
    var body: some View {
        Logo(size: 824).clipShape(RoundedRectangle(cornerRadius: 186, style: .continuous)).frame(width: 1024, height: 1024)
    }
}

struct Banner: View {
    var body: some View {
        ZStack(alignment: .leading) {
            Look.fade
            CardView(words: "Claude is working", time: "12:34")
                .background { RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color(0x262320)).shadow(color: .black.opacity(0.25), radius: 14, y: 6) }
                .environment(\.colorScheme, .dark).scaleEffect(1.32).position(x: 990, y: 170)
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

/// Tools/disk-image.applescript puts the icons on it.
struct DiskImageView: View {
    var body: some View {
        ZStack {
            Color(0xFAF6F1)
            VStack(spacing: 6) {
                Text("Drag Claude Presence into Applications").font(.system(size: 26, weight: .bold, design: .rounded))
                Text("Then open it from there.").font(.system(size: 15, weight: .medium, design: .rounded))
            }
            .foregroundStyle(Look.ink)
            .position(x: 300, y: 62)
            Image(systemName: "arrow.right")
                .font(.system(size: 44, weight: .bold)).foregroundStyle(Look.accent)
                .position(x: 300, y: 208)
            Look.button.frame(height: 96).position(x: 300, y: 392)
            FirstOpenNote().foregroundStyle(.white).position(x: 300, y: 388)
        }
        .frame(width: 600, height: 440)
    }
}
