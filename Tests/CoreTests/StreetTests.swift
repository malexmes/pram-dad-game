import XCTest

@testable import PramDadCore

/// Walks every stop in the game on the real map. `python3 tools/walls.py` writes the walls first.
final class StreetTests: XCTestCase {
    func testEveryStopCanBeReachedOnFoot() throws {
        let file = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("../../.build/walls.bin")
        guard let d = try? Data(contentsOf: file) else { throw XCTSkip("run tools/walls.py first") }
        var o = 0
        func read<T>(_ t: T.Type) -> T {
            defer { o += MemoryLayout<T>.size }
            return d.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: o, as: t) }
        }
        for _ in 0..<Int(read(UInt32.self)) {
            let l = Int(read(UInt32.self))
            let name = String(decoding: d[o..<(o + l)], as: UTF8.self)
            o += l
            let start = Spot(read(Double.self), read(Double.self))
            let goal = Spot(read(Double.self), read(Double.self))
            var walls = Walls()
            for _ in 0..<(Int(read(UInt32.self)) / 4) {
                walls.add(read(Float.self), read(Float.self), read(Float.self), read(Float.self))
            }
            let ground = [UInt8](d[o..<(o + 560 * 560)])
            o += ground.count
            var roads: [Road] = []
            for _ in 0..<(Int(read(UInt32.self)) / 5) {
                roads.append(
                    Road(read(Float.self), read(Float.self), read(Float.self), read(Float.self), width: read(Float.self)))
            }
            func road(_ p: Spot) -> Bool {
                roads.contains { q in
                    let (x, z) = (Float(p.x) - q.x1, Float(p.z) - q.z1)
                    let (dx, dz) = (q.x2 - q.x1, q.z2 - q.z1)
                    let l = dx * dx + dz * dz
                    let t = l > 0 ? min(1, max(0, (x * dx + z * dz) / l)) : 0
                    return hypotf(x - dx * t, z - dz * t) < q.width / 2
                }
            }
            func dry(_ p: Spot) -> Bool {
                let a = Int(((p.x - goal.x + 420) / 1.5).rounded())
                let b = Int(((p.z - goal.z + 420) / 1.5).rounded())
                return ground[max(0, min(559, b)) * 560 + max(0, min(559, a))] != 0
            }
            let t = Trail(goal: goal, walls: walls, from: start, roads: roads)
            let moved = t.goal.far(goal)
            print(name, "finish moved", Int(moved), "m, walk", Int(t.left(start) ?? -1), "m")
            XCTAssertLessThan(moved, 30, "\(name): the finish is too far from the place")
            XCTAssertNotNil(t.left(start), "\(name): no way from the start")
            let (far, steps) = walk(t, from: start, walls)
            let off = steps.filter { !dry($0) }.count
            let onRoad = stride(from: 0, to: steps.count, by: 20).filter { road(steps[$0]) }.count * 2000 / max(1, steps.count)
            print(name, "steps", steps.count, "off the ground", off, "in the road", onRoad, "%")
            XCTAssertLessThan(Double(off), Double(steps.count) * 0.06, "\(name): the way leaves the ground")
            XCTAssertLessThan(far, 4, "\(name): stopped \(Int(far)) m short")
        }
    }

    /// The same small steps as `World.advance`, with a stick that always points along the arrows.
    private func walk(_ t: Trail, from start: Spot, _ walls: Walls) -> (Double, [Spot]) {
        var steps: [Spot] = []
        var p = start
        var best = p.far(t.goal)
        for _ in 0..<12000 {
            guard let a = t.ahead(p, points: 3, every: 2).last else { return (best, steps) }
            let l = max(0.01, p.far(a))
            let sx = (a.x - p.x) / l
            let sz = (a.z - p.z) / l
            let s = walls.slide(Spot(p.x + sx * 0.407, p.z + sz * 0.407), radius: 0.62).0
            p = Spot(s.x - sx * 0.35, s.z - sz * 0.35)
            best = min(best, p.far(t.goal))
            steps.append(p)
            if best < 4 { break }
        }
        return (best, steps)
    }
}
