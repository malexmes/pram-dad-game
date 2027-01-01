import XCTest

@testable import PramDadCore

/// Every scene comes to an end by itself, whatever anybody does or does not do, and everything it asks for exists.
final class ActTests: XCTestCase {
    private var stops: [(String, Double)] {
        Story.episodes.flatMap { e in e.stops.map { ($0.id, e.months) } } + Story.errands.map { ($0.id, 2.0) }
            + (1...7).map { ("end\($0)", Story.episode($0).months) }
            + Acts.troubles.flatMap { id in [2.0, 8, 30].map { (id, $0) } }
    }
    private func models() -> Set<String> {
        let u = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("PramDad/Resources")
        let all = FileManager.default.enumerator(atPath: u.path)?.compactMap { $0 as? String } ?? []
        return Set(all.map { (($0 as NSString).lastPathComponent as NSString).deletingPathExtension })
    }
    private enum Player { case good, nobody, mad }
    /// Plays one scene to the end, or for four minutes. Returns how long it took and how well it went.
    private func play(_ first: any Act, _ who: Player, _ seed: UInt64, each: (any Act) -> Void = { _ in }) -> (Double, Double) {
        var a = first
        var h = Hand()
        var d = Dice(seed)
        var t = 0.0
        while !a.over && t < 240 {
            if Int(t * 20) % 3 == 0 {
                switch who {
                case .good:
                    switch a.best {
                    case .tap(let i): _ = a.tap(i)
                    case .slide(let x): h.x = x
                    case .hold(let on): h.down = on
                    case .none: break
                    }
                case .nobody: break
                case .mad:
                    h.x = d.unit()
                    h.down = d.chance(0.5)
                    _ = a.tap(Int(d.next() % 9) - 1)
                }
            }
            _ = a.tick(0.05, h)
            each(a)
            t += 0.05
        }
        return (t, a.quality)
    }
    func testEveryDayHasItsScenes() {
        let old: Set = ["green", "lincolns", "tower", "towerbridge", "potters", "serpentine"]
        for (id, m) in stops where !old.contains(id) { XCTAssertNotNil(Acts.at(id, months: m, easy: false, seed: 1), id) }
    }
    /// Whatever the player can choose in the street that used to be a small drawn game is a scene now, and every scene can be reached.
    func testEverySurpriseIsActed() {
        var all = Trouble.pool(.street, episode: 1)
        for e in 2...7 { all += Trouble.pool(.street, episode: e) }
        all += [Trouble.poo(table: 100, episode: 1), Trouble.clipboard]
        let asked = Set(all.flatMap { s in s.choices.filter { $0.game != nil }.map { "\(s.id).\($0.id)" } })
        XCTAssertEqual(asked, Set(Acts.troubles))
        for id in asked { XCTAssertNotNil(Acts.at(id, months: 8, easy: false, seed: 1), id) }
    }
    func testEveryDayIsDifferent() {
        for e in Story.episodes {
            let kinds = e.stops.compactMap { Acts.at($0.id, months: e.months, easy: false, seed: 1).map { "\(type(of: $0))" } }
            XCTAssertEqual(Set(kinds).count, kinds.count, "day \(e.id): \(kinds)")
        }
    }
    func testEverySceneEnds() {
        for (id, m) in stops {
            for easy in [false, true] {
                for seed in 1...UInt64(4) {
                    guard let a = Acts.at(id, months: m, easy: easy, seed: seed) else { continue }
                    for who in [Player.good, .nobody, .mad] {
                        let (t, q) = play(a, who, seed)
                        XCTAssertLessThan(t, who == .good ? 60 : 150, "\(id) does not end for \(who), easy \(easy)")
                        XCTAssertTrue((0...1).contains(q), "\(id) quality \(q)")
                        if who == .good { XCTAssertGreaterThan(q, 0.6, "\(id) is too hard for a good player") }
                    }
                }
            }
        }
    }
    func testEverythingInItExists() {
        let have = models()
        for (id, m) in stops {
            guard let a = Acts.at(id, months: m, easy: false, seed: 3) else { continue }
            func known(_ n: String) -> Bool { Bits.all[n] != nil || have.contains(n.replacingOccurrences(of: "*", with: "")) }
            for p in a.set.pieces { XCTAssertTrue(known(p.id), "\(id): no \(p.id)") }
            for who in [Player.good, .mad] {
                _ = play(a, who, 5) { s in
                    let f = s.frame
                    for p in f.props where !known(p.name) { XCTFail("\(id): no \(p.name)") }
                    for v in [f.eye, f.aim, SIMD3(f.dad.x, f.dad.y, f.dad.z), SIMD3(f.bea.x, f.bea.y, f.bea.z)]
                    where !(abs(v.x) + abs(v.y) + abs(v.z)).isFinite {
                        XCTFail("\(id): somebody is nowhere")
                    }
                    if !(20...80).contains(f.lens) { XCTFail("\(id): lens \(f.lens)") }
                    if f.props.count > 90 { XCTFail("\(id): \(f.props.count) things at once") }
                    if s.panel.buttons.count > 6 { XCTFail("\(id): too many buttons") }
                }
            }
        }
    }
    func testNobodyTalksTooLong() {
        for (id, m) in stops {
            guard var a = Acts.at(id, months: m, easy: false, seed: 9) else { continue }
            var d = Dice(4)
            var h = Hand()
            for _ in 0..<3000 where !a.over {
                h.x = d.unit()
                h.down = d.chance(0.6)
                for e in a.tap(Int(d.next() % 6)) + a.tick(0.05, h) {
                    if case .say(_, let s) = e { XCTAssertLessThanOrEqual(s.count, 74, "\(id): \(s)") }
                }
                if let n = a.panel.note { XCTAssertLessThanOrEqual(n.count, 90, "\(id): \(n)") }
            }
        }
    }
    /// The promise that was broken once: something happens in every street, the big one comes once and Gary or Nigel turns up.
    func testEveryDayHasItsSurprises() {
        for e in 1...7 {
            for seed in 1...UInt64(60) {
                var d = Day(episode: e, home: "Radlett", seed: seed)
                var seen: [String] = []
                for n in 0..<3 {
                    d.reachStreet(n)
                    if let s = d.streetTrouble(n, table: 200) {
                        seen.append(s.id)
                        d.hit(s)
                        _ = d.settle(s, s.choices[0], quality: 1)
                    }
                }
                XCTAssertEqual(seen.count, 3, "day \(e) \(seen)")
                XCTAssertEqual(seen.filter { $0 == "poo" }.count, 1, "day \(e) \(seen)")
                if let s = Trouble.star(e) { XCTAssertTrue(seen.contains(s.id), "day \(e) has no \(s.id): \(seen)") }
                XCTAssertTrue((0...2).contains(d.raceStreet))
            }
        }
    }
    func testNigelsStoryIsShortEnoughToRead() {
        for s in Words.saga {
            XCTAssertLessThanOrEqual(s.dad.count, 66, s.dad)
            XCTAssertLessThanOrEqual(s.him.count, 66, s.him)
            XCTAssertTrue((0...7).contains(s.prize))
        }
        XCTAssertGreaterThanOrEqual(Words.waits.count, 10)
    }
}
