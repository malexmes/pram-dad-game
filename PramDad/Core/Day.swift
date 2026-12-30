import Foundation

public enum Phase: Codable, Equatable {
    case bag, trainOut
    case hop(Int)
    case stride(Int)
    case street(Int)
    case job(Int)
    case extra, trainHome, done
}

public struct Departure: Codable, Equatable { public let wait: Int, late: Int, carriages: Int, roomy: Bool }

public struct Tally: Codable, Equatable {
    public var feeds = 0, changes = 0, naps = 0, coffees = 0, sights = 0, stops = 0, kindness = 0, stepFree = 0, spanners = 0,
        bumps = 0, calm = true
    public var qualities: [Double] = []
}

/// One day out, from the front door to the bath. It holds everything that is saved, and no drawing.
public struct Day: Codable, Equatable {
    public let episode: Int
    public let home: String
    public let gentle: Bool
    public var dice: Dice
    public var phase: Phase = .bag
    public var clock: Double  // minutes after midnight
    public var needs: [Need: Double] = Dictionary(uniqueKeysWithValues: Need.allCases.map { ($0, 88) })
    public var energy = 78.0, morale = 80.0, wired = 0.0
    public var walked = 0.0, ridden = 0.0  // km, always kept apart
    public var bag: [Item: Int] = [:]
    public var weather: Weather
    public var tally = Tally()
    public var stains: [String] = []
    public var asleep = false
    public var used: [String] = []
    public var pooDone = false
    public let pooStreet: Int
    public var pending: Spanner?
    public var last = ""  // the last thing that happened, for the caption
    public var x: Double?, z: Double?  // where Dad stands in the street
    public var met = false  // the trouble in this street has already happened
    public var arrival: String  // where the player chose to get off
    public var missed = 0  // trains
    public var help: Double  // kindness from Gran after a hard day
    private var stopped: Bool?  // older saves do not have it
    /// The walking race happens once a day, in a street without Nearly Nigel. On her first day out that is the last one.
    public var raceStreet: Int { episode == 1 ? 2 : (pooStreet + 1) % 3 }
    /// Nobody asks for anything on the way to her first feed.
    public func clipboards(_ n: Int) -> Bool { episode > 1 || n > 0 }
    /// Dad has already talked to the charity fundraisers today.
    public var chatted: Bool {
        get { stopped ?? false }
        set { stopped = newValue }
    }

    public init(episode: Int, home: String, seed: UInt64, gentle: Bool = false, help: Double = 0) {
        self.episode = episode
        self.home = home
        self.gentle = gentle
        self.help = help
        arrival = Railway.arrival(Story.episode(episode), from: home)
        var d = Dice(seed &+ UInt64(episode) &* 7919)
        let e = Story.episode(episode)
        weather = d.pick(e.weather)
        pooStreet = Int(d.next() % 3)
        clock = Double(e.start)
        dice = d
    }
    public var story: Episode { Story.episode(episode) }
    public var minutesLeft: Int { story.bath - Int(clock) }
    public var time: String {
        let t = max(0, Int(clock))
        return String(format: "%02d:%02d", t / 60 % 24, t % 60)
    }

    // MARK: the baby

    /// 0 is an angel, 100 is an opera.
    public var fuss: Double {
        let v = Need.allCases.map { needs[$0, default: 50] }
        let low = v.min() ?? 50
        let mean = v.reduce(0, +) / Double(v.count)
        return clamp(100 - (low * 0.6 + mean * 0.4))
    }
    public var worst: Need { Need.allCases.min { needs[$0, default: 50] < needs[$1, default: 50] } ?? .fun }
    public var crying: Bool { needs[worst, default: 50] < 22 && !asleep }
    public mutating func add(_ gain: [Need: Double], times k: Double = 1) {
        for (n, v) in gain { needs[n] = clamp(needs[n, default: 50] + v * k) }
    }

    public mutating func pass(_ minutes: Double, moving: Bool = false) {
        guard minutes > 0 else { return }
        clock += minutes
        let ease = gentle ? 0.8 : 1.4
        for (n, v) in story.decay {
            var k = v
            if asleep { k *= n == .rest ? -3.2 : 0.45 }
            if n == .warmth { k += weather.chill }
            if moving && n == .fun { k *= 0.35 }
            if moving && n == .rest && episode <= 3 { k *= 0.5 }
            needs[n] = clamp(needs[n, default: 50] - k * minutes * ease)
        }
        if asleep && needs[.rest, default: 50] > 97 { asleep = false }
        if !asleep && moving && needs[.rest, default: 50] < 34 && needs[.food, default: 50] > 30
            && needs[.cleanliness, default: 50] > 30 && episode < 6
        {
            asleep = true
            tally.naps += 1
            last = "And... she's asleep. You now live here, on this spot."
        }
        energy = clamp(energy - minutes * (moving ? 0.17 : 0.07) * ease)
        wired = max(0, wired - minutes)
        if crying {
            morale = clamp(morale - minutes * 0.12 * ease)
            tally.calm = false
        }
    }

    // MARK: getting going

    public mutating func pack(_ items: [Item]) {
        for i in items { bag[i] = [.nappies: 5, .wipes: 6, .milk: 4, .snack: 4][i] ?? 1 }
        pass(12)
        phase = .trainOut
    }
    public func has(_ i: Item?) -> Bool { i.map { bag[$0, default: 0] > 0 } ?? true }
    public mutating func use(_ i: Item) { if bag[i, default: 0] > 0 { bag[i, default: 1] -= 1 } }

    /// Home to the station on foot, then the train. The minutes are simulated.
    public mutating func train(home back: Bool, on choice: Departure? = nil) -> Int {
        let wait = choice?.wait ?? (4 + Int(dice.next() % 9))
        let ride = Railway.ride(from: home, to: arrival)
        walk(0.8)
        pass(Double(wait + ride))
        ridden += Double(ride) * 0.8
        if let c = choice { add(c.roomy ? [.comfort: 6, .rest: 8] : [.comfort: -10, .fun: 6]) }
        if back {
            phase = .trainHome
        } else {
            pending = dice.chance(0.65) ? draw(.train) : nil
            phase = .hop(0)
        }
        return wait + ride
    }

    /// The departure board. The trains are simulated and the board says so.
    public func departures() -> [Departure] {
        var d = dice
        let first = 3 + Int(d.next() % 4)
        let late = d.chance(0.3) ? 3 + Int(d.next() % 5) : 0
        return [
            Departure(wait: first + late, late: late, carriages: 8, roomy: false),
            Departure(wait: first + late + 7 + Int(d.next() % 3), late: 0, carriages: 12, roomy: true)
        ]
    }

    /// The doors closed. There is always another one, and it is always emptier.
    public mutating func miss() {
        missed += 1
        pass(9)
        morale = clamp(morale - 3)
        add([.fun: 5])
        last = "We let that one go. You both waved. There's another in nine minutes, and it has more room."
    }

    // MARK: walking

    public static let pace = 13.0  // minutes for a kilometre with a pram
    public mutating func walk(_ km: Double, slow: Double = 1) {
        walked += km
        pass(km * Day.pace * weather.pace * (energy < 25 ? 1.12 : 1) * slow, moving: true)
    }
    /// In the street the metres are real and the clock runs a little faster than walking alone, because everything takes longer with a baby.
    public mutating func street(metres: Double, seconds: Double) {
        walked += metres / 1000
        pass(seconds / 9, moving: metres > 0.02)
    }

    public func routes(to n: Int, stepsOnLine: Int = 0, liftKnown: Bool = false, stairs: String? = nil) -> [Route] {
        let far = n == 0 && arrival != Railway.arrival(story, from: home) ? 0.8 : 0.0  // got off somewhere else
        let km = story.stops[n].km + far
        let straight = km * 0.62
        func w(_ way: Way, _ k: Double, _ slow: Double, _ steps: Int, _ sf: String, _ note: String) -> Route {
            Route(
                way: way, walked: km * k, ridden: 0, minutes: Int((km * k * Day.pace * slow * weather.pace).rounded()),
                steps: steps, stepFree: sf, note: note)
        }
        return [
            w(
                .fastest, 0.82, 0.96, max(stepsOnLine, 14), stepsOnLine > 0 ? "no" : "unknown",
                stepsOnLine > 0
                    ? "\(stepsOnLine) steps on our map along this line."
                    : "The shortest, with no steps on our map. Suspiciously good."),
            w(.stepFree, 1.0, 1.0, 0, "yes", "Avoids every step on our map. A little longer and much easier."),
            w(.smooth, 1.12, 1.0, 0, "unknown", "Dad thinks it's quieter. Good for sleep."),
            w(.facilities, 1.06, 1.02, 0, "unknown", "Goes past a changing table. This is what romance looks like now."),
            Route(
                way: .bus, walked: 0.3, ridden: straight, minutes: Int(8 + straight * 9), steps: 0, stepFree: "yes",
                note: "There's a space for buggies. Brake on, facing backwards. She likes to see where she's been."),
            Route(
                way: .under, walked: 0.4, ridden: straight, minutes: Int(9 + straight * 4), steps: liftKnown ? 0 : 38,
                stepFree: liftKnown ? "yes" : stairs != nil ? "no" : "unknown",
                note: liftKnown
                    ? "Step-free at both ends, says the map."
                    : stairs.map { "Stairs at \($0). Somebody will gladly help, if he asks." }
                        ?? "No lift on our map, so there may be stairs.")
        ]
    }

    public mutating func take(_ r: Route, to n: Int) {
        if r.way.walks {
            walk(r.walked, slow: Double(r.minutes) / max(1, r.walked * Day.pace * weather.pace))
        } else {
            walk(r.walked)
            pass(Double(r.minutes) - r.walked * Day.pace)
            ridden += r.ridden
        }
        switch r.way {
        case .smooth: add([.rest: 16, .comfort: 10])
        case .facilities:
            if needs[.cleanliness, default: 50] < 78 && has(.nappies) {
                use(.nappies)
                add([.cleanliness: 40])
                tally.changes += 1
                pass(5)
                last =
                    "Found the changing table. One hand on her, one on the wipes, one on the bag. You counted again. Still two hands."
            }
        case .stepFree:
            tally.stepFree += 1
            add([.comfort: 6])
        case .bus: add([.fun: 12])
        case .under: add([.fun: 6, .comfort: -6])
        case .fastest: break
        }
        if r.steps > 0 && r.stepFree != "yes" {
            pending = Trouble.steps
        } else if r.way.walks && dice.chance(0.45) {
            pending = draw(.walk)
        } else {
            pending = nil
        }
        phase = .stride(n)
    }
    public mutating func reachStreet(_ n: Int) {
        phase = .street(n)
        x = nil
        z = nil
        met = false
    }

    // MARK: spanners in the works

    mutating func draw(_ place: Spanner.Place) -> Spanner? {
        let fresh = Trouble.pool(place, episode: episode).filter { !used.contains($0.id) }
        guard !fresh.isEmpty else { return nil }
        let s = dice.pick(fresh)
        used.append(s.id)
        return s
    }
    /// Called part of the way along each street. One street in three has the big one.
    public mutating func streetTrouble(_ n: Int, table: Int) -> Spanner? {
        met = true
        if n == pooStreet && !pooDone {
            pooDone = true
            asleep = false
            return Trouble.poo(table: table, episode: episode)
        }
        if n > 0, let s = Trouble.star(episode), !used.contains(s.id) {
            used.append(s.id)
            return s
        }
        return draw(.street)
    }
    public mutating func hit(_ s: Spanner) {
        pending = s
        asleep = false
        add(s.hurt.mapValues { -$0 }, times: gentle ? 0.6 : 1)
        tally.spanners += 1
    }

    /// The end of a spanner. `quality` is how the little game went, 0 to 1. It always ends, one way or another.
    public mutating func settle(_ s: Spanner, _ c: Choice, quality q: Double) -> String {
        pending = nil
        let k = 0.45 + 0.55 * q
        pass(Double(c.minutes) * (c.game == nil ? 1 : 1.5 - 0.6 * q))
        add(c.gain.filter { $0.value > 0 }, times: c.game == nil ? 1 : k)
        add(c.gain.filter { $0.value < 0 })
        morale = clamp(morale + (q > 0.4 ? c.mood : -3))
        if let i = c.needs, i == .nappies || i == .wipes || i == .snack { use(i) }
        if c.game != nil { tally.qualities.append(q) }
        if s.id == "poo" {
            tally.changes += 1
            if c.id != "parent" { use(.nappies) }
            stains.append(has(.spareClothes) ? "scarf" : "shirt")
            if has(.spareClothes) {
                use(.spareClothes)
                add([.comfort: 8])
            } else {
                add([.warmth: -10])
            }
        }
        if s.id == "coffee" { stains.append("coffee") }
        var line = q > 0.55 || c.game == nil ? c.good : c.bad
        if c.id == "ask" { line = dice.pick(Trouble.strangers) }
        if c.kind { tally.kindness += 1 }
        if s.id == "steps" || s.id == "works", c.id == "round" { tally.stepFree += 1 }
        last = line
        return line
    }

    // MARK: looking after the baby

    public func can(_ c: Care) -> String? {
        switch c {
        case .feed: has(.milk) || has(.snack) ? nil : "We're out of food. Let's find a cafe."
        case .change: has(.nappies) ? nil : "We're out of nappies. Another parent will help."
        default: nil
        }
    }
    /// `seated` is true next to a bench or a cafe, or at the end of a street section. Feeding in the middle of a pavement works, but nobody enjoys it.
    public mutating func care(_ c: Care, quality q: Double, seated: Bool) -> String {
        let k = 0.45 + 0.55 * q
        let w = needs[worst, default: 50]
        let was = worst
        switch c {
        case .feed:
            if has(.milk) { use(.milk) } else { use(.snack) }
            pass(14)
            add([.food: 62, .comfort: 8], times: k * (seated ? 1 : 0.8))
            tally.feeds += 1
            if q < 0.5 { stains.append("milk") }
        case .change:
            use(.nappies)
            use(.wipes)
            pass(seated ? 7 : 10)
            add([.cleanliness: 70, .comfort: 10], times: k)
            tally.changes += 1
        case .rock:
            pass(8)
            add([.rest: 34, .comfort: 8], times: k)
            if q > 0.6 && needs[.rest, default: 50] < 90 && episode < 6 {
                asleep = true
                tally.naps += 1
            }
        case .play:
            pass(5)
            add([.fun: 46, .happiness: 26], times: k)
            asleep = false
        case .layers:
            pass(2)
            add([.warmth: has(.blanket) ? 60 : 38])
        }
        if c.game != nil { tally.qualities.append(q) }
        let map: [Need: Care] = [
            .food: .feed, .cleanliness: .change, .rest: .rock, .fun: .play, .happiness: .play, .warmth: .layers, .comfort: .rock
        ]
        if map[was] == c {
            morale = clamp(morale + 4)
            add([.happiness: w < 40 ? 16 : 5])
            last =
                w < 40
                ? "That was it! You read her mind. It mostly said \"milk\"." : "Good call! It's almost as if you two have met."
        } else {
            last =
                w < 30
                ? "She enjoyed that. It wasn't the problem, but she enjoyed it."
                : "Lovely. She'd like it again. And again. And again."
        }
        return last
    }
    public mutating func coffee(_ i: Int) -> String {
        let o = Words.orders[i]
        pass(Double(o.minutes))
        energy = clamp(energy + o.energy)
        morale = clamp(morale + 12)
        wired = 60
        tally.coffees += 1
        if !has(.milk) && !has(.snack) { bag[.snack] = 2 }
        if has(.coffeeCup) { morale = clamp(morale + 3) }
        add([.warmth: 14])
        return o.line
    }
    public mutating func sight() {
        tally.sights += 1
        add([.fun: 9, .happiness: 5])
        morale = clamp(morale + 1)
    }
    /// A bit of speed. She loves it, and Dad will feel it tomorrow.
    public mutating func whee() {
        add([.fun: 5, .happiness: 4])
        energy = clamp(energy - 1.2)
    }
    public mutating func bump() {
        tally.bumps += 1
        add([.comfort: -1.5])
    }

    public mutating func job(_ n: Int, quality q: Double) -> String {
        let s = story.stops[n]
        if let c = s.care {
            _ = care(c, quality: q, seated: true)
        } else {
            pass(8)
            add([.fun: 20, .happiness: 16], times: 0.45 + 0.55 * q)
            tally.qualities.append(q)
        }
        tally.stops += 1
        phase = n < 2 ? .hop(n + 1) : .extra
        last = s.done
        return s.done
    }
    /// A last lap of the park for those who still owe some kilometres.
    public mutating func lap(_ km: Double) {
        walk(km)
        if energy < 20 { morale = clamp(morale - 4) }
    }
    public mutating func finish() -> Result {
        phase = .done
        return Result(self)
    }
}
