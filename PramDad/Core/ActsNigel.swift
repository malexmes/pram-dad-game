import Foundation

/// Nearly Nigel, face to face. He goes for the phone. He gets something else.
public struct Lunge: Act {
    let months: Double, baker: Bool, easy: Bool
    private var t: Float = 0, clock: Float = 0, round = 0, up: Float = 0, missed = 0, took: Float = -1, late = false,
        end = Curtain()
    init(_ months: Double, baker: Bool, easy: Bool) { (self.months, self.baker, self.easy) = (months, baker, easy) }
    static let seed = 100  // he is always himself
    private var wind: Float { easy ? 1.5 : 1.1 }  // how long he leans before he goes
    private var leaning: Bool { took < 0 && clock > 1 && clock < 1 + wind }
    private var prizes: [String] { baker ? ["ricecake", "sock", "bun"] : ["dummy", "banana", "sock"] }
    private var cries: [String] {
        baker
            ? ["Got it! It's a rice cake.", "Got it! It's a sock. It's a nice sock.", "Got it! That's my own bun."]
            : ["Got it! It's a dummy.", "Got it! It's a banana. I've got one at home.", "Got it! It's a... it's a sock. Again."]
    }
    public var over: Bool { end.over }
    public var quality: Double { max(0.35, 1 - Double(missed) * 0.2) }
    public var best: Move? { leaning && clock > 1.35 && up <= 0 ? .tap(0) : nil }
    public var set: Backdrop { Acts.street(baker ? 1 : 0) }
    public var panel: Panel {
        var p = Panel(
            end.on
                ? (baker ? "He's still got it. He's still never got it." : "You've shaken hands. It seemed polite.")
                : leaning ? "He's going for it! Up!" : "He's looking at your phone. Wait for it.")
        p.buttons = end.on ? [] : ["Hold it up high"]
        p.meter = Double(round) / 3
        return p
    }
    public mutating func tap(_ i: Int) -> [Acts.Event] {
        guard !end.on, up <= 0, took < 0 else { return [] }
        up = 1.3
        guard leaning else {
            missed += 1
            return [.play(.poor), .say("Nearly Nigel", "I hadn't started yet.")]
        }
        return []
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        t += dt
        up = max(0, up - dt)
        let was = end.left ?? 99
        end.tick(dt)
        if let l = end.left {
            if was > 3.2, l <= 3.2 {
                return [
                    .say(
                        "Dad", baker ? "You've never had it, mate. Lovely bun, though." : "That's my thumb. Pleased to meet you.")
                ]
            }
            return []
        }
        if took >= 0 {
            took += dt
            guard took > 2.1 else { return [] }
            (took, clock, late) = (-1, 0, false)
            round += 1
            guard round == 3 else { return [] }
            end.start(6.2)
            return [
                .play(.fanfare), .play(.giggle),
                .say(
                    "Nearly Nigel",
                    baker ? "One last go. Ready? ...No. I've still got it." : "Got it! It's warm. It's holding my hand.")
            ]
        }
        clock += dt
        guard clock >= 1 + wind else { return [] }
        took = 0
        late = up <= 0
        if late { missed += 1 }
        return [
            .play(.honk), .play(.giggle),
            .say("Nearly Nigel", late ? "Got it! That's my own scarf. I've got my own scarf." : cries[round])
        ]
    }
    public var frame: Frame {
        var f = Frame()
        let high = up > 0
        f.dad = Frame.Pose(-0.50, 0, -0.30, 0.55, end.on ? (baker ? "bow" : "lend") : high ? "cheer" : "snap")
        f.face = end.on ? "glad" : took >= 0 && took < 1 ? "wow" : ""
        f.mood = took >= 0 || end.on ? "happy" : "amazed"
        Acts.seat(&f, months, months < 6 ? 0.0 : 0.10, 0.85, way: 0.05)
        let lean = leaning ? min(1, (clock - 1) * 2) : 0
        let go: Float = took >= 0 ? max(0, 1 - took * 1.4) : 0
        let near = end.on && !baker ? 0.16 : go * 0.22
        let clip = end.on ? (baker ? "hello" : "grab") : took >= 0 ? (took < 0.6 ? "grab" : "huh") : "idle"
        f.folk = [
            (
                Lunge.seed,
                Frame.Pose(0.66 - near, 0, -0.35 + near * 0.4, clip == "grab" ? -2.0 : -0.75, clip, tip: lean * 0.16 + go * 0.1)
            )
        ]
        // the phone: in both hands, or as far up as it goes
        if !end.on {
            f.props.append(
                high
                    ? Frame.Prop("phone", -0.70, 1.97, -0.10, way: 0.5, size: 1.5)
                    : Frame.Prop("phone", -0.30, 1.42, 0.02, way: 0.55, tip: 0.2, size: 1.5))
        }
        if took >= 0.35, !late {  // held up to the light, and looked at
            f.props.append(Frame.Prop(prizes[min(2, round)], 0.42, 1.42, 0.02, way: -0.4, size: 1.9))
        }
        if baker { f.props.append(Frame.Prop("paperbag", 0.74, 0, 0.2, way: -0.3, size: 1.5)) }
        f.eye = [0.05, 1.6, 4.0]
        f.aim = [-0.02, 1.02, -0.1]
        f.lens = 42
        return f
    }
}

/// The phone has jumped out of his hand. He's caught it. He hasn't. He has.
public struct Juggle: Act {
    let months: Double, easy: Bool
    private var t: Float = 0, u: Float = 0, caught = 0, drops = 0, end = Curtain(), side: Float = 1, clap: Float = 0
    init(_ months: Double, easy: Bool) { (self.months, self.easy) = (months, easy) }
    private static let said = [
        "Got it! Haven't got it.", "Got it! No!", "It's my whole life! It's got the nap times in it!", "Got... got... got...",
        "Mine. Both hands. Nobody move."
    ]
    private var long: Float { easy ? 1.6 : 1.25 }
    private var low: Bool { u > (easy ? 0.62 : 0.72) }
    public var over: Bool { end.over }
    public var quality: Double { max(0.35, 1 - Double(drops) * 0.14) }
    public var best: Move? { low && u > 0.85 && !end.on ? .tap(0) : nil }
    public var set: Backdrop { Acts.street(1) }
    public var panel: Panel {
        var p = Panel(end.on ? "Pocketed. Zipped. Patted twice." : "Tap as it comes down.")
        p.buttons = end.on ? [] : ["Catch"]
        p.meter = Double(caught) / 5
        return p
    }
    public mutating func tap(_ i: Int) -> [Acts.Event] {
        guard !end.on else { return [] }
        guard low else {
            drops += 1
            return drops % 2 == 1 ? [.play(.poor), .say("Dad", "Too soon! I've caught a sleeve.")] : [.play(.poor)]
        }
        return next()
    }
    private mutating func next() -> [Acts.Event] {
        caught += 1
        (u, side, clap) = (0, -side, 0.35)
        if caught == 5 {
            end.start(4.6)
            return [.play(.good), .play(.giggle), .say("Dad", Juggle.said[4])]
        }
        return [.play(.pop), .say("Dad", Juggle.said[caught - 1])]
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        t += dt
        clap = max(0, clap - dt)
        end.tick(dt)
        guard !end.on else { return [] }
        u += dt / long
        guard u > 1.08 else { return [] }
        drops += 1
        if drops > 7 { return next() }
        (u, side) = (0, -side)
        return [.play(.poor), .say("Dad", drops % 2 == 0 ? "Off my knee! Good knee." : "Off the elbow! Still in play.")]
    }
    public var frame: Frame {
        var f = Frame()
        f.dad = Frame.Pose(0.10, 0, -0.55, 0.05, end.on ? "snap" : clap > 0 ? "ready" : "cheer", tip: 0)
        f.dad.x += end.on ? 0 : side * 0.06 * sinf(u * .pi)
        f.face = end.on ? "glad" : "wow"
        Acts.seat(&f, months, 0.58, 0.45, way: -0.25)
        if months < 6 { f.pram = Frame.Pose(0.35, 0, 0.75, 1.2, "") }
        f.mood = end.on ? "happy" : "amazed"
        if end.on {
            f.props.append(Frame.Prop("phone", 0.10, 1.42, -0.16, tip: 0.2, size: 1.5))
        } else {
            let p = Acts.lob([0.1 - side * 0.2, 1.25, -0.12], [0.1 + side * 0.2, 1.2, -0.12], u, up: 1.0)
            f.props.append(Frame.Prop("phone", p.x, p.y, p.z, way: u * 5, tip: u * 9, size: 1.7))
        }
        for i in 0..<3 {  // an audience
            let nod = end.on ? abs(sinf(t * 6 + Float(i))) * 0.1 : 0
            f.props.append(
                Frame.Prop(
                    "pigeon", -0.66 + Float(i) * 0.27, nod, 0.65 + Float(i % 2) * 0.25, way: 1.6 - Float(i) * 0.3, size: 1.25))
        }
        f.eye = [0, 1.7, 4.2]
        f.aim = [0.02, 1.12, -0.1]
        f.lens = 44
        return f
    }
}
