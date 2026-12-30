import XCTest

@testable import PramDadCore

final class RegularsTests: XCTestCase {
    func testEverythingSaidInTheStreetFitsItsBubble() {
        let lists: [[String]] = [
            Words.nigel, Words.fundraiser, Words.pushing, Words.tired, Words.wired, Words.anxious, Words.challenge,
            Words.racing, Words.won, Words.lost, [3, 5, 10, 20].compactMap(Words.goes), Words.whee, Words.puffed, Words.hush,
            Words.legs, Words.down, Words.upYouCome, Rush.muted, Rush.overheard, Words.crossing, Words.bumpInto, Words.across,
            Words.roadAhead, Words.notHere, Words.waterSide, Words.waterBoth
        ]
        var lines: [String] = lists.flatMap { $0 }
        lines += Words.nearly.flatMap { $0 }
        lines += Words.sights.flatMap { $0 }
        for l in lines { XCTAssertLessThanOrEqual(l.count, 66, l) }
        XCTAssertEqual(Words.nearly.count, 8)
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
    /// The work calls and Nigel's news are the bits people laugh at, so nobody should miss them.
    func testEveryDayAfterTheFirstHasItsStar() {
        XCTAssertNil(Trouble.star(1))
        XCTAssertEqual(Set(Trouble.all.map(\.id)).count, Trouble.all.count)
        for n in 2...6 {
            for seed in 1...20 {
                var d = Day(episode: n, home: Railway.homes[0].name, seed: UInt64(seed))
                let got = (0..<3).compactMap { d.streetTrouble($0, table: 200)?.id }
                XCTAssertTrue(got.contains(Trouble.star(n)?.id ?? "none"), "\(n) \(got)")
            }
        }
    }
    func testEveryWorkCallFitsTheScreen() {
        for c in Rush.calls { for t in c.noises + c.questions { XCTAssertLessThanOrEqual(t.count, 25, t) } }
    }
}
