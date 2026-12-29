import XCTest

@testable import PramDadCore

final class NavTests: XCTestCase {
    func testTrailGoesRoundAWall() {
        var w = Walls()
        w.add(-40, 0, 40, 0)
        let t = Trail(goal: Spot(0, -30), walls: w, half: 120)
        var p = Spot(0, 30)
        var n = 0
        while p.far(t.goal) > 2 && n < 4000 {
            guard let a = t.ahead(p, points: 1).first else { return XCTFail("lost") }
            let l = max(0.01, p.far(a))
            p = w.slide(Spot(p.x + (a.x - p.x) / l * 0.2, p.z + (a.z - p.z) / l * 0.2), radius: 0.6).0
            n += 1
        }
        XCTAssertLessThan(p.far(t.goal), 2.5)
        XCTAssertGreaterThan(n, 350)
    }
    func testNobodyWalksThroughWalls() {
        var w = Walls()
        w.add(-50, 0, 50, 0)
        var p = Spot(0, 3)
        for _ in 0..<200 { p = w.slide(Spot(p.x, p.z - 0.15), radius: 0.6).0 }
        XCTAssertGreaterThan(p.z, 0.5)
    }
}
