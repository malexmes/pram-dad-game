import Foundation

/// Something on a shelf in the corner shop.
public struct Goods: Equatable, Identifiable {
    public let name: String, symbol: String
    public var treat = false
    public var id: String { name }
}

/// All at Once: one walk, one shop, and four things that will not take turns.
/// Everybody in it is kind. It is simply a lot, and that is the joke.
public struct Rush: Equatable {
    public enum Moment: String, CaseIterable { case home, cry, rain, work, pile }
    public enum Cause: Int, CaseIterable { case hungry, bored, tired }

    public let seed: UInt64, place: String, cause: Cause
    public let list: [Goods]  // what she asked for
    public let shelf: [Goods]  // what the shop has
    public private(set) var calm = 100.0
    public private(set) var open: [Moment] = []  // waiting for Dad, oldest first
    public private(set) var done: [Moment] = []
    public private(set) var shopped: Double?
    public var heard: Bool { done.contains(.home) }
    public var arrived = false
    private var due: [(at: Double, what: Moment)]
    private var marks: [Double] = []
    private let voice: Int

    public static func == (a: Rush, b: Rush) -> Bool {
        a.seed == b.seed && a.calm == b.calm && a.open == b.open && a.done == b.done && a.shopped == b.shopped
            && a.arrived == b.arrived
    }

    public init(seed: UInt64) {
        self.seed = seed
        var d = Dice(seed)
        place = d.pick(Rush.places)
        cause = d.pick(Cause.allCases)
        voice = Int(d.next() % 60)
        let useful = Rush.useful.shuffled(using: &d)
        let treats = Rush.treats.shuffled(using: &d)
        list = Array(useful.prefix(3))
        shelf = (useful.prefix(4) + treats.prefix(2) + Rush.odd.shuffled(using: &d).prefix(3)).shuffled(using: &d)
        // She rings first, so that there is a shop to walk to. The rest arrive on top of one another, in any order.
        let middle = [Moment.cry, .rain, .work].shuffled(using: &d)
        due = [(0.07, .home)] + zip([0.24, 0.27, 0.36], middle).map { ($0, $1) } + [(0.72, .pile)]
    }

    // MARK: what happens

    /// Call this as Dad walks. `part` is how much of the way he has done. It gives back whatever has just begun.
    public mutating func walk(part: Double, seconds: Double) -> [Moment] {
        calm = clamp(calm - Double(open.count) * 1.1 * seconds + (open.isEmpty ? 0.6 * seconds : 0), 10)
        let now = due.filter { $0.at <= part }.map(\.what)
        due.removeAll { $0.at <= part }
        open += now
        return now
    }
    /// The next thing the pram needs. The rain cover comes first, because a dry baby is easier to cheer up.
    public var pram: Moment? { open.contains(.rain) ? .rain : open.contains(.cry) ? .cry : nil }
    /// Who is on the phone. Home comes first. It always does.
    public var phone: Moment? { open.contains(.home) ? .home : open.contains(.work) ? .work : nil }

    /// `q` is how well it went, from 0 to 1.
    public mutating func settle(_ m: Moment, quality q: Double) {
        guard open.contains(m) else { return }
        open.removeAll { $0 == m }
        done.append(m)
        marks.append(clamp(q, 0, 1))
        calm = clamp(calm + 6 + 14 * clamp(q, 0, 1), 10)
    }
    public mutating func shop(quality q: Double) { shopped = clamp(q, 0, 1) }

    /// What is in the basket, from 0 to 1. Something nice is part of the list. She said so.
    public func score(_ basket: [Goods]) -> Double {
        let right = basket.filter { list.contains($0) }.count + (basket.contains { $0.treat } ? 1 : 0)
        return Double(min(4, right)) / 4
    }

    // MARK: how it ended

    public var total: Int {
        let sum: Double = marks.reduce(0, +)
        let went: Double = marks.isEmpty ? 0 : sum / Double(marks.count)
        let points: Double = 25 + 0.75 * (calm * 0.35 + (shopped ?? 0) * 30 + went * 35)  // turning up is worth a quarter
        return Int(points.rounded())
    }
    public var title: String { total >= 85 ? "Unflappable Dad" : total >= 65 ? "Dad of Many Arms" : "Damp but Magnificent Dad" }

    // MARK: what everybody says

    /// She is busy too, and on his side. Never cross, never keeping score.
    public var hello: String {
        [
            "\"Hello, love! My meeting finished early, so I had to ring. How are my two?\"",
            "\"Hi! I'm on my way back from site, with proper hard hat hair. How are you both?\"",
            "\"It's me! I put that shelf up, and it's level. I'm so proud of it. How's it going?\"",
            "\"Hello, you two! I finished my big project today. I can't wait to tell you. How are you doing?\""
        ][voice % 4]
    }
    public func ask(_ baby: String) -> String {
        "\"If you're passing the corner shop, could you get \(list.map { $0.name.lowercased() }.joined(separator: ", ")), "
            + "and something nice for you. Kiss \(baby) from me.\""
    }
    /// Either answer is a good one. The honest one is better.
    public static let fine = "\"We're having a lovely time.\""
    public static let honest = "\"It's a lot today, but we're learning.\""
    public func reply(honest: Bool) -> String {
        honest
            ? "\"It really is, and you're doing brilliantly. I had the same on Tuesday. I'll do bath tonight, so you put your feet up.\""
            : "\"I love that. You're so good with her. Ring me any time, won't you?\""
    }

    public var clue: String {
        [
            "She's chewing her sleeve. Could she be hungry?", "She's looking all around. She'd love a game.",
            "She's rubbing her eyes. Somebody's sleepy."
        ][
            cause.rawValue]
    }
    public static let soothing: [(cause: Cause, label: String, game: Game)] = [
        (.hungry, "Stop for some milk", .bottle), (.bored, "The hat game", .catching), (.tired, "Rock and hum", .rock)
    ]
    public func soothed(_ c: Cause, quality q: Double) -> String {
        if c != cause { return "Not quite what she was after, but she loved that you tried." }
        if q < 0.45 { return "That helped. You're both getting the hang of this." }
        return [
            "All gone! She was hungry, and you spotted it.",
            "She laughed so much that you started laughing too.",
            "All calm. You're still humming, and it's rather lovely."
        ][c.rawValue]
    }
    public func covered(_ q: Double) -> String {
        q > 0.45
            ? "She's warm, dry and enjoying the view. Well done! Now pop your own hood up."
            : "The umbrella turned inside out, but she's dry as toast. That's what counts."
    }

    public static let working = "\"So sorry, I know it's your day off. Two minutes, I promise.\""
    public static let later = "You let it ring. It's family time. They send a thumbs up and a picture of their own toddler."
    public func worked(_ q: Double, _ baby: String) -> String {
        q > 0.75
            ? "You answered everything, and she didn't mind a bit. Brilliant."
            : q > 0.45
                ? "\"Was that a seagull?\" That was \(baby). \"Tell her she makes a fair point.\""
                : "The whole team heard \(baby), and they'd love her to join every week."
    }
    /// What comes down the line while Dad has a thumb on the button.
    public static let noises = ["WAAAH", "BUS", "SQUAWK", "WAAAH", "DRILL", "BABABA", "PIGEON"]
    public static let questions = [
        "\"What do you think?\"", "\"Can you hear us?\"", "\"Shall we say Friday?\"", "\"Any questions?\""
    ]

    /// The four plates that need spinning when it all comes at once.
    public static let plates: [(name: String, late: String, symbol: String)] = [
        ("Rain cover", "Flapping", "umbrella.fill"), ("Dummy", "On the floor", "circle.circle.fill"),
        ("Home", "Typing", "heart.fill"), ("Work", "One more thing", "briefcase.fill")
    ]
    public func piled(_ q: Double) -> String {
        q > 0.75
            ? "All four at once, one step at a time. You were brilliant!"
            : q > 0.45
                ? "A kind woman held the umbrella while you sorted the rest. People are lovely."
                : "That was a lot, and you got through it. The rain's easing. You're both just fine."
    }
    /// What is left at the end, said by her.
    public func thanks(_ baby: String) -> String {
        let right = shopped ?? 0
        let shop =
            right >= 1
            ? "You remembered everything! In all that rain."
            : right >= 0.5
                ? "You got nearly all of it. You're a star." : "I'd never have thought of these. I love them all."
        return
            "\"\(shop) Come here, both of you! Dry socks are on the radiator. I'll do bath with \(baby). You have a sit down.\""
    }

    /// What Dad mutters while he walks.
    public static let mutters: [Moment: [String]] = [
        .home: [
            "That's home ringing! Let's pull in first.", "My favourite ringtone! Brake on, then answer.",
            "Let's find a safe spot to stop."
        ],
        .cry: [
            "I hear you. Let's work it out.", "It's all right, poppet. I've got you.",
            "We'll work this out together, you and me."
        ],
        .rain: [
            "Is that rain? We're ready for this.", "A bit of rain! Let's get you covered.",
            "Cover on, air holes open. I've practised this."
        ],
        .work: ["That's work. It can wait while we stop.", "Work's ringing. Safe spot first."]
    ]
    public static let quiet = [
        "Listen to that. All calm. Aren't we clever?", "I think we're getting good at this.",
        "This is going really well, you know.",
        "Both hands on the pram. Lovely day for it."
    ]

    // MARK: where, and what is on the shelf

    /// Three streets that are already walked by the tests. The corner shop at the end of each is invented.
    public static let places = ["exmouth", "stjohnswood", "borough"]
    static let useful = [
        Goods(name: "Milk", symbol: "waterbottle.fill"), Goods(name: "Carrots", symbol: "carrot.fill"),
        Goods(name: "Batteries", symbol: "battery.100percent"), Goods(name: "Plasters", symbol: "bandage.fill"),
        Goods(name: "Coffee", symbol: "cup.and.saucer.fill"), Goods(name: "A light bulb", symbol: "lightbulb.fill"),
        Goods(name: "Mint", symbol: "leaf.fill")
    ]
    static let treats = [
        Goods(name: "Cake", symbol: "birthday.cake.fill", treat: true),
        Goods(name: "Flowers", symbol: "camera.macro", treat: true),
        Goods(name: "A magazine", symbol: "magazine.fill", treat: true)
    ]
    static let odd = [
        Goods(name: "One whole fish", symbol: "fish.fill"), Goods(name: "A paintbrush", symbol: "paintbrush.fill"),
        Goods(name: "A football", symbol: "soccerball"), Goods(name: "Party poppers", symbol: "party.popper.fill"),
        Goods(name: "Scissors", symbol: "scissors")
    ]
}
