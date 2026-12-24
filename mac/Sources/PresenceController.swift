import Foundation

/// Keeps the Discord card in step with Claude.
@MainActor
final class PresenceController: ObservableObject {
    /// Everything outside this app, so the tests can use a pretend Claude and a pretend Discord.
    struct Surroundings {
        var look: @Sendable () async throws -> Mood?
        var discordFolder: URL
        var save: (Settings) -> Void = { _ in }
        var checkEvery: Duration = .seconds(5)
        /// Discord allows about five changes every 20 seconds.
        var betweenCards: TimeInterval = 4
        var answerWithin: Duration = .seconds(10)
        /// A wrong number stays wrong, so ask again only now and then.
        var afterRefusal: TimeInterval = 60
    }

    @Published private(set) var status: Status
    @Published private(set) var mood: Mood?
    /// When Claude was opened. The card counts from here.
    @Published private(set) var openedAt: Date?
    @Published private(set) var settings: Settings

    private let surroundings: Surroundings
    private var checks: Task<Void, Never>?
    private var discord: DiscordConnection?
    private var shown: Card?
    private var shownAt = Date.distantPast
    private var refusedAt: Date?
    private var awake: NSObjectProtocol?

    /// The last three are for the pictures, which show moments that are hard to wait for.
    init(settings: Settings, surroundings: Surroundings, status: Status = .off, mood: Mood? = nil, openedAt: Date? = nil) {
        self.settings = settings
        self.surroundings = surroundings
        self.status = status
        self.mood = mood
        self.openedAt = openedAt
    }

    func change(_ edit: (inout Settings) -> Void) {
        var new = settings
        edit(&new)
        guard new != settings else { return }
        let old = settings
        settings = new
        surroundings.save(new)
        if new.applicationID != old.applicationID || new.isOn != old.isOn || new.logo != old.logo {
            refusedAt = nil
            disconnect()
        }
        if new.isOn || old.isOn { start() }
    }

    /// Checks now, and then every few seconds while the card is switched on.
    func start() {
        checks?.cancel()
        guard settings.isOn else { return rest(.off) }
        guard settings.name != nil, settings.applicationID != nil else { return rest(.needsSetup) }
        // Without this macOS slows down apps that have no open window. The Mac can still go to sleep.
        if awake == nil { awake = ProcessInfo.processInfo.beginActivity(options: .userInitiatedAllowingIdleSystemSleep, reason: "Keeps the Discord card up to date") }
        checks = Task { [weak self, every = surroundings.checkEvery] in
            while !Task.isCancelled {
                await self?.check()
                try? await Task.sleep(for: every)
            }
        }
    }

    /// Takes the card away. The switch stays how it is.
    func stop() {
        checks?.cancel()
        rest(.off)
    }

    private func rest(_ status: Status) {
        disconnect()
        self.status = status
        mood = nil
        openedAt = nil
        if let awake { ProcessInfo.processInfo.endActivity(awake) }
        awake = nil
    }

    private func disconnect() {
        discord?.close()
        discord = nil
        shown = nil
    }

    private func check() async {
        let seen: Mood?
        do {
            seen = try await surroundings.look()
            if Task.isCancelled { return }
        } catch {
            if Task.isCancelled { return }
            // An old card could say something that isn't true any more.
            disconnect()
            mood = nil
            status = .cantLook
            return
        }
        if mood != seen { mood = seen }
        guard seen != nil else {
            openedAt = nil
            disconnect()
            status = .claudeClosed
            return
        }
        if openedAt == nil { openedAt = .now }
        if let discord {
            if discord.isReady { showCard() }
        } else {
            connect()
        }
    }

    private func connect() {
        guard let applicationID = settings.applicationID else { return }
        if let refusedAt, Date.now.timeIntervalSince(refusedAt) < surroundings.afterRefusal {
            status = .unknownID // Claude may have been closed in between
            return
        }
        do {
            discord = try DiscordConnection(folder: surroundings.discordFolder, applicationID: applicationID,
                                            answerWithin: surroundings.answerWithin) { [weak self] in self?.hear($0) }
            if !status.isProblem { status = .connecting }
        } catch {
            status = .discordClosed
        }
    }

    private func hear(_ event: DiscordConnection.Event) {
        switch event {
        case .ready:
            refusedAt = nil
            status = .on
            showCard()
        case .cardRefused:
            status = .cardRefused
        case .ended(let ending):
            discord = nil
            shown = nil
            switch ending {
            case .closed: status = .discordClosed
            case .noAnswer: status = .noAnswer
            case .unknownID:
                refusedAt = .now
                status = .unknownID
            }
        }
    }

    private func showCard() {
        guard let discord, let mood, let openedAt, let name = settings.name else { return }
        let card = Card(mood: mood, name: name, logo: settings.logo)
        guard card != shown, shown == nil || Date.now.timeIntervalSince(shownAt) >= surroundings.betweenCards else { return }
        discord.show(card.activity(since: openedAt))
        shown = card
        shownAt = .now
        if status == .cardRefused { status = .on } // Discord says so again if it minds this one too
    }
}
