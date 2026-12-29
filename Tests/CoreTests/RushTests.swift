import XCTest

@testable import PramDadCore

final class RushTests: XCTestCase {
    /// Five hundred walks, from very good to very bad. Every one gets to the shop, and every one ends kindly.
    func testEveryWalkCanBeFinished() {
        var low = 101
        var high = -1
        for seed in UInt64(1)...500 {
            var r = Rush(seed: seed)
            var d = Dice(seed)
            let skill = Double(seed % 5) / 4
            XCTAssertEqual(r.list.count, 3)
            XCTAssertEqual(Set(r.shelf.map(\.name)).count, 9, "nine different things on the shelf")
            XCTAssertTrue(r.list.allSatisfy { r.shelf.contains($0) }, "everything she asked for is in the shop")
            XCTAssertGreaterThan(r.shelf.filter(\.treat).count, 0, "there is something nice")
            XCTAssertEqual(r.score(r.list + [r.shelf.first { $0.treat }!]), 1)
            XCTAssertEqual(r.score([]), 0)
            var began: [Rush.Moment] = []
            for step in 0...260 {
                began += r.walk(part: Double(step) / 260, seconds: 0.25)
                if d.chance(0.02 + skill * 0.1), let m = r.phone ?? r.pram ?? r.open.first { r.settle(m, quality: skill) }
            }
            XCTAssertEqual(began.count, 5)
            XCTAssertEqual(began.first, .home, "there is always a shop to walk to")
            XCTAssertEqual(began.last, .pile)
            while let m = r.phone ?? r.pram ?? r.open.first { r.settle(m, quality: skill) }
            XCTAssertEqual(Set(r.done), Set(Rush.Moment.allCases))
            XCTAssertGreaterThanOrEqual(r.calm, 10)
            r.shop(quality: skill)
            XCTAssertTrue((0...100).contains(r.total))
            XCTAssertTrue(r.thanks("Bea").contains("Come here, both of you"))
            (low, high) = (min(low, r.total), max(high, r.total))
        }
        print("All at Once scores from", low, "to", high)
        XCTAssertGreaterThan(high, 85)
        XCTAssertLessThan(low, 50)
    }
    /// An older save has never heard of this mode, and must still open.
    func testOldSavesStillOpen() throws {
        let old = try JSONEncoder().encode(Profile())
        XCTAssertFalse(String(decoding: old, as: UTF8.self).contains("\"rush\""))
        XCTAssertNil(try JSONDecoder().decode(Profile.self, from: old).rush)
    }
}
