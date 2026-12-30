import XCTest

@testable import PramDadCore

final class GiveWayTests: XCTestCase {
    /// Drives a car past Dad, who is out in the road, and says how near its front came to his line.
    private func gap(_ aside: Float, long: Float, top: Float, crossing: Bool) -> Float {
        var s: Float = -60
        var v = top
        for _ in 0..<1200 {
            let stop = GiveWay.stops([s, aside], [1, 0], long: long, for: [0, 0], crossing: crossing)
            v += ((stop ? 0 : top) - v) * min(1, (stop ? 4 : 1) / 60)
            s += v / 60
        }
        return -s - long / 2
    }

    func testEveryLaneWaitsWhileThePramCrosses() {
        for (long, top) in [(Float(4.3), Float(7.5)), (9.4, 6)] {
            for aside in stride(from: Float(-10), through: 10, by: 0.5) {
                XCTAssertGreaterThan(gap(aside, long: long, top: top, crossing: true), 6, "\(aside) \(long)")
            }
        }
    }

    func testTheRoadFlowsWhenHeIsOnThePavement() {
        XCTAssertLessThan(gap(5, long: 4.3, top: 7.5, crossing: false), 0)
        XCTAssertGreaterThan(gap(1, long: 4.3, top: 7.5, crossing: false), 6)
    }
}

final class TarmacTests: XCTestCase {
    func testTheRoadIsWhereItIsDrawn() {
        var t = Tarmac()
        XCTAssertFalse(t.holds(Spot(0, 0), near: 5))
        for flip in [false, true] {  // either way round
            t = Tarmac()
            t.add([0, 0], flip ? [10, 6] : [10, 0], flip ? [10, 0] : [10, 6])
            t.add([0, 0], flip ? [0, 6] : [10, 6], flip ? [10, 6] : [0, 6])
            XCTAssertTrue(t.holds(Spot(5, 3)))
            XCTAssertTrue(t.holds(Spot(1, 5)))
            XCTAssertFalse(t.holds(Spot(5, 7)))
            XCTAssertTrue(t.holds(Spot(5, 7), near: 1.5))
            XCTAssertTrue(t.holds(Spot(-1, -1), near: 1.5))
            XCTAssertFalse(t.holds(Spot(-1.3, -1.3), near: 1.5))
        }
        t = Tarmac()
        t.add([1, 1], [1, 1], [1, 1])  // a triangle with no size does no harm
        XCTAssertFalse(t.holds(Spot(3, 3), near: 1))
    }
}
