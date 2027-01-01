/// The parts of a street that stick out: kerbs, ledges, awnings, drainpipes, chimneys and double yellow lines.
/// They are made from the walls and kerbs already in the map when a square of it is opened, so nothing is added to the download.
/// Corners are 11 numbers each: place, direction, colour, and a pair that tells the ground's surface what it is made of.
struct Trim {
    /// What a part is made of. The second number of the pair. The map itself uses 1.
    enum Stuff: Float {
        case kerb = 2
        case canvas = 3
        case brick = 4
        case stone = 5
        case paint = 6
        case iron = 7
    }
    private(set) var v: [Float] = [], i: [UInt32] = []
    private let first: Int

    /// `v` and `groups` as read from the map. Nothing in them is changed.
    init(_ m: [Float], _ groups: [[UInt32]], at corner: SIMD2<Float>, full: Bool) {
        first = m.count / 11
        kerbs(m, groups[0], corner)
        for (g, shop) in [(1, false), (2, false), (3, true)] where groups.count > g {
            walls(m, groups[g], corner, shop: shop, glass: g == 2, full: full)
        }
    }

    // MARK: pieces

    /// A flat piece with four corners, in order round its edge.
    /// The first `folds` corners are the loose edge of an awning. See `Surface.mark`.
    private mutating func quad(
        _ p: [SIMD3<Float>], _ n: SIMD3<Float>, _ c: SIMD3<Float>, _ stuff: Stuff, _ u: [Float] = [0, 0, 0, 0], folds: Int = 0
    ) {
        let b = UInt32(first + v.count / 11)
        for (k, q) in p.enumerated() {
            v += [q.x, q.y, q.z, n.x, n.y, n.z, c.x, c.y, c.z, u[k], stuff.rawValue + (k < folds ? 0.25 : 0)]
        }
        i += [b, b + 1, b + 2, b, b + 2, b + 3]
    }
    /// A box with no bottom. Ironwork stands against a wall, so its back and top are left out. `a` along, `n` out, both flat and one metre long.
    private mutating func post(
        _ at: SIMD3<Float>, _ a: SIMD3<Float>, _ n: SIMD3<Float>, _ s: SIMD3<Float>, _ c: SIMD3<Float>, _ stuff: Stuff
    ) {
        let (x, z, h) = (a * s.x / 2, n * s.z / 2, SIMD3<Float>(0, s.y, 0))
        quad([at - x + z, at + x + z, at + x + z + h, at - x + z + h], n, c, stuff)
        if stuff != .iron { quad([at + x - z, at - x - z, at - x - z + h, at + x - z + h], -n, c, stuff) }
        quad([at + x + z, at + x - z, at + x - z + h, at + x + z + h], a, c, stuff)
        quad([at - x - z, at - x + z, at - x + z + h, at - x - z + h], -a, c, stuff)
        if stuff != .iron { quad([at - x + z + h, at + x + z + h, at + x - z + h, at - x - z + h], [0, 1, 0], c, stuff) }
    }
    /// A ledge along a wall: top, front and underneath.
    private mutating func ledge(
        _ p: SIMD3<Float>, _ q: SIMD3<Float>, _ n: SIMD3<Float>, out: Float, tall: Float, _ c: SIMD3<Float>, _ stuff: Stuff
    ) {
        let (o, d) = (n * out, SIMD3<Float>(0, tall, 0))
        quad([p + o, q + o, q, p], [0, 1, 0], c, stuff)
        quad([p + o - d, q + o - d, q + o, p + o], n, c, stuff)
        quad([p - d, q - d, q + o - d, p + o - d], [0, -1, 0], c * 0.7, stuff)
    }

    // MARK: kerbs

    private mutating func kerbs(_ m: [Float], _ g: [UInt32], _ corner: SIMD2<Float>) {
        func p(_ k: Int) -> SIMD3<Float> { [m[Int(g[k]) * 11], m[Int(g[k]) * 11 + 1], m[Int(g[k]) * 11 + 2]] }
        for k in stride(from: 0, to: g.count - 2, by: 3) {
            let (a, b, c) = (p(k), p(k + 1), p(k + 2))  // top here, foot here, foot there
            guard a.y > 0.11, a.y < 0.14, b.y < 0, c.y < 0, abs(a.x - b.x) + abs(a.z - b.z) < 0.02 else { continue }
            let run = SIMD3<Float>(c.x - a.x, 0, c.z - a.z)
            let l = Trim.length(run)
            guard l > 0.05 else { continue }
            let d = run / l
            let n = SIMD3<Float>(d.z, 0, -d.x) * Trim.road  // out over the road
            let t: SIMD3<Float> = [a.x, 0.136, a.z]
            let u = SIMD3<Float>(c.x, 0.136, c.z)
            quad([t, u, u - n * 0.3, t - n * 0.3], [0, 1, 0], [0.34, 0.34, 0.35], .kerb, [0, l, l, 0])
            let (o, foot) = (n * 0.012, SIMD3<Float>(0, -0.15, 0))
            quad([t + o, u + o, u + o + foot, t + o + foot], n, [0.27, 0.27, 0.28], .kerb, [0, l, l, 0])
            // double yellow lines, in long stretches
            guard Trim.chance(((a.x + corner.x) / 46).rounded(.down), ((a.z + corner.y) / 46).rounded(.down), 3) < 0.62 else {
                continue
            }
            for far in [Float(0.26), 0.44] {
                let (s, e) = (n * far, n * (far + 0.09))
                let lay = SIMD3<Float>(0, -0.121, 0)
                quad([t + s + lay, u + s + lay, u + e + lay, t + e + lay], [0, 1, 0], [0.72, 0.46, 0.04], .paint)
            }
        }
    }
    /// The side of a kerb that the road is on, going the way the map draws it.
    private static let road: Float = 1

    // MARK: walls

    private mutating func walls(_ m: [Float], _ g: [UInt32], _ corner: SIMD2<Float>, shop: Bool, glass: Bool, full: Bool) {
        func p(_ k: Int) -> SIMD3<Float> { [m[Int(g[k]) * 11], m[Int(g[k]) * 11 + 1], m[Int(g[k]) * 11 + 2]] }
        for k in stride(from: 0, to: g.count - 5, by: 6) {
            let (a, b, c) = (p(k), p(k + 1), p(k + 2))  // foot here, foot there, top there
            let run = SIMD3<Float>(b.x - a.x, 0, b.z - a.z)
            let l = Trim.length(run)
            guard l > 1.5, c.y - a.y > 2, abs(a.y - b.y) < 0.02 else { continue }
            let d = run / l
            let o = Int(g[k]) * 11
            let n = SIMD3<Float>(m[o + 3], 0, m[o + 5])
            let paint = SIMD3<Float>(m[o + 6], m[o + 7], m[o + 8])
            let top = SIMD3<Float>(a.x, c.y, a.z)
            let (x, z) = (((a.x + corner.x) * 2).rounded(), ((a.z + corner.y) * 2).rounded())
            let stone = SIMD3<Float>(0.60, 0.56, 0.48) * 0.7 + paint * 0.3
            if shop {
                ledge(top + [0, 0.06, 0], top + run + [0, 0.06, 0], n, out: 0.24, tall: 0.16, paint * 0.5 + stone * 0.5, .stone)
                if full { awnings(top, d, n, l, paint, x, z) }
                continue
            }
            let high = c.y < 26
            ledge(
                top + [0, 0.10, 0], top + run + [0, 0.10, 0], n, out: glass ? 0.14 : high ? 0.34 : 0.22,
                tall: glass ? 0.34 : 0.30,
                glass ? [0.30, 0.31, 0.32] : stone, .stone)
            guard full, !glass, high else { continue }
            if l > 5, Trim.chance(x, z, 1) < 0.55 {
                let pipe = a + d * 0.14 + n * 0.07
                post(pipe, d, n, [0.10, c.y - a.y - 0.2, 0.10], [0.03, 0.032, 0.035], .iron)
            }
            if l > 4, c.y > 6, Trim.chance(x, z, 2) < 0.28 { chimney(top + d * min(l / 2, 1.6) - n * 1.1, d, n, paint) }
        }
    }

    private mutating func awnings(
        _ top: SIMD3<Float>, _ d: SIMD3<Float>, _ n: SIMD3<Float>, _ l: Float, _ paint: SIMD3<Float>, _ x: Float, _ z: Float
    ) {
        let bays = max(1, Int((l / 4).rounded()))
        let wide = l / Float(bays)
        guard wide > 2.4 else { return }
        for q in 0..<bays where Trim.chance(x + Float(q) * 3, z, 5) < 0.46 {
            let s = top + d * (wide * Float(q) + 0.22)
            let e = top + d * (wide * Float(q + 1) - 0.22)
            let (high, low, foot) = (SIMD3<Float>(0, -0.86, 0), SIMD3<Float>(0, -1.28, 0) + n * 1.05, SIMD3<Float>(0, -0.20, 0))
            let w = wide - 0.44
            let tilt = n * 0.37 + [0, 0.93, 0]
            quad([s + low, e + low, e + high, s + high], tilt, paint, .canvas, [0, w, w, 0], folds: 2)
            quad([s + low + foot, e + low + foot, e + low, s + low], n, paint, .canvas, [0, w, w, 0], folds: 4)
        }
    }

    private mutating func chimney(_ at: SIMD3<Float>, _ d: SIMD3<Float>, _ n: SIMD3<Float>, _ paint: SIMD3<Float>) {
        let clay = paint * 0.55 + SIMD3<Float>(0.20, 0.12, 0.08) * 0.45
        post(at, d, n, [1.5, 1.7, 0.62], clay, .brick)
        post(at + [0, 1.7, 0], d, n, [1.66, 0.14, 0.76], clay * 1.15, .stone)
        for k in 0..<4 {  // pots, as two flat pieces crossed
            let (p, h) = (at + d * (Float(k) * 0.34 - 0.51) + [0, 1.84, 0], SIMD3<Float>(0, 0.46, 0))
            for (w, f) in [(d * 0.1, n), (n * 0.1, d)] {
                quad([p - w, p + w, p + w + h, p - w + h], f, [0.42, 0.19, 0.09], .stone)
            }
        }
    }

    // MARK: sums

    private static func length(_ p: SIMD3<Float>) -> Float { (p.x * p.x + p.z * p.z).squareRoot() }
    /// The same answer every time for the same place, from 0 to 1.
    private static func chance(_ x: Float, _ z: Float, _ k: Float) -> Float {
        var h = UInt32(bitPattern: Int32(x) &* 374_761_393 &+ Int32(z) &* 668_265_263 &+ Int32(k) &* 2_147_001)
        h = (h ^ (h >> 13)) &* 1_274_126_177
        return Float((h ^ (h >> 16)) & 0xffff) / 65535
    }
}
