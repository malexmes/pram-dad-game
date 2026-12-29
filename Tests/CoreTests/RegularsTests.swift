import XCTest

@testable import PramDadCore

final class RegularsTests: XCTestCase {
    func testEverythingSaidInTheStreetFitsItsBubble() {
        let lines =
            Words.nearly.flatMap { $0 } + Words.nigel + Words.fundraiser + Words.pushing + Words.tired + Words.wired
            + Words.anxious
            + Words.crossing + Words.bumpInto + Words.sights.flatMap { $0 }
        for l in lines { XCTAssertLessThanOrEqual(l.count, 66, l) }
        XCTAssertEqual(Words.nearly.count, 5)
    }
    func testSavesFromBeforeNigelStillOpen() throws {
        var p = Profile()
        p.today = Day(episode: 2, home: Railway.homes[0].name, seed: 4)
        let all = try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(p)) as? [String: Any])
        XCTAssertNil(all["nigel"])
        let q = try JSONDecoder().decode(Profile.self, from: JSONEncoder().encode(p))
        XCTAssertNil(q.nigel)
        XCTAssertEqual(q.today?.chatted, false)
    }
    func testSayingNoToTheFundraisersIsFine() {
        for c in Trouble.clipboard.choices {
            var d = Day(episode: 1, home: Railway.homes[0].name, seed: 9)
            let before = d.needs[.happiness] ?? 0
            d.hit(Trouble.clipboard)
            _ = d.settle(Trouble.clipboard, c, quality: 1)
            XCTAssertGreaterThanOrEqual(d.needs[.happiness] ?? 0, before - 3)
            XCTAssertNil(d.pending)
        }
    }
}
