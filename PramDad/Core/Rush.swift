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
            "\"Hello, love! My meeting finished early. I checked twice, then I ran. How are my two?\"",
            "\"Hi! I'm on my way back from site. My hair's still wearing the hard hat. How are you both?\"",
            "\"It's me! I put that shelf up, and it's level. I've been to look at it six times. How's it going?\"",
            "\"Hello, you two! I fixed the office printer today. They clapped. How are you doing?\""
        ][voice % 4]
    }
    public func ask(_ baby: String) -> String {
        "\"If you're passing the corner shop, could you get \(list.map { $0.name.lowercased() }.joined(separator: ", ")), "
            + "and something nice for you. Kiss \(baby) from me.\""
    }
    /// Either answer is a good one. The honest one is better.
    public static let fine = "\"All under control. Mostly. Some.\""
    public static let honest = "\"I've got a wipe in my shoe.\""
    public func reply(honest: Bool) -> String {
        honest
            ? "\"Ha! On Tuesday I gave a whole talk with a sticker on my forehead. You're doing brilliantly. I'll do bath tonight. You find the other shoe.\""
            : "\"Lovely! What's that noise? No, don't tell me. You're so good with her. Ring me any time.\""
    }

    public var clue: String {
        [
            "She's eaten one sleeve. She's starting on yours.", "She's seen this road. She'd like to see something else, please.",
            "She's rubbing her eyes and arguing with a cloud."
        ][
            cause.rawValue]
    }
    public static let soothing: [(cause: Cause, label: String, game: Game)] = [
        (.hungry, "Stop for some milk", .bottle), (.bored, "The hat game", .catching), (.tired, "Rock and hum", .rock)
    ]
    public func soothed(_ c: Cause, quality q: Double) -> String {
        if c != cause {
            return "Not quite what she was after, but she gave you marks for effort. A man at the bus stop gave you a six."
        }
        if q < 0.45 { return "That's better. You're both down to a sniffle." }
        return [
            "All gone in ninety seconds! She looked at the bottle, then at you, as if you'd invented it.",
            "She laughed so much that you laughed, and then a cyclist laughed. Nobody knows why. It was the hat.",
            "All calm. You're still humming. You'll be humming on Thursday."
        ][c.rawValue]
    }
    public func covered(_ q: Double) -> String {
        q > 0.45
            ? "She's warm, dry and enjoying the view. You're none of those. Pop your hood up, love."
            : "The umbrella's now a bowl, but she's as dry as toast. You can have the bowl."
    }

    public static let working = "\"So sorry, I know it's your day off. Two minutes, I promise.\""
    public static let later =
        "You let it ring. It's family time. They send a thumbs up, and a photo of their toddler in a saucepan."
    public func worked(_ q: Double, _ baby: String) -> String {
        let good = [
            "You sounded calm, clever and fully dressed. Nobody saw the hat.",
            "You said \"let's circle back\", and you did a small circle with the pram. They've made you head of something.",
            "Flawless. You were wearing a bib. It was your bib."
        ]
        let fair = [
            "\"Was that a seagull?\" That was \(baby). \"Tell her she makes a fair point.\"",
            "They've asked who the new person is. That's \(baby). She's got more experience than Gary.",
            "\"You're breaking up,\" they said. You weren't. That was a biscuit."
        ]
        let poor = [
            "The whole team heard \(baby). She's been invited to the next one. You haven't.",
            "They heard everything. \(baby)'s been promoted. You report to her now. Nothing's changed.",
            "You muted yourself and not the drill. The drill's got a follow-up on Monday."
        ]
        return (q > 0.75 ? good : q > 0.45 ? fair : poor)[voice % 3]
    }

    /// The four plates that need spinning when it all comes at once.
    public static let plates: [(name: String, late: String, symbol: String)] = [
        ("Rain cover", "Flapping", "umbrella.fill"), ("Dummy", "On the floor", "circle.circle.fill"),
        ("Home", "Typing", "heart.fill"), ("Work", "One more thing", "briefcase.fill")
    ]
    public func piled(_ q: Double) -> String {
        q > 0.75
            ? "All four, at once! You were magnificent. The only witness was a pigeon."
            : q > 0.45
                ? "A kind woman held the umbrella while you sorted the rest. She's done this before. She had a wipe in her shoe, too."
                : "It all happened at once, and then it all stopped. You're both fine. You've been looking for the spare dummy. It's in your mouth."
    }
    /// What is left at the end, said by her.
    public func thanks(_ baby: String) -> String {
        let right = shopped ?? 0
        let shop =
            right >= 1
            ? "You remembered everything! In the rain! Who are you?"
            : right >= 0.5
                ? "Nearly all of it! I'd have forgotten the bag." : "Not one thing on the list. I love every one of them."
        return
            "\"\(shop) Come here, both of you! Dry socks are on the radiator. I'll do bath with \(baby). You have a sit down.\""
    }

    /// What Dad mutters while he walks.
    public static let mutters: [Moment: [String]] = [
        .home: [
            "That's home ringing! Pull in, brake on, sound calm.", "My favourite ringtone! Brake on. Now, which pocket?",
            "Five pockets, one phone. Let's stop and have a look."
        ],
        .cry: [
            "I hear you. I think Watford can hear you.", "It's all right, poppet. I cry at adverts.",
            "We'll work this out together, you and me."
        ],
        .rain: [
            "Is that rain? I packed for this! I packed for everything!", "The forecast said dry. The forecast must be indoors.",
            "Cover on, air holes open. I practised on a melon."
        ],
        .work: ["That's work. On my day off. They must miss me.", "Two calls, one phone. I've never been so popular."]
    ]
    public static let quiet = [
        "Listen to that. Nothing. Don't tell anybody.", "I nearly said it's going well. I didn't say it. You heard me.",
        "This is going well. I'll put it in the diary.",
        "Don't think about the shopping list. Now I'm thinking about cake."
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
