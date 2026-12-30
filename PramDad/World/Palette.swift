import Foundation

/// The colours the player can choose from, and Dad's wardrobe.
enum Palette {
    /// The first choice is always the family's own colour.
    static let hats = [0xf2b632, 0xe5647a, 0x5fa8a0, 0x7d6bb5, 0xf4efe6],
        prams = [0x47564a, 0x3a4658, 0x7a3434, 0xb79a6a, 0x2c2f33],
        gilets = [0x2d3d55, 0x4c5a3e, 0x6b2f38, 0x2f3338, 0x8a6a3e]
    struct Kit { let shirt: Int, trousers: Int }
    /// Dad's wardrobe goes downhill with every episode. The first day he wears his own best.
    static let kits: [Kit] = [
        Kit(shirt: 0xcfe0f2, trousers: 0xc9a877), Kit(shirt: 0xe9c7c7, trousers: 0x3e4d66),
        Kit(shirt: 0xfbfaf6, trousers: 0x3e4d66),
        Kit(shirt: 0xb8814c, trousers: 0x5b5148), Kit(shirt: 0x9aa7a0, trousers: 0x6e7f94),
        Kit(shirt: 0x40566e, trousers: 0x4a4a4a), Kit(shirt: 0xd9b45e, trousers: 0x46566a)
    ]

    static func pram(_ l: Look) -> Int { l.pram == 0 ? Family.at(l.dad).pram : prams[(l.pram - 1) % prams.count] }
    static func hat(_ l: Look) -> Int { l.hat == 0 ? Family.at(l.baby).hat : hats[(l.hat - 1) % hats.count] }
    static func gilet(_ l: Look) -> Int { l.gilet == 0 ? Family.at(l.dad).gilet : gilets[(l.gilet - 1) % gilets.count] }
}
