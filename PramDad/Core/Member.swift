import Foundation

/// Somebody who has chosen to sign in. Nobody needs to, and the game is the same without it.
/// One small summary for each person. No name, email address, date of birth or place.
public struct Member: Codable, Equatable {
    public static let ages = ["18 to 24", "25 to 34", "35 to 44", "45 to 54", "55 and over"]
    public static let genders = ["Rather not say", "Man", "Woman", "Another way"]

    /// How one day, side mission or round has gone, all told.
    public struct Tally: Codable, Equatable {
        public var tries = 0, finished = 0, best = 0, minutes = 0, stopped = 0, laugh = ""
        public init() {}
    }
    public let key: String  // a scrambled form of the number Apple gives this game, and no other game
    public let age: String, gender: String
    public var plays: [String: Tally] = [:]
    public private(set) var now: String?, seconds = 0, last: String?

    public init(key: String, age: String, gender: String) {
        self.key = key
        self.age = age
        self.gender = gender
    }
    public mutating func began(_ name: String) {
        settle()
        now = name
        plays[name, default: Tally()].tries += 1
    }
    public mutating func spent(_ s: Int) { if now != nil { seconds += s } }
    public mutating func finished(_ score: Int) {
        guard let n = now else { return }
        plays[n]?.finished += 1
        if score > plays[n]?.best ?? 0 { plays[n]?.best = score }
        settle()
        last = n
    }
    /// The app stopped without being put away. That is the one fault we most want to hear about.
    public mutating func stopped() { if let n = now { plays[n]?.stopped += 1 } }
    public mutating func laughed(_ how: String) { if let l = last { plays[l]?.laugh = how } }
    private mutating func settle() {
        if let n = now { plays[n]?.minutes += (seconds + 30) / 60 }
        now = nil
        seconds = 0
    }
}
