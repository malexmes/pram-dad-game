import SceneKit
import UIKit

/// The six families. Shown as pictures and never named; the baby matches unless the player says otherwise.
enum Family {
    static let ids = ["a", "b", "c", "d", "e", "f"]
    struct Set {
        let hair: Int, shirt: Int, gilet: Int, trousers: Int, shoes: Int, bag: Int, pram: Int, hat: Int, knit: Int, rug: Int,
            babyHair: Int
    }
    static let sets: [Set] = [
        Set(
            hair: 0x6a4a34, shirt: 0xc3d2e0, gilet: 0x2d3d55, trousers: 0xa58d68, shoes: 0xe4dfd4, bag: 0x8a5c38, pram: 0x47564a,
            hat: 0xd99a3a, knit: 0xf0e4cc, rug: 0xc98f3c, babyHair: 0x8a6444),
        Set(
            hair: 0x201915, shirt: 0xe6dccb, gilet: 0x4c5a3e, trousers: 0x3f5068, shoes: 0xe9e4da, bag: 0x5a3b26, pram: 0x3a4658,
            hat: 0xcf5b45, knit: 0xf2ead8, rug: 0xb9cbd2, babyHair: 0x2a1f1a),
        Set(
            hair: 0x231a15, shirt: 0xd7c3a4, gilet: 0x6b2f38, trousers: 0x3a4152, shoes: 0xd8d2c4, bag: 0x7a5433, pram: 0x6a6258,
            hat: 0x6f9b8f, knit: 0xefe2cb, rug: 0xcf6f52, babyHair: 0x2b201a),
        Set(
            hair: 0x1d1816, shirt: 0xbfd0c4, gilet: 0x2f3338, trousers: 0x9a8f7c, shoes: 0xf0ece4, bag: 0x9a6a40, pram: 0x8a8f8c,
            hat: 0xe0b04a, knit: 0xe9eef0, rug: 0x5f7f96, babyHair: 0x261e1a),
        Set(
            hair: 0x2a201a, shirt: 0xd9dde2, gilet: 0x8a6a3e, trousers: 0x33415a, shoes: 0xe4dfd4, bag: 0x4d3626, pram: 0x2f3a4a,
            hat: 0x8fb0c4, knit: 0xf4ecdc, rug: 0xd9a24a, babyHair: 0x3f2e24),
        Set(
            hair: 0x2c211a, shirt: 0xe3c9a8, gilet: 0x2f5a5c, trousers: 0x8f7a58, shoes: 0xefe9dd, bag: 0x7a4c2c, pram: 0x7a4a3c,
            hat: 0xe6c15a, knit: 0xf0e8d8, rug: 0x6f8f7a, babyHair: 0x3a2a20)
    ]
    static func at(_ i: Int) -> Set { sets[((i % 6) + 6) % 6] }
    static func id(_ i: Int) -> String { ids[((i % 6) + 6) % 6] }
    static func lin(_ c: Int) -> SIMD3<Float> { [linear[c >> 16 & 255], linear[c >> 8 & 255], linear[c & 255]] }
    static func dyes(_ c: [Int]) -> [SIMD3<Float>] { [SIMD3(1, 1, 1), SIMD3(1, 1, 1)] + c.map(lin) }  // fixed parts and skin keep their own colour
}

/// How a baby grows. Lengths and heads are the girls' medians of the WHO Child Growth Standards; docs/BABY.md has the sources.
struct Growth {
    let months: Double, length: Float, head: Float  // metres; head size against a one-year-old of the same length
    static func at(_ m: Double) -> Growth {
        let t: [(Double, Float, Float)] = [
            (2, 0.571, 38.25), (5, 0.640, 41.46), (8, 0.687, 43.37), (11, 0.728, 44.58), (16, 0.786, 45.87), (23, 0.855, 47.04),
            (30, 0.907, 47.93)
        ]
        let a = t.min { abs($0.0 - m) < abs($1.0 - m) }!
        return Growth(months: m, length: a.1, head: a.2 / (a.1 * 100) / 0.607)
    }
}
