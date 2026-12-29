import Foundation

/// Every random choice comes from here, and the seed is saved, so a day can be replayed exactly.
public struct Dice: Codable, Equatable, RandomNumberGenerator {
    public var state: UInt64
    public init(_ seed: UInt64) { state = seed }
    public mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }
    public mutating func unit() -> Double { Double(next() >> 11) / Double(1 << 53) }
    public mutating func chance(_ p: Double) -> Bool { unit() < p }
    public mutating func pick<T>(_ list: [T]) -> T { list[Int(next() % UInt64(list.count))] }
}

public func clamp(_ v: Double, _ a: Double = 0, _ b: Double = 100) -> Double { min(b, max(a, v)) }

/// What the baby needs. Each runs from 0 (dreadful) to 100 (bliss). Fussiness is what is left when the others run low.
public enum Need: String, Codable, CaseIterable, Identifiable {
    case food, happiness, comfort, rest, cleanliness, warmth, fun
    public var id: String { rawValue }
    public var title: String {
        switch self {
        case .food: "Tummy"
        case .happiness: "Happiness"
        case .comfort: "Comfort"
        case .rest: "Sleep"
        case .cleanliness: "Nappy"
        case .warmth: "Warmth"
        case .fun: "Fun"
        }
    }
    public var symbol: String {
        switch self {
        case .food: "fork.knife"
        case .happiness: "face.smiling"
        case .comfort: "heart.fill"
        case .rest: "moon.zzz.fill"
        case .cleanliness: "drop.fill"
        case .warmth: "thermometer.medium"
        case .fun: "sparkles"
        }
    }
}

/// The little games. Each gives a quality from 0 to 1.
public enum Game: String, Codable, CaseIterable {
    case bottle  // hold the bottle at the right angle
    case nappy  // the right things in the right order, while the baby wriggles
    case rock  // rock the pram in time with the lullaby
    case catching  // catch what the baby throws
    case photo  // frame the view while the baby looks up
    case bump  // take the pram down the steps, one at a time
    case grip  // hold on to something: a phone, a hat, an umbrella
    case dash  // run, without spilling anything
    case ask  // find the nerve to ask a stranger. They always say yes
    case mute  // a work call, a loud street and one button
    case plates  // four things that all want doing now
    case basket  // remember what she asked for
}

public enum Care: String, Codable, CaseIterable, Identifiable {
    case feed, change, rock, play, layers
    public var id: String { rawValue }
    public var title: String {
        switch self {
        case .feed: "Feed"
        case .change: "Change"
        case .rock: "Rock to sleep"
        case .play: "Play"
        case .layers: "Layers"
        }
    }
    public var game: Game? {
        switch self {
        case .feed: .bottle
        case .change: .nappy
        case .rock: .rock
        case .play: .catching
        case .layers: nil
        }
    }
}

public enum Item: String, Codable, CaseIterable, Identifiable {
    case nappies, wipes, milk, snack, spareClothes, dummy, toy, rainCover, blanket, coffeeCup
    public var id: String { rawValue }
    public var title: String {
        switch self {
        case .nappies: "Nappies"
        case .wipes: "Wipes"
        case .milk: "Milk"
        case .snack: "Snacks"
        case .spareClothes: "Spare outfit"
        case .dummy: "Spare dummy"
        case .toy: "Beloved toy"
        case .rainCover: "Rain cover"
        case .blanket: "Blanket"
        case .coffeeCup: "Reusable cup"
        }
    }
    public var why: String {
        switch self {
        case .nappies: "You'll use none of these, or all of them at once."
        case .wipes: "For her, the pram, your sleeve, that bench and a stranger."
        case .milk: "Happy tummy, happy baby. Slightly damp shoulder."
        case .snack: "For her. Mostly for her. She'll never know."
        case .spareClothes: "Future you'll be so grateful."
        case .dummy: "The first one's behind the sofa, with the others."
        case .toy: "Her best friend. You're second. It's a close second."
        case .rainCover: "Keeps her dry, with room for fresh air."
        case .blanket: "Warm layer, picnic rug, cape. Mostly cape."
        case .coffeeCup: "Keeps coffee warm for hours. You'll need every one of them."
        }
    }
    public var symbol: String {
        switch self {
        case .nappies: "square.stack.3d.up.fill"
        case .wipes: "hand.raised.fingers.spread.fill"
        case .milk: "waterbottle.fill"
        case .snack: "carrot.fill"
        case .spareClothes: "tshirt.fill"
        case .dummy: "circle.circle.fill"
        case .toy: "teddybear.fill"
        case .rainCover: "umbrella.fill"
        case .blanket: "bed.double.fill"
        case .coffeeCup: "cup.and.saucer.fill"
        }
    }
}

public enum Weather: String, Codable, CaseIterable {
    case sun, cloud, rain, wind, cold
    public var title: String {
        switch self {
        case .sun: "Sunshine! Nobody knows what to wear"
        case .cloud: "Grey, with patches of other grey"
        case .rain: "Rain, then slightly different rain"
        case .wind: "Windy. Hold on to your hat. And hers"
        case .cold: "Cold. Vest, jumper, coat, second coat"
        }
    }
    public var symbol: String {
        switch self {
        case .sun: "sun.max.fill"
        case .cloud: "cloud.fill"
        case .rain: "cloud.rain.fill"
        case .wind: "wind"
        case .cold: "thermometer.snowflake"
        }
    }
    /// warmth lost a minute, and what it does to walking
    public var chill: Double { [.sun: 0.02, .cloud: 0.05, .rain: 0.14, .wind: 0.11, .cold: 0.16][self] ?? 0.05 }
    public var pace: Double { [.sun: 1, .cloud: 1, .rain: 1.06, .wind: 1.08, .cold: 1.02][self] ?? 1 }
}
