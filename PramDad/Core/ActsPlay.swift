import Foundation

// MARK: a pigeon

/// He does the coo, he does the flap, he does the walk. Dad does them back. She thinks it's the best thing that has ever happened.
public struct Pigeon: Act {
    let easy: Bool
    private var t: Float = 0, tune: [Int] = [], shown = 0, given = 0, mode = 0, clock: Float = 0, wrong = 0, laugh: Float = 0,
        doing = -1, end = Curtain(),
        dice: Dice, back: Float = 0
    // mode 0: the pigeon shows, 1: Dad's turn, 2: a moment to laugh, 3: the pigeon has turned its back
    private static let moves = ["Coo", "Flap", "Strut"]
    private var sorry = Lines([
        "He's turned his back. I've offended a pigeon.", "Wrong one! He's telling the others.",
        "Tough crowd. He's walked out on better."
    ])
    private var well = Lines([
        "She laughed! At me! At us!", "She's going to be sick. Good sick. Do it again.", "I've never been this good at anything."
    ])
    init(easy: Bool, seed: UInt64) {
        self.easy = easy
        dice = Dice(seed)
        grow()
    }
    private var goal: Int { easy ? 3 : 4 }
    private mutating func grow() {
        let n = tune.isEmpty ? 2 : 1
        for _ in 0..<n {
            var k = Int(dice.next() % 3)
            if k == tune.last { k = (k + 1) % 3 }
            tune.append(k)
        }
    }
    public var over: Bool { end.over }
    public var quality: Double { max(0.35, 1 - Double(wrong) * 0.13) }
    public var best: Move? { mode == 1 && clock > 0.35 && given < tune.count ? .tap(tune[given]) : nil }
    public var set: Backdrop {
        var b = Backdrop()
        b.ground = .pave
        b.pieces = [
            .init("terrace", 2, 0, -27), .init("park_bench", 2.9, 0, -3.0, way: 2.64), .init("street_lamp", -3.4, 0, -5),
            .init("litter_bin", 4.2, 0, -3.4)
        ]
        b.trees = [(1, -8, -14, 0.5), (0, 8.5, -13, 0.5)]
        return b
    }
    public var panel: Panel {
        var p = Panel(
            end.on
                ? "He's brought his friends."
                : mode == 1 ? "Your turn. Do what he did." : mode == 3 ? "He's hurt. Give him a second." : "Watch the pigeon.")
        p.buttons = mode == 1 && !end.on ? Pigeon.moves : []
        p.meter = Double(tune.count - 2) / Double(goal - 1) + (end.on ? 1 : 0)
        return p
    }
    public mutating func tap(_ i: Int) -> [Acts.Event] {
        guard mode == 1, !end.on, (0..<3).contains(i) else { return [] }
        let i = t > 45 ? tune[given] : i  // by now the pigeon is copying him
        doing = i
        clock = 0
        if i != tune[given] {
            wrong += 1
            mode = 3
            return [.play(.poor), .say("Dad", sorry.next())]
        }
        given += 1
        var out: [Acts.Event] = [.play(i == 0 ? .prr : .pop)]
        if given == tune.count {
            mode = 2
            laugh = 1
            out += [.play(.giggle)]
            if tune.count >= goal {
                end.start(5.2)
                out += [.play(.good), .say("Dad", "Fifteen of them! I think I'm in charge now.")]
            } else {
                out += [.say("Dad", well.next())]
            }
        }
        return out
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        t += dt
        clock += dt
        end.tick(dt)
        laugh = max(0, laugh - dt * 0.3)
        back += ((mode == 3 ? 1 : 0) - back) * min(1, dt * 7)
        if end.on { return [] }
        if mode == 1, t > 35, clock > 4 { return tap(tune[given]) }  // the pigeon is waiting, so Dad has a go by himself
        switch mode {
        case 0:
            let k = Int((clock - 0.7) / 0.85)
            if clock > 0.7, k != shown {
                shown = k
                if k < tune.count { return [.play(tune[k] == 0 ? .prr : .pop)] }
            }
            if k >= tune.count { (mode, clock, given, doing) = (1, 0, 0, -1) }
        case 1:
            if clock > 0.7 { doing = -1 }
            if clock > 7 { (mode, clock, shown) = (0, 0, -1) }  // he shows it again
        case 2:
            if clock > 2.4 {
                grow()
                (mode, clock, shown, doing) = (0, 0, -1, -1)
            }
        default:
            if clock > 1.9 { (mode, clock, shown, doing) = (0, 0, -1, -1) }
        }
        return []
    }
    private func bird(_ x: Float, _ z: Float, _ way: Float, _ k: Int, _ size: Float) -> Frame.Prop {
        let beat = sinf(t * 13)
        switch k {
        case 0: return Frame.Prop("pigeon", x, 0, z, way: way, tip: 0.30 + beat * 0.10, size: size * 1.08)
        case 1: return Frame.Prop(beat > 0 ? "pigeonup" : "pigeon", x, 0.10 + abs(beat) * 0.12, z, way: way, size: size)
        case 2:
            return Frame.Prop(
                "pigeon", x + sinf(t * 5) * 0.22, abs(beat) * 0.02, z, way: way + sinf(t * 5) * 0.8, tip: beat * 0.15, size: size)
        default: return Frame.Prop("pigeon", x, 0, z, way: way, size: size)
        }
    }
    public var frame: Frame {
        var f = Frame()
        f.pram = Frame.Pose(0.95, 0, -2.3, -0.4, "")
        f.props.append(Frame.Prop("bouncer", 0.366, 0, 0.12, way: -0.2))
        f.bea = Frame.Pose(0.36, 0.02, 0.15, -0.2, laugh > 0.1 || end.on ? "play" : "rest", tip: -0.42)
        f.mood = laugh > 0.1 || end.on ? "happy" : mode == 0 ? "amazed" : "calm"
        let d = ["bow", "flap", "bob"]
        let say = end.on ? Int(t * 0.8) % 3 : doing
        f.dad = Frame.Pose(-0.42, 0, -0.6, 0.05, say >= 0 ? d[say] : mode == 3 ? "oops" : "stand")
        let k = mode == 0 && clock > 0.7 && Int((clock - 0.7) / 0.85) < tune.count ? tune[Int((clock - 0.7) / 0.85)] : -1
        f.props.append(bird(-0.22, 1.05, end.on ? 0.3 : 0.55 + back * .pi, end.on ? say : k, 1.7))
        if end.on {
            for i in 0..<14 {
                let a = Float(i) * 0.448 + 0.2
                let r: Float = 1.3 + Float(i * 5 % 3) * 0.42
                f.props.append(
                    bird(-0.1 + cosf(a) * r * 0.72, 0.25 + sinf(a) * r, .pi * 0.5 - a + .pi, (i + Int(t * 1.6)) % 4, 1.4))
            }
        }
        f.eye = [0.1, 1.95, 4.5]
        f.aim = [0.05, 0.86, 0]
        f.lens = 44
        return f
    }
}

// MARK: hands and knees

/// A race on hands and knees. She stops for every daisy, and she still wins.
public struct Crawl: Act {
    let easy: Bool
    private var t: Float = 0, dad: Float = 0, bea: Float = 0.6, pace: Float = 0, hers: Float = 0, lastKnee = -1, wrong = 0,
        rest: Float = 0, nextStop = 2.4 as Float,
        stops = 0, end = Curtain(), said: Float = 2.5, wobble: Float = 0, dadGone: Float = 0
    private var chat = Lines([
        "I had knees when we set off.", "That's grass. That's grass. That's not grass.",
        "People are looking. Wave with your foot.", "Is this a race? She's not told me it's a race."
    ])
    static let far: Float = 13
    init(easy: Bool) { self.easy = easy }
    public var over: Bool { end.over }
    public var quality: Double { max(0.35, min(1, 1.18 - Double(t) / (easy ? 60 : 48) - Double(wrong) * 0.03)) }
    public var best: Move? { t - dadGone > 0.33 ? .tap(lastKnee == 0 ? 1 : 0) : nil }
    public var set: Backdrop {
        var b = Backdrop()
        b.trees = (0..<8).flatMap { i -> [(kind: Int, x: Float, z: Float, size: Float)] in
            let z = Float(i) * 3.6 - 13
            return [([1, 2][i % 2], -6.4 - Float(i % 3), z, 0.5), ([0, 1][i % 2], 6.6 + Float(i % 2), z + 1.4, 0.55)]
        }
        b.pieces = [
            .init("st_pauls", 40, -34, -360), .init("park_bench", 2.8, 0, 6.5, way: 1.84),
            .init("park_bench", -2.9, 0, 1.0, way: 4.54)
        ]
        return b
    }
    public var panel: Panel {
        var p = Panel(end.on ? "She won. The dog came second. You took part." : "Left knee, right knee. Keep up with her.")
        p.buttons = end.on ? [] : ["Left knee", "Right knee"]
        p.meter = Double(min(1, bea / Crawl.far))
        return p
    }
    public mutating func tap(_ i: Int) -> [Acts.Event] {
        guard !end.on else { return [] }
        dadGone = t
        if i == lastKnee {
            wrong += 1
            wobble = 1
            pace *= 0.4
            return wrong % 2 == 1 ? [.play(.poor), .say("Dad", "Same knee! That's just kneeling.")] : [.play(.poor)]
        }
        lastKnee = i
        pace = min(1.75, pace + 0.62)
        return [.play(.step)]
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        var out: [Acts.Event] = []
        t += dt
        said -= dt
        wobble = max(0, wobble - dt * 2)
        end.tick(dt)
        pace = max(0, pace - dt * 0.95)
        guard !end.on else {
            pace = max(0, pace - dt * 2)
            dad = min(Crawl.far - 0.35, dad + dt * 0.8)
            return out
        }
        if rest > 0 {  // a daisy. He can catch up, but never quite get past
            rest -= dt
            hers = 0
            if bea - dad < 0.55 { rest = min(rest, 0.3) }
        } else {
            let lead = bea - dad
            hers += ((lead > 2.4 ? 0.35 : lead > 1.2 ? 0.85 : 1.6) - hers) * min(1, dt * 4)
            bea += hers * dt
            if bea > nextStop, bea < Crawl.far - 1.5 {
                nextStop += 2.8
                stops += 1
                rest = 1.7
                out += [
                    .play(.coo),
                    .say(
                        "baby",
                        ["(finds a daisy)", "(shows it the other daisy)", "(eats neither. Just.)", "(waves at a dog)"][
                            (stops - 1) % 4])
                ]
                said = 2.4
            }
        }
        dad = min(bea - 0.3, dad + pace * dt)
        if said < 0 {
            said = 5
            out.append(.say("Dad", chat.next()))
        }
        if bea >= Crawl.far || t > 55 {
            bea = min(bea, Crawl.far)
            end.start(4.4)
            out += [.play(.good), .play(.giggle), .say("Dad", "She won. By a whole head. It's quite a big head.")]
        }
        return out
    }
    public var frame: Frame {
        var f = Frame()
        let z0: Float = -5
        f.dad = Frame.Pose(-0.36 + sinf(wobble * 12) * wobble * 0.06, 0, z0 + dad, wobble * 0.15, "crawl")
        f.dad.speed = end.on && dad >= Crawl.far - 0.36 ? 0 : max(0, pace)
        f.bea = Frame.Pose(0.30, 0, z0 + bea, 0, rest > 0 || end.on ? "floor" : "crawl")
        f.bea.speed = hers
        f.mood = "happy"
        f.gaze = rest > 0 ? -0.7 * sinf(min(1, rest) * 1.5) : 0
        for i in 0..<9 {
            let z = z0 + 2.4 + Float(i / 2) * 2.8 + (i % 2 == 0 ? 0.5 : 0.75)
            f.props.append(Frame.Prop("daisy", 0.30 + (i % 2 == 0 ? 0.34 : 0.55) * (i % 4 < 2 ? 1 : -0.6), 0, z, size: 1.9))
        }
        if stops >= 4 {  // and now there are three of them in it
            let z = z0 + (end.on ? bea - 0.30 : min(dad, bea) - 0.55)
            let up = end.on ? 0 : abs(sinf(t * 8)) * 0.03
            f.props.append(Frame.Prop("*corgi", 0.04, up, z, way: .pi, size: 1.05))
        }
        if end.on { f.props.append(Frame.Prop("daisy", 0.26, 0.24, z0 + bea + 0.34, size: 1.7)) }
        f.props.append(Frame.Prop("rug", 0, 0, z0 + Crawl.far + 0.3))
        let see = z0 + (dad + bea) / 2
        f.eye = [0.35, 1.0, see + 3.9]
        f.aim = [0, 0.42, see]
        f.lens = 44
        f.folk = [(3, Frame.Pose(2.8, 0, 6.6, -1.3, "sit")), (12, Frame.Pose(-2.9, 0, 1.1, 1.4, "sit"))]
        return f
    }
}

// MARK: a party

/// A birthday picnic. Five guests, one cake, and nobody waits to be asked. Four of them are pigeons.
public struct Party: Act {
    let easy: Bool
    private var t: Float = 0, asking: [Float] = [0, 0, 0, 0, 0], ate: [Float] = [0, 0, 0, 0, 0], next: Float = 1.2, served = 0,
        helped = 0, asked = 0, end = Curtain(),
        dice: Dice, said: Float = 1
    private var thanks = Lines([
        "There you go, madam. Mind the hat.", "One for you. You had one. You had one! Fine.",
        "He's put it in his hat. That's a smart pigeon.", "Best guest so far. He's brought nothing, but still."
    ])
    private var gone = Lines([
        "He's helped himself! He's got the candle!", "That was Grandma's slice!", "He didn't even say happy birthday."
    ])
    static let seats: [(x: Float, z: Float)] = [(0.14, -0.22), (-0.60, 0.22), (-0.42, 0.72), (0.42, 0.72), (0.62, 0.22)]
    init(easy: Bool, seed: UInt64) {
        self.easy = easy
        dice = Dice(seed)
    }
    private var total: Int { easy ? 8 : 11 }
    private var patience: Float { easy ? 3.4 : 2.5 }
    public var over: Bool { end.over }
    public var quality: Double { min(1, Double(served) / Double(total) * 1.1) }
    public var best: Move? { asking.indices.filter { asking[$0] > 0.35 }.max { asking[$0] < asking[$1] }.map { .tap($0) } }
    public var set: Backdrop {
        var b = Backdrop()
        b.trees = Acts.park(-9)
        b.pieces = [.init("park_bench", 3.0, 0, -2.6, way: 2.64)]
        return b
    }
    public var panel: Panel {
        var p = Panel(end.on ? "Happy nearly birthday to you" : "Tap whoever's asking, before they help themselves.")
        p.meter = Double(min(1, Float(served + helped) / Float(total)))
        p.asking = Set(asking.indices.filter { asking[$0] > 0 })
        if !end.on { p.targets = Party.seats.enumerated().map { [$1.x, $0 == 0 ? 0.55 : 0.38, $1.z] } }
        return p
    }
    public mutating func tap(_ i: Int) -> [Acts.Event] {
        guard !end.on, asking.indices.contains(i), asking[i] > 0 else { return [] }
        asking[i] = 0
        ate[i] = 1.6
        served += 1
        var out: [Acts.Event] = [.play(.pop)]
        if i == 0 {
            out.append(.play(.giggle))
        } else if said < 0 {
            said = 3
            out.append(.say("Dad", thanks.next()))
        }
        return out + finish()
    }
    private mutating func finish() -> [Acts.Event] {
        guard served + helped >= total, !end.on else { return [] }
        end.start(5.4)
        asking = asking.map { _ in 0 }
        return [.play(.good), .say("Dad", "Nearly one! I'm not crying. It's banana. It's in my eye.")]
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        var out: [Acts.Event] = []
        t += dt
        said -= dt
        next -= dt
        end.tick(dt)
        for i in ate.indices { ate[i] = max(0, ate[i] - dt) }
        guard !end.on else { return out }
        let waiting = asking.filter { $0 > 0 }.count
        if next < 0, asked < total, waiting < 3 {
            let free = asking.indices.filter { asking[$0] == 0 && ate[$0] == 0 }
            if !free.isEmpty {
                asking[asked % 4 == 0 && free.contains(0) ? 0 : dice.pick(free)] = 0.01
                asked += 1
                out.append(.play(.prr))
            }
            next = easy ? 1.35 : 0.95
        }
        for i in asking.indices where asking[i] > 0 {
            asking[i] += dt
            if asking[i] > patience {
                asking[i] = 0
                ate[i] = 1.6
                helped += 1
                out.append(.play(.poor))
                if said < 0 {
                    said = 3
                    out.append(i == 0 ? .say("baby", "(takes the slice in your hand)") : .say("Dad", gone.next()))
                }
                out += finish()
            }
        }
        return out
    }
    public var frame: Frame {
        var f = Frame()
        f.bea = Frame.Pose(0.14, 0.02, -0.22, 0, "floor")
        f.mood = end.on || ate[0] > 0 ? "happy" : asking[0] > patience * 0.6 ? "crying" : asking[0] > 0 ? "amazed" : "happy"
        f.dad = Frame.Pose(-0.44, 0, -0.80, 0.30, end.on ? "floor" : "floor")
        f.pram = Frame.Pose(1.0, 0, -1.7, -0.5, "")
        f.props = [
            Frame.Prop("rug", 0, 0, 0.1), Frame.Prop("cake", 0, 0.015, 0.42, size: max(0.55, 1 - Float(served + helped) * 0.03))
        ]
        f.props.append(Frame.Prop("party", 0, 0, 0, roll: 0.12, size: 1.2, on: .crown))
        f.props.append(Frame.Prop("party", 0, 0, 0, roll: -0.16, size: 1.5, on: .dad))
        for i in 1..<5 {
            let s = Party.seats[i]
            let want = asking[i]
            let hop = end.on ? abs(sinf(t * 6 + Float(i))) * 0.12 : want > patience * 0.6 ? abs(sinf(t * 14)) * 0.06 : 0
            let way = atan2f(-s.x, 0.35 - s.z) + (end.on ? 0 : ate[i] > 0 ? 0.4 : 0)
            let steal = ate[i] > 0 ? 0.30 : 0
            f.props.append(
                Frame.Prop(hop > 0.05 ? "pigeonup" : "pigeon", s.x, hop + 0.012, s.z, way: way, tip: Float(steal), size: 1.25))
            f.props.append(
                Frame.Prop("party", s.x + sinf(way) * 0.125, hop + 0.36 - Float(steal) * 0.12, s.z + cosf(way) * 0.125, size: 0.8)
            )
            if ate[i] > 0 {
                f.props.append(Frame.Prop("slice", s.x + sinf(way) * 0.30, 0.02, s.z + cosf(way) * 0.30, way: way, size: 1.2))
            }
        }
        for i in asking.indices where asking[i] > 0 {
            let s = Party.seats[i]
            let k = min(1, asking[i] * 5)
            f.props.append(
                Frame.Prop(
                    "want", s.x, i == 0 ? 0.74 : 0.52, s.z, roll: asking[i] > patience * 0.6 ? sinf(t * 22) * 0.18 : 0,
                    size: k * 1.25))
        }
        if ate[0] > 0 { f.props.append(Frame.Prop("slice", 0.14, 0.26, 0.02, size: 1.1)) }
        if end.on { f.props += Acts.confetti(t, [0, 1.6, 0]) }
        f.eye = [0.1, 1.75, 3.45]
        f.aim = [0.02, 0.46, 0]
        f.lens = 44
        return f
    }
}

extension Acts {
    /// Falls slowly, for ever.
    static func confetti(_ t: Float, _ c: SIMD3<Float>, n: Int = 26) -> [Frame.Prop] {
        (0..<n).map { i in
            let a = Float(i) * 2.4
            let r = 0.3 + Float(i * 7 % 10) * 0.13
            let fall = (t * 0.32 + Float(i) * 0.137).truncatingRemainder(dividingBy: 1)
            return Frame.Prop(
                ["red", "yellow", "blue", "teal"][i % 4], c.x + cosf(a) * r, c.y + 0.7 - fall * 1.9, c.z + sinf(a) * r * 0.7,
                way: a + t * 2, tip: t * 3 + a, size: 1)
        }
    }
}

// MARK: small feet

/// Across the piazza at her speed. Hold to walk. Let go whenever she finds something. She will always find something.
public struct Amble: Act {
    let easy: Bool
    private var t: Float = 0, at: Float = 0, stopped = -1, rest: Float = 0, tug: Float = 0, sat: Float = 0, sits = 0,
        found: [Int] = [], end = Curtain(), said: Float = 2, going: Float = 0,
        idle: Float = 0
    static let things: [(name: String, z: Float, hers: String, his: String)] = [
        ("drain", 1.5, "Hole!", "It's a drain. It's a very good drain. Hello, drain."),
        ("leaf", 3.1, "Leaf. More leaf.", "Lovely leaf. In my pocket? Of course in my pocket."),
        ("stick", 4.9, "Stick! Daddy hold.", "I'm holding it. I'll hold it till I'm eighty."),
        ("snail", 6.6, "Hello. Hello. Hello.", "He's shy. He's overtaken us twice."),
        ("post", 8.4, "Big man!", "Not a man. A bollard. Say sorry to the bollard.")
    ]
    static let far: Float = 10
    init(easy: Bool) { self.easy = easy }
    public var over: Bool { end.over }
    public var quality: Double { max(0.35, 1 - Double(sits) * 0.18) }
    public var best: Move? { .hold(rest <= 0 && sat <= 0) }
    public var set: Backdrop {
        var b = Backdrop()
        b.ground = .stone
        b.pieces = [
            .init("royal_opera_house", 0, 0, -66), .init("cafe_set", -3.6, 0, 1.0, way: 0.4),
            .init("cafe_set", 3.7, 0, 4.4, way: 1.2), .init("street_lamp", -4.4, 0, 6.5), .init("street_lamp", 4.6, 0, -1.5)
        ]
        return b
    }
    public var panel: Panel {
        var p = Panel(
            end.on
                ? "Ten metres. Nineteen minutes."
                : sat > 0
                    ? "She's sat down. It's a protest. Wait."
                    : rest > 0 ? "She's found something. Let go, and wait." : "Hold to walk, at her speed.")
        p.hold = end.on ? nil : rest > 0 || sat > 0 ? "Wait for her" : "Hold her hand"
        p.meter = Double(min(1, at / Amble.far))
        return p
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        var out: [Acts.Event] = []
        t += dt
        said -= dt
        end.tick(dt)
        guard !end.on else {
            going = max(0, going - dt * 3)
            return out
        }
        if sat > 0 {
            sat -= dt
            going = 0
            return out
        }
        if rest > 0 {
            rest -= dt
            going = 0
            tug = hand.down ? tug + dt : max(0, tug - dt * 2)
            if tug > (easy ? 1.5 : 0.9) {
                tug = 0
                sat = 2.4
                sits += 1
                rest = max(rest, 0.6)
                return [
                    .play(.cry),
                    .say(
                        "Dad",
                        [
                            "All right. We live here now.", "She's sitting. I respect it. I'm nearly joining her.",
                            "My mistake. The leaf wasn't finished."
                        ][(sits - 1) % 3])
                ]
            }
            if rest <= 0 { out += [.play(.pop), .say("Dad", Amble.things[stopped].his)] }
            return out
        }
        tug = 0
        idle = hand.down ? 0 : idle + dt
        // nobody is ever stuck: after a while she sets off by herself
        going += ((hand.down || idle > 8 ? 0.95 : 0) - going) * min(1, dt * 6)
        at += going * dt
        if stopped + 1 < Amble.things.count, at > Amble.things[stopped + 1].z - 0.55 {
            stopped += 1
            found.append(stopped)
            rest = 2.3
            out += [.play(.giggle), .say("baby", Amble.things[stopped].hers)]
        }
        if at >= Amble.far {
            end.start(4.2)
            out += [.play(.good), .say("Dad", "We made it! Three snails and a bin lorry overtook us.")]
        }
        return out
    }
    public var frame: Frame {
        var f = Frame()
        let z = at - 3
        let down = sat > 0
        f.bea = Frame.Pose(0.30, 0, z, 0, down ? "sulk" : rest > 0 ? (stopped == 2 ? "point" : "stand") : end.on ? "hop" : "hold")
        f.bea.speed = going
        f.mood = down ? "sad" : rest > 0 ? "amazed" : "happy"
        f.gaze = rest > 0 && !down ? 0.5 : 0
        f.dad = Frame.Pose(
            -0.22, 0, z + (down ? 0.1 : 0), down || rest > 0 ? 0.45 : 0,
            down || rest > 0 ? "lend" : end.on ? "cheer" : going > 0.12 ? "stroll" : "lend")
        f.dad.speed = going
        for (i, g) in Amble.things.enumerated() {
            let kept = i < stopped || i == stopped && rest <= 0 && sat <= 0
            if kept, i == 1 || i == 2 { continue }  // he's got it
            f.props.append(
                Frame.Prop(g.name, i == 4 ? 0.95 : 0.56, 0, g.z - 3 + 0.12, way: Float(i), size: i == 4 ? 1 : i == 3 ? 1.9 : 1.35)
            )
        }
        if stopped > 1 || stopped == 1 && rest <= 0 {
            f.props.append(Frame.Prop("leaf", -0.36, 1.16, z + 0.16, tip: 1.3, size: 1.1))
        }
        if stopped > 2 || stopped == 2 && rest <= 0 {
            f.props.append(Frame.Prop("stick", -0.46, 0.92, z + 0.12, roll: 0.5, size: 1.25))
        }
        f.folk = [
            (5, Frame.Pose(-3.6, 0, 0.2, 0.7, "idle")), (11, Frame.Pose(3.2, 0, 2.2, -1.1, "idle")),
            (8, Frame.Pose(-2.2, 0, 8.4, 2.4, "idle"))
        ]
        f.eye = [0.75, 1.25, z + 4.1]
        f.aim = [0.04, 0.84, z]
        f.lens = 44
        return f
    }
}
