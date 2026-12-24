import SwiftUI

/// An example of the card, laid out like Discord's.
struct CardView: View {
    var words: String
    var time: String
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Playing").font(.system(size: 12, weight: .semibold))
            HStack(spacing: 14) {
                Logo(size: 80).clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                VStack(alignment: .leading, spacing: 2) {
                    Text(Card.title).font(.system(size: 15, weight: .bold))
                    Text(words).font(.system(size: 13)).lineLimit(3).fixedSize(horizontal: false, vertical: true)
                    Text(time).font(.system(size: 12, weight: .semibold, design: .monospaced)).foregroundStyle(Look.good(scheme))
                }
                Spacer(minLength: 0)
            }
        }
        .padding(16)
        .frame(width: 344, alignment: .leading)
        .foregroundStyle(scheme == .dark ? .white : Look.ink)
        .background(Look.window(scheme), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    /// Like Discord writes it: 4:05, or 1:04:05.
    static func time(from start: Date, to now: Date) -> String {
        let seconds = max(0, Int(now.timeIntervalSince(start)))
        let (hours, minutes) = (seconds / 3600, seconds / 60 % 60)
        return hours > 0 ? String(format: "%d:%02d:%02d", hours, minutes, seconds % 60) : String(format: "%d:%02d", minutes, seconds % 60)
    }
}

/// The card on its coloured band. Colourful means friends can see it.
struct Preview: View {
    var status: Status
    var mood: Mood?
    var openedAt: Date?
    var name: String
    var hasOwnLogo = false

    private var isLive: Bool { status == .on && mood != nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(isLive ? "What your friends see" : "An example. Friends see nothing right now.")
                .font(.callout.weight(.semibold)).foregroundStyle(.white)
            TimelineView(.periodic(from: openedAt ?? .now, by: isLive ? 1 : 3600)) { moment in
                CardView(words: Card(mood: isLive ? mood ?? .working : .working, name: name, logo: nil).words,
                         time: isLive ? CardView.time(from: openedAt ?? moment.date, to: moment.date) : "12:34")
            }
            if hasOwnLogo { Text("On Discord, it has your own logo.").font(.callout).foregroundStyle(.white) }
        }
        .padding(.horizontal, 28)
        .padding(.vertical, 18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(isLive ? Look.button : Look.resting)
    }
}
