import XCTest

@testable import PramDadCore

/// Plays whole days without a screen. `skill` is how well the little games go.
func play(_ ep: Int, seed: UInt64, skill: Double, sense: Bool, help: Double = 0) -> (Result, Day) {
    var bot = Dice(seed ^ 0xABCDEF)
    var d = Day(episode: ep, home: Railway.homes[Int(seed % 9)].name, seed: seed, help: help)
    func q(_ b: inout Dice) -> Double { min(1, max(0, skill + (b.unit() - 0.5) * 0.4)) }
    func fix(_ d: inout Day, _ b: inout Dice) {
        guard let s = d.pending else { return }
        let ok = s.choices.filter { d.has($0.needs) }
        XCTAssertFalse(ok.isEmpty, s.id)
        let c = b.pick(ok)
        _ = d.settle(s, c, quality: q(&b))
    }
    func mind(_ d: inout Day, _ b: inout Dice) {  // look after whatever is worst
        for _ in 0..<(sense ? 2 : 1) {
            guard d.needs[d.worst]! < (sense ? 52 : 26) else { return }
            let m: [Need: Care] = [
                .food: .feed, .cleanliness: .change, .rest: .rock, .fun: .play, .happiness: .play, .warmth: .layers,
                .comfort: .rock
            ]
            let c = sense || b.chance(0.6) ? m[d.worst]! : b.pick(Care.allCases)
            if d.can(c) == nil { _ = d.care(c, quality: q(&b), seated: b.chance(0.7)) }
        }
    }
    d.pack(
        sense ? [.nappies, .wipes, .milk, .snack, .spareClothes, .blanket] : Array(Item.allCases.shuffled(using: &bot).prefix(6)))
    _ = d.train(home: false)
    if d.pending != nil { d.hit(d.pending!) }
    fix(&d, &bot)
    for n in 0..<3 {
        mind(&d, &bot)
        let r = d.routes(to: n)
        let pick = sense ? r[1 + Int(bot.next() % 3)] : bot.pick(r)
        d.take(pick, to: n)
        if d.pending != nil { d.hit(d.pending!) }
        fix(&d, &bot)
        d.reachStreet(n)
        for _ in 0..<30 { d.street(metres: 4, seconds: 1.6) }
        if let s = d.streetTrouble(n, table: 400) {
            d.hit(s)
            fix(&d, &bot)
        }
        for _ in 0..<3 where bot.chance(0.6) { d.sight() }
        if d.energy < 55 || bot.chance(0.4) { _ = d.coffee(Int(bot.next() % 3)) }
        mind(&d, &bot)
        for _ in 0..<30 { d.street(metres: 4, seconds: 1.6) }
        _ = d.job(n, quality: q(&bot))
    }
    if d.walked < 9.2 && d.minutesLeft > 80 { d.lap(min(2, 9.25 - d.walked)) }
    mind(&d, &bot)
    _ = d.train(home: true)
    return (d.finish(), d)
}

final class DayTests: XCTestCase {
    func testBalance() {
        for (name, skill, sense) in [("careless", 0.3, false), ("ordinary", 0.6, true), ("excellent", 0.88, true)] {
            for ep in 1...7 {
                var m: [Medal: Int] = [:]
                var sum = 0
                var km = 0.0
                var left = 0
                let n = 400
                for s in 0..<n {
                    let (r, d) = play(ep, seed: UInt64(s) &* 7717 &+ 3, skill: skill, sense: sense)
                    m[r.medal, default: 0] += 1
                    sum += r.total
                    km += r.walked
                    left += r.minutesLeft
                    XCTAssertTrue(d.pooDone)
                    XCTAssertEqual(d.phase, .done)
                }
                let pass = Double(n - m[.none, default: 0]) / Double(n)
                print(
                    "\(name) ep\(ep) mean \(sum / n) km \(String(format: "%.1f", km / Double(n))) left \(left / n) gold \(m[.gold, default: 0]) silver \(m[.silver, default: 0]) bronze \(m[.bronze, default: 0]) none \(m[.none, default: 0])"
                )
                if name == "ordinary" {
                    XCTAssertGreaterThan(pass, 0.7)
                    XCTAssertLessThan(m[.gold, default: 0], 160)
                }
                if name == "careless" {
                    XCTAssertLessThan(pass, 0.93)
                    XCTAssertGreaterThan(pass, 0.35)
                }
                if name == "excellent" { XCTAssertGreaterThan(pass, 0.97) }
            }
        }
    }
    func testEverybodyGetsThereInTheEnd() {  // even careless players, with Gran's help
        for ep in 1...7 {
            for s in 0..<200 {
                var help = 0.0
                var passed = false
                for t in 0..<9 where !passed {
                    passed = play(ep, seed: UInt64(s * 31 + t), skill: 0.4, sense: false, help: help).0.passed
                    help = min(18, help + 6)
                }
                XCTAssertTrue(passed, "episode \(ep) seed \(s)")
            }
        }
    }
    func testTheSameSeedGivesTheSameDay() {
        XCTAssertEqual(play(3, seed: 42, skill: 0.6, sense: true).1, play(3, seed: 42, skill: 0.6, sense: true).1)
    }
    func testTrainsNeverCountAsWalking() {
        var d = Day(episode: 1, home: "Radlett", seed: 1)
        d.pack([.milk])
        _ = d.train(home: false)
        XCTAssertEqual(d.walked, 0.8, accuracy: 0.001)
        XCTAssertGreaterThan(d.ridden, 10)
        let w = d.walked
        let bus = d.routes(to: 0).first { $0.way == .bus }!
        d.take(bus, to: 0)
        XCTAssertEqual(d.walked - w, bus.walked, accuracy: 0.001)
    }
    func testEverySpannerHasAWayOutWithAnEmptyBag() {
        for s in Trouble.all + [
            Trouble.clipboard, Trouble.steps, Trouble.works(episode: 5, walk: 0), Trouble.works(episode: 5, walk: 2),
            Trouble.works(episode: 6, walk: 1), Trouble.poo(table: 1, episode: 1)
        ] {
            XCTAssertTrue(s.choices.contains { $0.needs == nil }, s.id)
        }
    }
    func testStepFreeIsNeverGuessed() {
        let d = Day(episode: 1, home: "Radlett", seed: 1)
        XCTAssertEqual(d.routes(to: 0, liftKnown: false).first { $0.way == .under }!.stepFree, "unknown")
    }
    func testSavesSurviveDamage() throws {
        let dir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let s = Store(dir)
        var p = Profile()
        p.home = "Radlett"
        var d = Day(episode: 2, home: "Radlett", seed: 9)
        d.pack([.milk, .toy])
        d.pending = Trouble.steps
        d.phase = .street(1)
        p.today = d
        s.save(p)
        XCTAssertEqual(s.load(), p)
        s.save(p)
        try Data("rubbish".utf8).write(to: dir.appendingPathComponent("save.json"))
        XCTAssertEqual(s.load(), p)
    }
    func testWordsFollowTheHouseStyle() {
        let all =
            Trouble.all.flatMap { s in [s.title, s.text, s.hint] + s.choices.flatMap { [$0.label, $0.good, $0.bad] } }
            + Story.episodes.flatMap { [$0.blurb, $0.change, $0.finale] + $0.stops.map(\.done) }
        for t in all {
            XCTAssertFalse(
                t.contains("—") || t.contains("–") || t.range(of: ", [a-z]+, and ", options: .regularExpression) != nil, t)
        }
    }
}
