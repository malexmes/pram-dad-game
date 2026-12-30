import Foundation

public enum Medal: String, Codable, Comparable {
    case none, bronze, silver, gold
    public var title: String {
        ["none": "Still a Great Dad", "bronze": "Bronze Dad", "silver": "Silver Dad", "gold": "Gold Dad"][rawValue] ?? ""
    }
    var rank: Int { [.none: 0, .bronze: 1, .silver: 2, .gold: 3][self] ?? 0 }
    public static func < (a: Medal, b: Medal) -> Bool { a.rank < b.rank }
}

public struct Result: Codable, Equatable {
    public struct Part: Codable, Equatable, Identifiable {
        public let name: String, got: Int, of: Int, say: String
        public var id: String { name }
    }
    public let episode: Int, parts: [Part], total: Int, medal: Medal, walked: Double, ridden: Double, minutesLeft: Int,
        home: String, line: String, tally: Tally, passed: Bool

    public init(_ d: Day) {
        let v = Need.allCases.map { d.needs[$0, default: 50] }
        let mood = v.reduce(0, +) / Double(v.count)
        let q = d.tally.qualities.isEmpty ? 0.5 : d.tally.qualities.reduce(0, +) / Double(d.tally.qualities.count)
        let left = d.minutesLeft
        let glow: Double = max(0, mood - 25) / 62 * 22
        let baby = Int((glow + q * 18).rounded())
        let late = -left
        let time = left >= 0 ? 20 : max(0, 14 - late / 3)
        let walk = Int((max(0, min(1, (d.walked - 4) / 6)) * 20).rounded())
        let sights = min(2, d.tally.sights / 3)
        let cups = min(2, d.tally.coffees)
        let fun = min(10, d.tally.stops * 2 + sights + cups)
        let smooth = d.tally.bumps < 8 ? 2 : 0
        let good = min(10, d.tally.kindness * 3 + d.tally.stepFree * 2 + smooth)
        parts = [
            Part(
                name: "The baby", got: min(40, baby), of: 40,
                say: mood > 68 ? "Glowing" : mood > 45 ? "Mostly content" : "Has some notes"),
            Part(
                name: "Home for bath time", got: time, of: 20,
                say: left >= 0
                    ? "\(left) minutes to spare"
                    : late < 20 ? "Dinner's warm, if you're quick" : "Dinner's toast. It was always toast"),
            Part(name: "10 kilometres", got: walk, of: 20, say: String(format: "%.1f km on foot", d.walked)),
            Part(name: "London and coffee", got: fun, of: 10, say: "\(d.tally.stops) places, \(d.tally.coffees) coffees"),
            Part(
                name: "Kindness and good routes", got: good, of: 10,
                say: d.tally.kindness > 0 ? "People are lovely" : "Next time, do ask. People love to help")
        ]
        total = min(100, parts.reduce(0) { $0 + $1.got } + Int(d.help))
        medal = total >= 88 ? .gold : total >= 74 ? .silver : total >= 63 ? .bronze : .none
        passed = medal > .none
        episode = d.episode
        walked = d.walked
        ridden = d.ridden
        minutesLeft = left
        home = d.home
        tally = d.tally
        line =
            passed
            ? d.story.finale
            : "You're both home, safe and happy. That's the whole job. Gran's making the sandwiches tomorrow. She's already started."
    }
}

public enum Badge: String, Codable, CaseIterable, Identifiable {
    case first10k, perfectNappy, coffee, explorer, stepFree, train, calm, bathTime, ultimate
    public var id: String { rawValue }
    public var title: String {
        switch self {
        case .first10k: "First 10K"
        case .perfectNappy: "Perfect Nappy Day"
        case .coffee: "Coffee Connoisseur"
        case .explorer: "London Explorer"
        case .stepFree: "Step-Free Superstar"
        case .train: "Train Travel Expert"
        case .calm: "The Calm Dad"
        case .bathTime: "Home Before Bath Time"
        case .ultimate: "The Ultimate Pram Dad"
        }
    }
    public var how: String {
        switch self {
        case .first10k: "Walk 10 km in a day"
        case .perfectNappy: "Two changes in a day, and finish with a clean baby"
        case .coffee: "Enjoy 10 coffees, over lots of days"
        case .explorer: "Visit 12 different places"
        case .stepFree: "Take 6 step-free routes"
        case .train: "Ride 200 km by rail, bus and underground"
        case .calm: "Finish a day with no meltdown"
        case .bathTime: "Get home with 30 minutes to spare"
        case .ultimate: "Gold in all seven episodes"
        }
    }
    public var symbol: String {
        switch self {
        case .first10k: "figure.walk"
        case .perfectNappy: "drop.fill"
        case .coffee: "cup.and.saucer.fill"
        case .explorer: "map.fill"
        case .stepFree: "figure.roll"
        case .train: "tram.fill"
        case .calm: "leaf.fill"
        case .bathTime: "bathtub.fill"
        case .ultimate: "crown.fill"
        }
    }
}

public struct Look: Codable, Equatable {
    public var dad = 0, baby = 0, matched = true, gilet = 0, pram = 0, hat = 0, ahead = true, babyName = "Bea"  // 0 is the family's own colour
    public init() {}
    /// Choosing Dad chooses the baby too, until the player says otherwise.
    public mutating func choose(dad d: Int) {
        dad = d
        if matched { baby = d }
    }
    public mutating func choose(baby b: Int) {
        baby = b
        matched = b == dad
    }
}
public struct Settings: Codable, Equatable {
    public var sound = true, music = true, haptics = true, gentle = false, captions = true, calmMotion = false
    public init() {}
}

/// Everything that is kept between days. Nothing leaves the phone.
public struct Profile: Codable, Equatable {
    public var version = 1
    public var home: String?
    public var look = Look(), settings = Settings()
    public var best: [Int: Result] = [:], tries: [Int: Int] = [:]
    public var badges: Set<Badge> = [], places: Set<String> = [], found: Set<Int> = [], errands: Set<String> = []
    public var days = 0, walked = 0.0, ridden = 0.0, coffees = 0, changes = 0, stepFree = 0
    public var today: Day?
    public var rush: Int?  // the best at All at Once. Older saves do not have it
    public var nigel: Int?  // goes that Nearly Nigel has had at the phone. He has never got it
    public var bag: [Item]?  // what went in it last time
    public var raced: Int?  // races against Doreen and Ron. Nobody has beaten them
    public init() {}

    public func open(_ n: Int) -> Bool { n == 1 || (best[n - 1]?.passed ?? false) }
    /// Gran helps a little after each day that did not go to plan, so everybody gets there.
    public func help(_ n: Int) -> Double { best[n]?.passed == true ? 0 : min(18, Double(tries[n, default: 0]) * 6) }
    @discardableResult public mutating func record(_ r: Result, _ d: Day) -> [Badge] {
        days += 1
        walked += r.walked
        ridden += r.ridden
        coffees += r.tally.coffees
        changes += r.tally.changes
        stepFree += r.tally.stepFree
        tries[r.episode, default: 0] += 1
        if r.total > (best[r.episode]?.total ?? -1) { best[r.episode] = r }
        d.story.stops.prefix(r.tally.stops).forEach { places.insert($0.id) }
        today = nil
        var got: [Badge] = []
        func give(_ b: Badge, _ ok: Bool) { if ok && badges.insert(b).inserted { got.append(b) } }
        give(.first10k, r.walked >= 10)
        give(.perfectNappy, r.tally.changes >= 2 && d.needs[.cleanliness, default: 50] > 60)
        give(.coffee, coffees >= 10)
        give(.explorer, places.count >= 12)
        give(.stepFree, stepFree >= 6)
        give(.train, ridden >= 200)
        give(.calm, r.tally.calm)
        give(.bathTime, r.minutesLeft >= 30)
        give(.ultimate, (1...Story.episodes.count).allSatisfy { best[$0]?.medal == .gold })
        return got
    }
}

/// Saves after every action. If the newest file is damaged, the one before it is used.
public struct Store {
    let dir: URL
    public init(_ dir: URL) {
        self.dir = dir
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
    }
    var a: URL { dir.appendingPathComponent("save.json") }
    var b: URL { dir.appendingPathComponent("save-previous.json") }
    public func save(_ p: Profile) {
        guard let d = try? JSONEncoder().encode(p) else { return }
        if let old = try? Data(contentsOf: a), (try? JSONDecoder().decode(Profile.self, from: old)) != nil {
            try? old.write(to: b, options: .atomic)
        }
        try? d.write(to: a, options: .atomic)
    }
    public func load() -> Profile {
        for u in [a, b] {
            if let d = try? Data(contentsOf: u), var p = try? JSONDecoder().decode(Profile.self, from: d) {
                if let t = p.today, !Story.episodes.contains(where: { $0.id == t.episode }) { p.today = nil }  // a day that no longer exists
                return p
            }
        }
        return Profile()
    }
}
