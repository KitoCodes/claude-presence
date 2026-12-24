import Foundation

/// What you chose. Every value in here has been checked.
struct Settings: Equatable {
    var isOn = false
    var name: String?
    var applicationID: String?
    var logo: String?
    var appearance = Appearance.automatic

    /// 1 to 40 letters on one line. Some emoji count as several letters, because Discord counts them that way.
    static func name(from text: String) -> String? {
        let words = text.components(separatedBy: .whitespacesAndNewlines.union(.controlCharacters)).filter { !$0.isEmpty }
        let name = words.joined(separator: " ")
        return (1...40).contains(name.utf16.count) ? name : nil
    }

    /// 17 to 20 digits.
    static func applicationID(from text: String) -> String? {
        let digits = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return (17...20).contains(digits.utf8.count) && digits.utf8.allSatisfy { (48...57).contains($0) } ? digits : nil
    }

    /// An https link of up to 256 letters.
    static func logo(from text: String) -> String? {
        let link = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard link.utf16.count <= 256, !link.contains(where: \.isWhitespace),
              let parts = URLComponents(string: link), parts.scheme == "https", parts.host?.isEmpty == false else { return nil }
        return link
    }
}

/// Keeps the settings in the Mac's normal place for them, and checks them again when it reads them.
extension Settings {
    init(from store: UserDefaults) {
        isOn = store.bool(forKey: "isOn")
        name = store.string(forKey: "name").flatMap(Self.name)
        applicationID = store.string(forKey: "applicationID").flatMap(Self.applicationID)
        logo = store.string(forKey: "logo").flatMap(Self.logo)
        appearance = store.string(forKey: "appearance").flatMap(Appearance.init) ?? .automatic
    }

    func save(to store: UserDefaults) {
        store.set(isOn, forKey: "isOn")
        store.set(name, forKey: "name")
        store.set(applicationID, forKey: "applicationID")
        store.set(logo, forKey: "logo")
        store.set(appearance.rawValue, forKey: "appearance")
    }
}
