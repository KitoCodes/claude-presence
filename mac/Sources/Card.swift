import Foundation

/// What Claude is up to. There is no fourth kind, and nothing here knows what the work is about.
enum Mood: CaseIterable { case working, swarming, waiting }

/// Everything Discord gets to see. It never says what Claude is working on.
struct Card: Equatable {
    static let title = "Claude"
    static let defaultLogo = "https://raw.githubusercontent.com/KitoCodes/claude-presence/main/docs/icon.png?v=2"

    var words: String
    var logo: String

    init(mood: Mood, name: String, logo: String?) {
        words = switch mood {
        case .working: "Claude is working"
        case .swarming: "\(name) is swarming agents in Claude"
        case .waiting: "Claude is waiting for \(name)"
        }
        self.logo = logo ?? Self.defaultLogo
    }

    /// The card in Discord's own words. Without `name` it would show the application's name.
    func activity(since start: Date) -> [String: Any] {
        [
            "name": Self.title,
            "details": words,
            "assets": ["large_image": logo, "large_text": "Claude Code"],
            "timestamps": ["start": Int((start.timeIntervalSince1970 * 1000).rounded())],
            "instance": false,
        ]
    }
}
