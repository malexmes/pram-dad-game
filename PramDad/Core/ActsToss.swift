import Foundation

// Asleep at last, and things that come out of a pram.

// MARK: sleep

/// Rock the pram with a thumb. Slow and wide works. Fast doesn't. It never has.
public struct Rock: Act {
    let place: String, easy: Bool
    private var t: Float = 0, sleepy: Float = 0, at: Float = 0, pace: Float = 0, end = Curtain(), said: Float = 3, woke = 0,
        fast: Float = 0,
        hinted = false
    private var hush: Lines, lull: Lines
    init(_ place: String, easy: Bool) {
        self.place = place
        self.easy = easy
        hush = Lines([
            "Easy. Easy. We're not going anywhere.", "That's more of a cocktail, poppet. Sorry.",
            "Slower. I'm wide awake now, too."
        ])
        lull = Lines(
            place == "museum"
                ? [
                    "Shh. It echoes in here. In here. In here.", "Not you, sir. I was rocking her.",
                    "Eyes closing. Don't cheer. Don't. Cheer."
                ]
                : place == "soho"
                    ? [
                        "Shh. It's only a man with a cymbal.", "There's always one. There's three, here.",
                        "Going. Going. Don't say gone."
                    ]
                    : [
                        "That's it. In with the tide. Out with the tide.", "I know four lines of this song. You've had them all.",
                        "Going. Going. Don't say gone."
                    ])
    }
    private var length: Float { easy ? 10 : 13 }
    public var over: Bool { end.over }
    public var quality: Double { max(0.3, min(1, Double(sleepy) + 0.1 - Double(woke) * 0.06)) }
    public var best: Move? { .slide(0.5 + 0.42 * Double(sinf(t * 1.9))) }
    public var set: Backdrop {
        var b = Backdrop()
        b.late = true
        b.ground = place == "soho" ? .grass : .pave
        switch place {
        case "museum":
            b.pieces = [
                .init("british_museum", 6, 0, -245, way: -0.55), .init("park_bench", 0.80, 0, -1.7, way: 3.0)
            ]
        case "soho":
            b.trees = Acts.park(-9)
            b.pieces = [.init("park_bench", 0.9, 0, -2.4, way: 3.0)]
        default:
            b.pieces = [
                .init("wall", 0, 0, -3.2), .init("river", 0, -0.5, -33), .init("bank", 0, 0, -62),
                .init("tower_bridge", 70, 5, -330)
            ]
        }
        return b
    }
    public var panel: Panel {
        var p = Panel(
            end.on
                ? (place == "museum" ? "Fast asleep. So's the tour." : "Fast asleep. You did that.")
                : fast > 0.4 ? "Slower. Much slower." : "Slide side to side, slowly. Rock the pram.")
        p.slide = !end.on
        p.meter = Double(min(1, sleepy))
        return p
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        var out: [Acts.Event] = []
        t += dt
        said -= dt
        end.tick(dt)
        let was = at
        at += ((end.on ? 0 : Float(hand.x - 0.5) * 2) - at) * min(1, dt * (end.on ? 2 : 9))
        pace += (abs(at - was) / max(0.001, dt) - pace) * min(1, dt * 4)
        guard !end.on else { return out }
        if pace > (easy ? 4.2 : 3.2) {
            fast += dt
            sleepy = max(0, sleepy - dt * 0.12)
            if fast > 0.9 {
                fast = 0
                woke += 1
                said = 3
                out += [.play(.cry), .say("Dad", hush.next())]
            }
        } else {
            fast = max(0, fast - dt * 1.5)
            if pace > 0.35 { sleepy += dt / (length * 0.8) }
        }
        if said < 0, pace > 0.35 {
            said = 4.6
            out.append(.say("Dad", lull.next()))
        }
        if sleepy >= 1 || t > length * 2 {
            end.start(4.4)
            out.append(.play(.coo))
            out.append(
                .say(
                    "Dad",
                    place == "museum"
                        ? "(whispers) She's asleep. (echoes) So are they. So are they."
                        : place == "soho"
                            ? "(whispers) She's gone. So has the man on the bench."
                            : "(whispers to a gull) I did that. That was me."))
        }
        return out
    }
    public var frame: Frame {
        var f = Frame()
        let a: Float = place == "museum" ? 0.35 : 1.2  // side on for the carrycot, or the hood hides her
        let way = a
        let d = at * 0.42
        f.pram = Frame.Pose(0.1 + sinf(way) * d, 0, 0.1 + cosf(way) * d, way, "", tip: 0)
        f.riding = true
        f.mood = end.on || sleepy > 0.75 ? "asleep" : sleepy > 0.35 ? "calm" : fast > 0.3 ? "crying" : "amazed"
        let back: Float = -0.95 + d * 0.7
        f.dad = Frame.Pose(0.1 + sinf(way) * back, 0, 0.1 + cosf(way) * back, way, end.on ? "bob" : "idle")
        if end.on, place == "museum" {  // nobody left to tell
            f.dad.clip = "ask"
        } else if end.on {  // on tiptoe, to tell somebody
            let u = Acts.ease((4.4 - (end.left ?? 0)) / 1.2)
            f.dad = Frame.Pose(f.dad.x + 0.55 * u, 0, f.dad.z - 0.25 * u, way + 1.5 * u, u < 0.95 ? "stroll" : "ask")
            f.dad.speed = u < 0.95 ? 0.5 : 0
        }
        if place == "museum" {  // it works on everybody
            for (i, seed) in [9, 10, 4].enumerated() {
                let x = 0.27 + Float(i) * 0.53
                let gone = end.on ? 1 : Acts.ease((sleepy - 0.18 - Float(i) * 0.25) / 0.12)
                f.folk.append((seed, Frame.Pose(x, 0, -1.62, 0.1, "sit", tip: gone * (0.20 + sinf(t * 1.6 + x * 4) * 0.02))))
                guard gone > 0.5 else { continue }
                for k in 0..<2 {
                    let u = (t * 0.4 + Float(k) * 0.5 + x).truncatingRemainder(dividingBy: 1)
                    f.props.append(
                        Frame.Prop(
                            "zed", x + 0.10 + u * 0.12, 1.32 + u * 0.4, -1.35, roll: sinf(u * 6) * 0.3, size: 0.6 + u * 0.7)
                    )
                }
            }
        } else if place == "soho" {
            f.folk.append((9, Frame.Pose(0.9, 0, -2.3, -0.15, "sit")))
        } else {
            f.props.append(
                Frame.Prop(
                    "gull", -0.75, 0.91, -3.1, way: end.on ? -0.9 : -0.3, size: 1.7))
        }
        f.eye = place == "museum" ? [0.5, 1.95, 3.6] : [-1.0, 2.25, 3.9]
        f.aim = place == "museum" ? [0.22, 0.98, -0.15] : [-0.16, 1.0, -0.2]
        f.lens = 48
        return f
    }
}

// MARK: things in the air

/// She throws. Dad's behind her with a hat, or with a bowl, or with a white shirt.
public struct Toss: Act {
    public enum What { case toys, carrots }
    struct Item { var name: String, to: Float, u: Float, spin: Float }
    let what: What, easy: Bool
    private var t: Float = 0, items: [Item] = [], landed: [Frame.Prop] = [], next: Float = 0.8, thrown = 0, caught = 0,
        splats = 0, at: Float = 0,
        end = Curtain(), dice: Dice, said: Float = 1.5, glow: Float = 0
    private var miss: Lines, got: Lines
    init(_ what: What, easy: Bool, seed: UInt64) {
        self.what = what
        self.easy = easy
        dice = Dice(seed)
        miss =
            what == .carrots
            ? Lines([
                "That's the shirt. It was a good shirt.", "Straight in the pocket. That's for later.",
                "I'm more carrot than man."
            ])
            : Lines([
                "That's on the floor. Five-second rule. Nine. Nine seconds.", "It bounced! It's got a career in this.",
                "Sorry! Is that your hat? Sorry!"
            ])
        got =
            what == .carrots
            ? Lines([
                "In the bowl! It started in the bowl.", "Got it! She's clapping. She's loading.",
                "Caught! Shall we try the mouth next?"
            ])
            : Lines([
                "Got it! She'd like it back. So she can throw it.", "Caught the duck! The duck looks surprised.",
                "It's not a game. It's physics. She's five months ahead."
            ])
    }
    private var total: Int { easy ? 7 : 9 }
    public var over: Bool { end.over }
    public var quality: Double { min(1, Double(caught) / Double(max(1, total)) * 1.15) }
    public var best: Move? { items.max { $0.u < $1.u }.map { .slide(Double($0.to / 1.5 + 0.5)) } }
    public var set: Backdrop {
        var b = Backdrop()
        b.ground = .pave
        b.pieces = [
            .init("cafe_set", -1.7, 0, -4.2, way: 0.4), .init("cafe_set", 1.8, 0, -5.0, way: 1.4),
            .init("street_lamp", -3.6, 0, -4.6)
        ]
        b.trees = Acts.park(-11)
        if what == .toys {
            b.pieces = [
                .init("terrace", 0, 0, -26), .init("park_bench", 2.6, 0, -3.0, way: 2.74), .init("street_lamp", -3.2, 0, -4.4)
            ]
            b.trees = [(1, -8, -14, 0.5), (2, 8.5, -13, 0.5)]
        }
        return b
    }
    public var panel: Panel {
        var p = Panel(
            end.on
                ? (what == .carrots ? "One carrot in. The rest is on you." : "All home. Nobody hurt. One duck shaken.")
                : what == .carrots ? "Slide Dad. Catch the carrots, or wear them." : "Slide Dad. Catch them in the hat.")
        p.slide = !end.on
        p.meter = Double(min(1, Float(thrown) / Float(total)))
        return p
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        var out: [Acts.Event] = []
        t += dt
        said -= dt
        glow = max(0, glow - dt * 2)
        end.tick(dt)
        at += ((end.on ? 0 : Float(hand.x - 0.5) * 1.5) - at) * min(1, dt * (end.on ? 3 : 11))
        next -= dt
        if !end.on, next < 0, thrown < total {
            next = easy ? 1.5 : 1.15
            let to = Float(dice.unit()) * 1.24 - 0.62
            let names =
                what == .carrots
                ? ["mash", "carrot", "mash", "spoon", "mash"] : ["giraffe", "rattle", "duck", "giraffe", "sock"]
            items.append(Item(name: names[thrown % names.count], to: to, u: 0, spin: thrown % 2 == 0 ? 7 : -6))
            thrown += 1
            if thrown % 3 == 1 { out.append(.play(.giggle)) }
        }
        for i in items.indices { items[i].u += dt / (easy ? 1.75 : 1.5) }
        for i in items where i.u >= 1 {
            let off = abs(i.to - at)
            if off < (easy ? 0.25 : 0.19) {
                caught += 1
                glow = 1
                out.append(.play(.pop))
                if said < 0, thrown < total {
                    said = 3.6
                    out.append(.say("Dad", got.next()))
                }
            } else {
                if what == .carrots { splats = min(5, splats + 1) }
                landed.append(
                    Frame.Prop(
                        i.name, i.to, what == .carrots && i.name == "mash" ? 0.02 : 0.05, -0.5 + Float(landed.count % 3) * 0.3,
                        way: i.spin, tip: 1.4, size: what == .carrots ? 1.3 : 1.2))
                out.append(.play(.poor))
                if said < 0, thrown < total {
                    said = 3.4
                    out.append(.say("Dad", miss.next()))
                }
            }
        }
        items.removeAll { $0.u >= 1 }
        if thrown == total, items.isEmpty, !end.on {
            end.start(4)
            out.append(.play(.giggle))
            out.append(
                .say(
                    "Dad",
                    what == .carrots
                        ? (splats > 1
                            ? "She ate one! Nearly one. I'm wearing the other eight."
                            : "Clean shirt! Oh. She's saved the last one for me.")
                        : "A lady's brought the giraffe back. She's staying to watch."))
            if what == .carrots { splats = min(5, splats + 1) }
        }
        return out
    }
    public var frame: Frame {
        var f = Frame()
        f.pram = what == .toys ? Frame.Pose(-1.0, 0, -2.2, 0.5, "") : Frame.Pose(0, 0, 0.75, 0, "")
        f.riding = what != .toys
        f.bea = Frame.Pose(0, 0, 0, 0, end.on ? "play" : next > (easy ? 1.0 : 0.7) ? "up" : "play")
        if what == .toys {  // in her bouncy seat, to aim
            f.bea = Frame.Pose(0, 0.02, 0.65, 0, "play", tip: -0.42)
            f.props.append(Frame.Prop("bouncer", 0, 0, 0.62))
        }
        f.mood = "happy"
        f.dad = Frame.Pose(
            end.on && what == .toys ? -0.35 : at, 0, -0.85, 0, end.on ? (what == .carrots ? "shy" : "cheer") : "bowl")
        f.stains = splats
        if !end.on {
            f.props.append(
                Frame.Prop(
                    what == .carrots ? "bowl" : "sunhat", at, what == .carrots ? 1.05 : 1.17, -0.85 + 0.38,
                    roll: what == .carrots ? 0 : .pi, size: 1.35 + glow * 0.12))
        }
        for i in items {
            let u = i.u
            // up out of the pram, over the hood, and down behind
            let y = Acts.mix(what == .carrots ? 0.92 : 0.42, 1.14, u) + 4 * 0.95 * u * (1 - u)
            f.props.append(
                Frame.Prop(i.name, i.to * u, y, Acts.mix(0.85, -0.47, u), way: i.spin * u * 0.6, tip: i.spin * u, size: 1.5))
        }
        f.props += landed
        if end.on, what == .toys {
            f.folk.append((11, Frame.Pose(0.62, 0, -0.75, -0.3, "hello")))
            f.props.append(Frame.Prop("giraffe", 0.60, 0.92, -0.36, way: -0.4, size: 1.5))
        }
        if let left = end.left, what == .carrots {  // the last one was never meant for the bowl
            let u = min(1, (4 - left) / 0.7)
            f.face = u < 1 ? "wow" : ""
            f.props.append(
                u < 1
                    ? Frame.Prop(
                        "mash", f.dad.x * u, Acts.mix(0.92, 1.72, u) + 1.4 * u * (1 - u), Acts.mix(0.85, -0.8, u), tip: u * 7,
                        size: 2) : Frame.Prop("mash", 0, 0, 0, size: 3.2, on: .dad))
        }
        f.eye = [0.12, 1.75, what == .toys ? 3.9 : 4.0]
        f.aim = [0, what == .toys ? 1.0 : 1.24, -0.2]
        f.lens = 46
        return f
    }
}
