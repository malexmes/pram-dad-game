import Foundation

public struct Spot: Codable, Equatable {
    public var x: Double, z: Double
    public init(_ x: Double, _ z: Double) {
        self.x = x
        self.z = z
    }
    public func far(_ o: Spot) -> Double { ((x - o.x) * (x - o.x) + (z - o.z) * (z - o.z)).squareRoot() }
}

/// Walls near the player, in a coarse grid so that looking one up costs nothing.
public struct Walls {
    var cells: [Int64: [Int32]] = [:], s: [Float] = []
    static let size: Float = 8
    static func key(_ x: Float, _ z: Float) -> Int64 {
        Int64((x / size).rounded(.down)) << 32 ^ (Int64((z / size).rounded(.down)) & 0xffff_ffff)
    }
    public init() {}
    public mutating func add(_ x1: Float, _ z1: Float, _ x2: Float, _ z2: Float) {
        let i = Int32(s.count / 4)
        s += [x1, z1, x2, z2]
        let n = max(1, Int(max(abs(x2 - x1), abs(z2 - z1)) / 4))
        var last: Int64?
        for k in 0...n {
            let t = Float(k) / Float(n)
            let c = Walls.key(x1 + (x2 - x1) * t, z1 + (z2 - z1) * t)
            if c != last {
                if cells[c]?.last != i { cells[c, default: []].append(i) }
                last = c
            }
        }
    }
    public var count: Int { s.count / 4 }
    /// Pushes a circle out of every wall it touches. Returns where it ends up and whether it touched one.
    public func slide(_ p: Spot, radius: Double) -> (Spot, Bool) {
        var x = Float(p.x)
        var z = Float(p.z)
        var hit = false
        let r = Float(radius)
        for _ in 0..<3 {
            var moved = false
            for a in -1...1 {
                for b in -1...1 {
                    guard let L = cells[Walls.key(x + Float(a) * Walls.size, z + Float(b) * Walls.size)] else { continue }
                    for i in L {
                        let j = Int(i) * 4
                        let x1 = s[j]
                        let z1 = s[j + 1]
                        let dx = s[j + 2] - x1
                        let dz = s[j + 3] - z1
                        let l = dx * dx + dz * dz
                        let t = l > 0 ? min(1, max(0, ((x - x1) * dx + (z - z1) * dz) / l)) : 0
                        let ex = x - (x1 + dx * t)
                        let ez = z - (z1 + dz * t)
                        let d = (ex * ex + ez * ez).squareRoot()
                        if d < r {
                            if d > 0.001 {
                                x += ex / d * (r - d + 0.005)
                                z += ez / d * (r - d + 0.005)
                            } else {
                                x += r
                            }
                            moved = true
                            hit = true
                        }
                    }
                }
            }
            if !moved { break }
        }
        return (Spot(Double(x), Double(z)), hit)
    }
    func each(_ f: (Float, Float, Float, Float) -> Void) {
        var i = 0
        while i < s.count {
            f(s[i], s[i + 1], s[i + 2], s[i + 3])
            i += 4
        }
    }
}

/// One straight piece of road.
public struct Road {
    let x1: Float, z1: Float, x2: Float, z2: Float, width: Float
    public init(_ x1: Float, _ z1: Float, _ x2: Float, _ z2: Float, width: Float) {
        (self.x1, self.z1, self.x2, self.z2, self.width) = (x1, z1, x2, z2, width)
    }
}

/// The distance to the goal from everywhere near it, so there is always a way back to the trail, wherever the player wanders.
public final class Trail {
    public let goal: Spot
    let n: Int, ox: Double, oz: Double, cell = 1.5
    private(set) var d: [Int32]
    private var steps: [Int32]
    private var last = -1  // the last open square: next to a wall, stay on the side we came from
    public init(goal: Spot, walls: Walls, half: Double = 420, from start: Spot? = nil, roads: [Road] = []) {
        n = Int(half * 2 / 1.5)
        ox = goal.x - half
        oz = goal.z - half
        var shut = [Bool](repeating: false, count: n * n)
        d = [Int32](repeating: -1, count: n * n)
        steps = [Int32](repeating: 0, count: n * n)
        let n = n
        let ox = ox
        let oz = oz
        let c = 1.5
        let r = 0.75
        walls.each { x1, z1, x2, z2 in
            let L = Double(hypotf(x2 - x1, z2 - z1))
            let st = max(1, Int(L / 0.7) + 1)
            for k in 0...st {
                let t = Double(k) / Double(st)
                let x = Double(x1) + Double(x2 - x1) * t - ox
                let z = Double(z1) + Double(z2 - z1) * t - oz
                if x < 2 || z < 2 || x > half * 2 - 4 || z > half * 2 - 4 { continue }
                var b = Int(((z - r) / c).rounded(.up))
                while Double(b) * c <= z + r {
                    var a = Int(((x - r) / c).rounded(.up))
                    while Double(a) * c <= x + r {
                        shut[b * n + a] = true
                        a += 1
                    }
                    b += 1
                }
            }
        }
        // The finish is the nearest open square to the goal that Dad can get to from where he stands.
        let mid = min(n - 2, max(1, Int((half / c).rounded()))) * (n + 1)
        let home = start.flatMap { Trail.ground($0, shut, n, ox, oz, c) }
        func fits(_ k: Int) -> Bool { home.map { $0[k] } ?? !shut[k] }
        var g = mid
        if !fits(mid) {
            var nearest = Int.max
            for b in -60...60 {
                for a in -60...60 where a * a + b * b < nearest {
                    let k = mid + a + b * n
                    guard k >= 0, k < n * n, fits(k) else { continue }
                    g = k
                    nearest = a * a + b * b
                }
            }
        }
        self.goal = g == mid ? goal : Spot(ox + Double(g % n) * c, oz + Double(g / n) * c)
        // A square of road costs five of pavement, so the way keeps to the pavement and crosses where it has to.
        var cost = [Int32](repeating: 1, count: n * n)
        for q in roads {
            let l = Double(hypotf(q.x2 - q.x1, q.z2 - q.z1))
            let half = Double(q.width) / 2
            let steps = max(1, Int(l / 1.2) + 1)
            for k in 0...steps {
                let t = Double(k) / Double(steps)
                let x = Double(q.x1) + Double(q.x2 - q.x1) * t - ox
                let z = Double(q.z1) + Double(q.z2 - q.z1) * t - oz
                let (a0, a1) = (Int(((x - half) / c).rounded(.up)), Int(((x + half) / c).rounded(.down)))
                let (b0, b1) = (Int(((z - half) / c).rounded(.up)), Int(((z + half) / c).rounded(.down)))
                guard a0 > 0, b0 > 0, a1 < n - 1, b1 < n - 1, a0 <= a1, b0 <= b1 else { continue }
                for b in b0...b1 {
                    for a in a0...a1 where hypot(Double(a) * c - x, Double(b) * c - z) <= half { cost[b * n + a] = 5 }
                }
            }
        }
        // the nearest squares first: one tray for each distance, used again every six
        var trays = [[Int32]](repeating: [], count: 6)
        trays[0] = [Int32(g)]
        d[g] = 0
        steps[g] = 0
        var now: Int32 = 0
        var idle = 0
        while idle < 6 {
            let tray = trays[Int(now) % 6]
            trays[Int(now) % 6].removeAll(keepingCapacity: true)
            idle = tray.isEmpty ? idle + 1 : 0
            for k32 in tray where d[Int(k32)] == now {
                let k = Int(k32)
                let x = k % n
                let z = k / n
                if x < 1 || z < 1 || x > n - 2 || z > n - 2 { continue }
                for o in [1, -1, n, -n] where !shut[k + o] {
                    let next = now + cost[k + o]
                    if d[k + o] < 0 || next < d[k + o] {
                        d[k + o] = next
                        steps[k + o] = steps[k] + 1
                        trays[Int(next) % 6].append(Int32(k + o))
                    }
                }
            }
            now += 1
        }
    }
    /// Every square that can be reached from here. Small sealed pockets do not count, so it looks a little further when it has to.
    private static func ground(_ p: Spot, _ shut: [Bool], _ n: Int, _ ox: Double, _ oz: Double, _ c: Double) -> [Bool]? {
        let a = Int(((p.x - ox) / c).rounded())
        let b = Int(((p.z - oz) / c).rounded())
        var tried = [Bool](repeating: false, count: n * n)
        for q in 0...12 {
            for i in -q...q {
                for j in -q...q where max(abs(i), abs(j)) == q {
                    let x = a + i
                    let z = b + j
                    guard x > 0, z > 0, x < n - 1, z < n - 1, !shut[z * n + x], !tried[z * n + x] else { continue }
                    var seen = [Bool](repeating: false, count: n * n)
                    var queue = [z * n + x]
                    var h = 0
                    seen[z * n + x] = true
                    while h < queue.count {
                        let k = queue[h]
                        h += 1
                        tried[k] = true
                        guard k % n > 0, k % n < n - 1, k / n > 0, k / n < n - 1 else { continue }
                        for o in [1, -1, n, -n] where !shut[k + o] && !seen[k + o] {
                            seen[k + o] = true
                            queue.append(k + o)
                        }
                    }
                    if queue.count > 2000 { return seen }
                }
            }
        }
        return nil
    }
    func index(_ p: Spot) -> Int? {
        let a = Int(((p.x - ox) / cell).rounded())
        let b = Int(((p.z - oz) / cell).rounded())
        guard a > 1, b > 1, a < n - 2, b < n - 2 else { return nil }
        let k = b * n + a
        if d[k] >= 0 {
            last = k
            return k
        }
        if last >= 0, abs(last % n - a) < 5, abs(last / n - b) < 5 { return last }
        for q in 1...3 {
            for i in -q...q {
                for j in -q...q {
                    let m = k + i + j * n
                    if m >= 0, m < d.count, d[m] >= 0 { return m }
                }
            }
        }
        return nil
    }
    public func left(_ p: Spot) -> Double? { index(p).map { Double(steps[$0]) * cell * 0.85 } }
    /// The next points of the way, about `every` metres apart.
    public func ahead(_ p: Spot, points: Int, every: Double = 3) -> [Spot] {
        guard var k = index(p) else { return [] }
        var out: [Spot] = []
        var raw: [Spot] = []
        let hop = max(1, Int(every / cell))
        for step in 0..<(points * hop * 2) {
            if d[k] == 0 {
                raw.append(goal)
                break
            }
            var best = k
            for o in [1, -1, n, -n, n + 1, n - 1, -n + 1, -n - 1] {
                let m = k + o
                if m >= 0, m < d.count, d[m] >= 0, d[m] < d[best] {
                    if abs(o) != 1 && abs(o) != n && (d[k + (o > 0 ? n : -n)] < 0 || d[k + (o > 0 ? o - n : o + n)] < 0) {
                        continue
                    }
                    best = m
                }
            }
            if best == k { break }
            k = best
            _ = step
            raw.append(Spot(ox + Double(k % n) * cell, oz + Double(k / n) * cell))
        }
        for i in stride(from: hop - 1, to: raw.count, by: hop) {
            var x = 0.0
            var z = 0.0
            var c = 0.0
            for j in max(0, i - 3)...min(raw.count - 1, i + 3) {
                x += raw[j].x
                z += raw[j].z
                c += 1
            }
            out.append(Spot(x / c, z / c))
            if out.count == points { break }
        }
        return out
    }
}
