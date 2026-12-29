import XCTest

@testable import PramDadCore

final class SteerTests: XCTestCase {
    /// Walks for a while with a camera that comes round behind Dad, as the real one does.
    private func go(
        _ s: inout Steer, _ x: Float, _ y: Float, _ seconds: Float, top: Float = 2.2, way: Float? = nil, at rate: Float = 60
    )
        -> SIMD2<Float>
    {
        var p = SIMD2<Float>(0, 0)
        var bearing = s.heading
        for _ in 0..<Int(seconds * rate) {
            s.step(x: x, y: y, bearing: bearing, top: top, way: way, dt: 1 / rate)
            bearing = Steer.wrap(bearing + Steer.wrap(s.heading - bearing) * min(1, 2.6 / rate))
            p += SIMD2(sinf(s.heading), cosf(s.heading)) * s.speed / rate
        }
        return p
    }
    func testForwardIsStraightAndReachesFullSpeed() {
        var s = Steer()
        let p = go(&s, 0, -1, 4)
        XCTAssertEqual(s.speed, 2.2, accuracy: 0.02)
        XCTAssertEqual(p.x, 0, accuracy: 0.01)
        XCTAssertGreaterThan(p.y, 7)
    }
    func testPullingBackReversesWithoutTurningRound() {
        var s = Steer()
        let p = go(&s, 0.1, 1, 4)
        XCTAssertTrue(s.backing)
        XCTAssertEqual(s.speed, -Steer.back, accuracy: 0.02)
        XCTAssertLessThan(p.y, -2.5)
        XCTAssertLessThan(abs(s.heading), 0.6)
    }
    /// The back of the pram goes to the side the thumb is on.
    func testReversingSteersTheWayTheThumbPoints() {
        var r = Steer()
        var l = Steer()
        XCTAssertLessThan(go(&r, 0.5, 0.85, 3).x, -0.05)  // seen from behind Dad, right is towards minus x
        XCTAssertGreaterThan(go(&l, -0.5, 0.85, 3).x, 0.05)
    }
    func testHoldingSidewaysGoesAllTheWayRound() {
        for x in [Float(1), -1] {
            var s = Steer()
            var turned: Float = 0
            var was = s.heading
            for _ in 0..<60 {
                _ = go(&s, x, 0, 0.1)
                turned += Steer.wrap(s.heading - was)
                was = s.heading
            }
            XCTAssertGreaterThan(abs(turned), 2 * .pi)
            XCTAssertEqual(turned > 0, x < 0)
        }
    }
    func testASmallLeanIsAGentleBend() {
        var s = Steer()
        _ = go(&s, 0.15, -0.98, 1)
        XCTAssertLessThan(abs(s.heading), 0.35)
    }
    func testNearlyStraightAheadLeansTowardsTheArrows() {
        var with = Steer()
        var without = Steer()
        _ = go(&with, 0, -1, 2, way: 0.5)
        _ = go(&without, 0, -1, 2)
        XCTAssertGreaterThan(with.heading, 0.2)
        XCTAssertEqual(without.heading, 0, accuracy: 0.001)
    }
    func testLettingGoStopsQuicklyAndRestingAThumbDoesNothing() {
        var s = Steer()
        _ = go(&s, 0, -1, 2, top: 4)
        _ = go(&s, 0, 0, 1)
        XCTAssertEqual(s.speed, 0)
        XCTAssertEqual(go(&s, 0.05, 0.05, 1), .zero)
    }
    /// An old phone at 30 frames a second turns the same corner as a new one at 60, and one slow frame never spins him round.
    func testItFeelsTheSameOnEveryPhone() {
        var fast = Steer()
        var slow = Steer()
        _ = go(&fast, 0.7, -0.7, 1.5, at: 60)
        _ = go(&slow, 0.7, -0.7, 1.5, at: 30)
        XCTAssertEqual(fast.heading, slow.heading, accuracy: 0.12)
        var s = Steer()
        for _ in 0..<200 { s.step(x: 1, y: -0.2, bearing: s.heading, top: 4, dt: 0.05) }
        XCTAssertTrue(s.heading.isFinite && abs(s.speed) <= 4.01)
    }
}
