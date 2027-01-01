import XCTest

@testable import PramDadCore

final class EaseTests: XCTestCase {
    private func level(_ gb: Double = 8, _ free: Double? = 2000, heat: Int = 0, warned: Bool = false, cut: Bool = false) -> Int {
        Ease.level(gigabytes: gb, free: free, heat: heat, warned: warned, cut: cut)
    }
    func testAPhoneInTroubleGetsLessToDo() {
        XCTAssertEqual(level(), 0)
        XCTAssertEqual(level(3), 1)
        XCTAssertEqual(level(8, nil), 0)
        XCTAssertEqual(level(8, 200), 2)
        XCTAssertEqual(level(8, 100), 3)
        XCTAssertEqual(level(heat: 1), 0)
        XCTAssertEqual(level(heat: 2), 2)
        XCTAssertEqual(level(heat: 3), 3)
        XCTAssertEqual(level(warned: true), 2)
        XCTAssertEqual(level(3, cut: true), 2)
        XCTAssertEqual(level(3, 100, heat: 3, warned: true, cut: true), 3)
    }
    func testEveryStepIsLighter() {
        for n in 1...3 {
            let (a, b) = (Ease(level: n - 1), Ease(level: n))
            XCTAssertLessThanOrEqual(b.reach, a.reach)
            XCTAssertLessThan(b.people, a.people)
            XCTAssertLessThan(b.cars, a.cars)
            XCTAssertLessThan(b.sharp, a.sharp)
            XCTAssertLessThanOrEqual(b.frames, a.frames)
        }
        XCTAssertEqual(Ease(level: 0, saving: true).frames, 30)
        XCTAssertEqual(Ease(level: 9).level, 3)
    }
    func testItLightensAtOnceAndRecoversSlowly() {
        var e = Easing()
        e.feel(3, after: 2)
        XCTAssertEqual(e.level, 3)
        for _ in 0..<29 { e.feel(0, after: 2) }
        XCTAssertEqual(e.level, 3)
        e.feel(0, after: 2)
        XCTAssertEqual(e.level, 2)
        e.feel(2, after: 2)  // still needed, so the minute starts again
        for _ in 0..<60 { e.feel(0, after: 2) }
        XCTAssertEqual(e.level, 0)
    }
    func testAPhoneThatStrugglesIsAskedForLessAndNotAskedAgain() {
        var s = Strain()
        for _ in 0..<50 { s.feel(drawn: 58, wanted: 60) }
        XCTAssertEqual(s.level, 0)
        for _ in 0..<2 { s.feel(drawn: 20, wanted: 60) }
        s.feel(drawn: 55, wanted: 60)  // one good spell, so the count starts again
        XCTAssertEqual(s.level, 0)
        for _ in 0..<3 { s.feel(drawn: 20, wanted: 60) }
        XCTAssertEqual(s.level, 1)
        for _ in 0..<30 { s.feel(drawn: 10, wanted: 60) }
        XCTAssertEqual(s.level, 2)
        for _ in 0..<50 { s.feel(drawn: 30, wanted: 30) }
        XCTAssertEqual(s.level, 2)
    }
    /// A save with something missing from it must never stop the game.
    func testABrokenSaveStillPlays() {
        var d = Day(episode: 3, home: Railway.homes[0].name, seed: 5)
        d.needs = [:]
        _ = (d.worst, d.crying, d.fuss)
        d.pass(30, moving: true)
        XCTAssertTrue(d.has(nil))
        d.use(.wipes)
    }
}
