import XCTest

@testable import PramDadCore

/// Plays the whole playground, with a dad who keeps up, a dad who dawdles and every number of children.
final class GreenTests: XCTestCase {
    private let walls = Green.walls()
    private func play(seed: UInt64, kids: Int, pace: Float, lag: Float, dt: Float = 1 / 30) -> (Green, Float, [String]) {
        var g = Green(seed: seed, kids: kids)
        var me = Spot(-0.4, 11.6)
        var time: Float = 0
        var bad: Set<String> = []
        var idle: Float = 0
        while g.mode != .over && time < 900 {
            time += dt
            idle -= dt
            let to = g.target
            var speed: Float = 0
            if g.mode == .act || g.mode == .off {
                me = g.dad.spot
                idle = lag
            } else if !g.near && idle < 0 && me.far(to) > 0.2 {
                let w = Green.ahead(me, to)
                me =
                    walls.slide(
                        Spot(me.x + Double(sinf(w) * pace * dt), me.z + Double(cosf(w) * pace * dt)), radius: 0.34
                    ).0
                speed = pace
            }
            _ = g.tick(dt, me: me, way: 0, speed: speed)
            if g.near && idle < 0 { _ = g.tap() }
            for f in g.faults { bad.insert("\(g.turn.thing) \(g.k) \(g.mode): \(f)") }
            for (i, a) in g.kids.enumerated() where a.role == .runner && a.pose.y < 0.1 {
                let q = Double(hypotf(a.pose.x - g.bea.x, a.pose.z - g.bea.z))
                if q < 0.2 && g.bea.y < 0.1 { bad.insert("child \(i) is inside her at \(g.turn.thing)") }
            }
        }
        return (g, time, bad.sorted())
    }
    func testEveryoneFinishes() {
        for seed in 1...12 {
            for (pace, lag) in [(Float(1.9), Float(0.4)), (1.1, 6)] {
                let (g, time, bad) = play(seed: UInt64(seed), kids: [8, 7, 6, 5][seed % 4], pace: pace, lag: lag)
                XCTAssertEqual(g.mode, .over, "stopped at \(g.turn.thing) \(g.k) \(g.mode) \(g.bea) \(g.dad)")
                XCTAssertEqual(bad, [])
                XCTAssertGreaterThanOrEqual(g.quality, 0.72)
                if seed == 1 { print("playground", pace, Int(time), "s, quality", g.quality) }
            }
        }
    }
    func testNothingStartsWithoutDad() {
        var g = Green(seed: 3)
        for _ in 0..<1200 { _ = g.tick(1 / 30, me: Spot(12, 6), way: 0, speed: 0) }
        XCTAssertEqual(g.n, 0)
        XCTAssertFalse(g.near)
        XCTAssertTrue(g.tap().isEmpty)
        XCTAssertLessThan(g.bea.far(g.turn.at), 20)
    }
    /// From anywhere on the lawn, to each thing, against the same walls as the player.
    func testNoCornerHoldsDad() {
        var stuck: Set<String> = []
        for t in Green.turns {
            for s in t.steps.prefix(1) {
                let to = Spot(Double(s.dad.x), Double(s.dad.z))
                for i in stride(from: -15.0, through: 15, by: 1.1) {
                    for k in stride(from: -13.0, through: 13, by: 1.1) {
                        var me = Spot(i, k)
                        guard Green.inside(me), !walls.slide(me, radius: 0.34).1 else { continue }
                        if Green.round.contains(where: { $0.at.far(me) < $0.r - 0.6 }) { continue }
                        var n = 0
                        while me.far(to) > 0.9 && n < 900 {
                            let w = Green.ahead(me, to)
                            me = walls.slide(Spot(me.x + Double(sinf(w)) * 0.06, me.z + Double(cosf(w)) * 0.06), radius: 0.34).0
                            n += 1
                        }
                        if n >= 900 { stuck.insert("\(t.thing) from \(i) \(k): stops at \(me)") }
                    }
                }
            }
        }
        XCTAssertEqual(stuck.sorted().prefix(12), [])
    }
    func testWordsFit() {
        for t in Green.turns {
            XCTAssertLessThanOrEqual(t.end.count, 66, t.end)
            for s in t.steps {
                XCTAssertLessThanOrEqual(s.line.count, 66, s.line)
                XCTAssertLessThanOrEqual(s.label.count, 28, s.label)
            }
        }
        for c in Green.chatter { XCTAssertLessThanOrEqual(c.1.count, 66, c.1) }
    }
    func testNothingTouches() {
        for (i, a) in Green.round.enumerated() {
            for b in Green.round.dropFirst(i + 1) { XCTAssertGreaterThan(a.at.far(b.at), a.r + b.r + 0.3) }
        }
        for t in Green.turns { XCTAssertTrue(Green.inside(t.at), "\(t.thing)") }
    }
}
