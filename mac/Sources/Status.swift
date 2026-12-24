/// What is happening right now, and the plain words for it.
enum Status: Equatable, CaseIterable {
    case off, needsSetup, claudeClosed, discordClosed, connecting, on, unknownID, noAnswer, cardRefused, cantLook

    var headline: String {
        switch self {
        case .off: "Your card is off"
        case .needsSetup: "Almost ready"
        case .claudeClosed: "Claude Code isn't open"
        case .discordClosed: "Discord isn't open"
        case .connecting: "Talking to Discord…"
        case .on: "Your card is on"
        case .unknownID: "Discord doesn't know that number"
        case .noAnswer: "Discord isn't answering"
        case .cardRefused: "Discord didn't take the card"
        case .cantLook: "I can't see what Claude is doing"
        }
    }

    var advice: String {
        switch self {
        case .off: "Flip the switch to show it to your friends."
        case .needsSetup: "Fill in your name and your Application ID."
        case .claudeClosed: "Or it has been quiet for an hour. Your card shows up when you use it."
        case .discordClosed: "Open the Discord app on this Mac. Your card shows up by itself."
        case .connecting: "This takes a few seconds."
        case .on: "Friends see it on your Discord profile."
        case .unknownID: "Copy the Application ID again and paste it here."
        case .noAnswer: "I'll keep trying. If this stays, quit Discord and open it again."
        case .cardRefused: "Check your logo link, or clear it. Then switch the card off and on."
        case .cantLook: "I'll keep trying. If this stays, quit me and open me again."
        }
    }

    /// Something only you can fix.
    var needsYou: Bool { [.needsSetup, .unknownID, .cardRefused].contains(self) }
    /// Something went wrong, so trying again must not hide it until it works.
    var isProblem: Bool { [.unknownID, .noAnswer, .cardRefused].contains(self) }
}
