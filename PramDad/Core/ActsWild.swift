import Foundation

// MARK: a hat

/// The hat goes round them, and it stops just long enough to be insulting. She holds his hand the whole time.
public struct Hat: Act {
    let easy: Bool
    private var t: Float = 0, clock: Float = 0, goes = 0, tries = 0, a: Float = 0, end = Curtain(), reach: Float = 0,
        said: Float = 0, low = false, near: Float = 0
    init(easy: Bool) { self.easy = easy }
    private var need: Int { 3 }  // the first two always get away
    private var fly: Float { easy ? 1.5 : 1.25 }
    private var sit: Float { easy ? 1.7 : 1.05 }
    public var over: Bool { end.over }
    public var quality: Double { min(1, max(0.35, 1 - Double(tries - goes) * 0.12 - Double(max(0, t - 24)) * 0.01)) }
    public var best: Move? { !end.on && low && clock > fly + 0.25 && reach <= 0 ? .tap(0) : nil }
    public var set: Backdrop {
        var b = Backdrop()
        b.ground = .stone
        b.pieces = [
            .init("national_gallery", 14, 0, -118), .init("nelsons_column", -13, 0, -52), .init("trafalgar_fountains", 0, 0, -36)
        ]
        return b
    }
    public var panel: Panel {
        var p = Panel(
            end.on ? "Hers is safe. Yours is in Kent." : low ? "It's landed. Now!" : "Wait for it to land. Then grab it.")
        p.buttons = end.on ? [] : ["Grab it"]
        p.meter = Double(goes) / Double(need)
        return p
    }
    public mutating func tap(_ i: Int) -> [Acts.Event] {
        guard !end.on, reach <= 0 else { return [] }
        tries += 1
        reach = 0.7
        guard low else {
            return [
                .play(.poor),
                .say(
                    "Dad",
                    [
                        "I've got it! That's air. I've got some air.", "Too soon. It saw me coming.",
                        "It's not even down yet. Steady, man."
                    ][tries % 3])
            ]
        }
        goes += 1
        near = 1
        (clock, low) = (0, false)
        a += 0.4
        if goes == need {
            end.start(5.6)
            return [.play(.good), .play(.giggle), .say("Dad", "Got it! Hold on. Where's mine?")]
        }
        return [
            .play(.pop), .play(.giggle),
            .say(
                "Dad",
                goes == 1 ? "Touched it! It let me touch it. It's playing with me." : "So close! It's got a taste for freedom.")
        ]
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        t += dt
        clock += dt
        reach = max(0, reach - dt)
        near = max(0, near - dt)
        end.tick(dt)
        guard !end.on else { return [] }
        low = clock > fly && clock < fly + sit
        if clock < fly { a += dt * 2.0 }
        if clock > fly + sit { (clock, low) = (0, false) }
        if t > 45 {  // it gives up before he does
            goes = need
            end.start(5.6)
            return [.play(.good), .say("Dad", "It landed on her head. It just came home.")]
        }
        return []
    }
    public var frame: Frame {
        var f = Frame()
        let r: Float = 0.82
        // round the front only, so that it is always in the picture
        let b = sinf(a) * 1.35
        let x = sinf(b) * r
        let z = cosf(b) * r * 1.1
        f.bea = Frame.Pose(0.34, 0, 0, end.on ? 0 : b * 0.35, end.on ? "hop" : near > 0 ? "hop" : "point")
        f.mood = "happy"
        f.gaze = end.on ? 0 : b * 0.5
        f.dad = Frame.Pose(
            -0.18, 0, -0.12, end.on ? 0 : b * 0.6,
            reach > 0.05 ? "reach" : end.on ? ((end.left ?? 0) > 3.6 ? "cheer" : "oops") : "lend")
        let up: Float = low ? 0 : 0.12 + 0.75 * abs(sinf(min(1, clock / fly) * .pi))
        if end.on {
            let u = 5.6 - (end.left ?? 0)
            f.props.append(Frame.Prop("bobble", 0, 0, 0, size: 0.95, on: .crown))
            f.props.append(
                Frame.Prop(
                    "dadhat", -0.18 + u * 0.05, 1.80 + u * u * 0.09, -0.10 - u * u * 0.4, way: u * 5, tip: u * 2, roll: u * 1.5,
                    size: 1.05))
        } else {
            f.props.append(
                Frame.Prop(
                    "bobble", x, 0.06 + up, z, way: t * 5, tip: low ? 0 : sinf(t * 6) * 0.7, roll: low ? 0.2 : cosf(t * 5) * 0.7,
                    size: 1.15))
            f.props.append(Frame.Prop("dadhat", 0, 0, 0, size: 1.05, on: .dad))
        }
        for i in 0..<3 {
            let u = (t * 0.45 + Float(i) * 0.33).truncatingRemainder(dividingBy: 1)
            f.props.append(
                Frame.Prop("leaf", -3 + u * 6, 0.4 + sinf(u * 9 + Float(i)) * 0.3, -0.9 - Float(i) * 0.5, way: u * 12, tip: u * 9)
            )
        }
        f.eye = [0.1, 1.45, 4.5]
        f.aim = [0.05, 0.95, 0]
        f.lens = 44
        return f
    }
}

// MARK: mats

/// Four things in the right order. Each one is the next note of a fanfare, because a busker has started to join in.
public struct Fanfare: Act {
    let easy: Bool
    private var t: Float = 0, order: [Int], step = 0, wrong = 0, end = Curtain(), oops: Float = 0, said: Float = 3,
        blow: Float = 0, wait: Float = 0
    static let jobs = ["Old one off", "Wipe", "Wipe again", "Clean one on", "Poppers"]
    init(easy: Bool, seed: UInt64) {
        self.easy = easy
        order = Array(0..<5)
        var d = Dice(seed)
        order.shuffle(using: &d)
    }
    public var over: Bool { end.over }
    public var quality: Double { max(0.3, 1 - Double(wrong) * 0.14 - Double(max(0, t - 14)) * 0.02) }
    public var best: Move? { end.on || wait < 0.8 ? nil : order.firstIndex(of: step).map { .tap($0) } }
    public var set: Backdrop {
        var b = Backdrop()
        b.ground = .stone
        b.pieces = [
            .init("towers", 8, 0, -52), .init("street_lamp", -3.6, 0, -3.6), .init("bollard", 2.7, 0, -1.6),
            .init("bollard", 3.9, 0, -1.6)
        ]
        return b
    }
    public var panel: Panel {
        var p = Panel(
            end.on
                ? "Thank you. You're too kind. So's she."
                : easy ? "Next: \(Fanfare.jobs[min(4, step)].lowercased())." : "One hand on her. Tap them in the right order.")
        p.buttons = end.on ? [] : order.map { $0 < step ? "" : Fanfare.jobs[$0] }
        p.meter = Double(step) / 5
        return p
    }
    public mutating func tap(_ i: Int) -> [Acts.Event] {
        guard !end.on, order.indices.contains(i), order[i] >= step else { return [] }
        wait = 0
        guard order[i] == step else {
            wrong += 1
            oops = 1.2
            return [
                .play(.poor),
                .say(
                    "Dad",
                    [
                        "Not yet. Not yet!", "That's the clean one! That was the clean one.",
                        "The trumpet's gone sad. Even he knew."
                    ][wrong % 3])
            ]
        }
        step += 1
        blow = 0.6
        if step < 5 {
            return [.play(.note)]
                + (step == 2
                    ? [.say("Dad", "Is somebody... is he playing along?")]
                    : step == 4 ? [.say("Dad", "Nearly there. No pressure. There's a crowd.")] : [])
        }
        end.start(5.6)
        return [.play(.fanfare), .play(.giggle), .say("Dad", "Thank you! We're here till bath time.")]
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        t += dt
        wait += dt
        oops = max(0, oops - dt)
        blow = max(0, blow - dt)
        end.tick(dt)
        if !end.on, wait > 14, let i = order.firstIndex(of: step) { return tap(i) }  // he gets there in the end
        return []
    }
    public var frame: Frame {
        var f = Frame()
        f.bea = Frame.Pose(0.02, 0.05, 0.62, -.pi / 2, "lieup", tip: -1.5)
        f.spin = 0.25
        f.bea.x = -0.32
        f.mood = oops > 0 ? "amazed" : "happy"
        f.gaze = blow > 0 ? 0.5 : 0
        f.props = [Frame.Prop("mat", -0.02, 0, 0.62, way: .pi / 2)]
        if step < 4 { f.props.append(Frame.Prop("nappy", 0.30, 0.0, 1.12, way: 0.4, size: 1.1)) }
        f.dad = end.on ? Frame.Pose(-0.3, 0, -0.35, 0, "bow") : Frame.Pose(-0.1, 0, -0.10, 0.1, oops > 0 ? "floor" : "floor")
        f.pram = Frame.Pose(-1.0, 0, -1.3, 0.5, "")
        let up: Float = blow > 0 || end.on ? 0.12 : 0
        f.folk = [(2, Frame.Pose(0.72, 0, -1.25, -0.25, "hello"))]
        f.props.append(Frame.Prop("trumpet", 0.46, 1.60 + up * 0.4, -1.02, way: -1.15, tip: -0.12 - up, size: 1.7))
        if end.on {
            for i in 0..<4 {
                f.folk.append((i * 4 + 7, Frame.Pose(Float(i) * 0.75 - 1.4, 0, -2.4 - Float(i % 2) * 0.5, 0.2, "hello")))
            }
            f.props += Acts.confetti(t, [0, 1.8, 0], n: 18)
        }
        f.eye = [0.1, 2.0, 4.9]  // room for two rows of buttons
        f.aim = [0.04, 0.52, 0]
        f.lens = 46
        return f
    }
}

/// She can run now. The mat's here. She's there. Now she's there. Tap as she comes past.
public struct Laps: Act {
    let easy: Bool
    private var t: Float = 0, a: Float = -2.4, got = 0, tries = 0, hold: Float = 0, end = Curtain(), grab: Float = 0, laps = 0,
        said: Float = 2
    init(easy: Bool) { self.easy = easy }
    static let steps = [
        "One shoe off. She's put it back on.", "Clean nappy ready. Baby not ready.", "Got you! Behind the blanket, please."
    ]
    private var pace: Float { (easy ? 1.45 : 1.9) + Float(got) * 0.12 }
    /// How far round she is from the front, where he can reach her.
    private var off: Float { abs(Steer.wrap(a)) }
    private var close: Bool { off < (easy ? 0.62 : 0.46) }
    public var over: Bool { end.over }
    public var quality: Double { min(1, max(0.35, 1 - Double(tries - got) * 0.12)) }
    public var best: Move? { hold <= 0 && grab <= 0 && !end.on && Steer.wrap(a) > -0.25 && Steer.wrap(a) < 0.3 ? .tap(0) : nil }
    public var set: Backdrop {
        var b = Backdrop()
        b.trees = Acts.park(-11)
        b.pieces = [.init("park_bench", 3.2, 0, -3.4, way: 2.64)]
        return b
    }
    public var panel: Panel {
        var p = Panel(
            end.on
                ? "All done. The ducks saw nothing. Most of them."
                : hold > 0 ? "Got her! Quick, quick, quick." : "Tap as she runs past the mat.")
        p.buttons = end.on || hold > 0 ? [] : ["Catch her"]
        p.meter = Double(got) / 3
        return p
    }
    public mutating func tap(_ i: Int) -> [Acts.Event] {
        guard !end.on, hold <= 0, grab <= 0 else { return [] }
        tries += 1
        guard close else {
            grab = 0.7
            return [
                .play(.poor), .play(.giggle),
                .say(
                    "Dad",
                    ["That was a duck. Sorry, duck.", "Missed! She's lapped me.", "I had her shoe. I've still got her shoe."][
                        tries % 3])
            ]
        }
        got += 1
        hold = got == 3 ? 0 : 1.7
        if got == 3 {
            end.start(6)
            return [.play(.good), .say("Dad", Laps.steps[2])]
        }
        return [.play(.pop), .play(.giggle), .say("Dad", Laps.steps[got - 1])]
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        t += dt
        grab = max(0, grab - dt)
        end.tick(dt)
        if end.on { return [] }
        if hold > 0 {
            hold -= dt
            a += Steer.wrap(-a) * min(1, dt * 9)
            if hold <= 0 { a = 0.5 }
            return []
        }
        a += pace * dt
        if t > 50 {
            got = 3
            end.start(6)
            return [.play(.good), .say("Dad", "She's run out of run. She's lying on the mat. Voluntarily.")]
        }
        return []
    }
    public var frame: Frame {
        var f = Frame()
        let r: Float = 1.15
        let x = sinf(a) * r * 0.72
        let z = cosf(a) * r - 0.15
        f.props = [Frame.Prop("mat", 0, 0, 0.25, way: .pi / 2)]
        if end.on {
            let u = 6 - (end.left ?? 0)
            let up = u < 3.4
            f.bea = Frame.Pose(0.05, 0, up ? 0.0 : 0.5, 0, up ? "stand" : "hop")
            f.mood = up ? "amazed" : "happy"
            f.dad = Frame.Pose(-0.50, 0, up ? 0.12 : -0.1, 0.4, up ? "lend" : "cheer")
            // only her face shows over the top of it
            if up { f.props.append(Frame.Prop("blanket", 0.05, 0, 0.42 + sinf(t * 9) * 0.01)) }
        } else {
            f.bea = Frame.Pose(x, 0, z, hold > 0 ? 0 : a + .pi / 2, hold > 0 ? "up" : "dash")
            f.bea.speed = hold > 0 ? 0 : pace * r
            f.mood = "happy"
            f.dad = Frame.Pose(
                -0.12, 0, -0.35, hold > 0 ? 0 : grab > 0 ? Steer.wrap(a) * 0.4 : sinf(a) * 0.7,
                hold > 0 || grab > 0 ? "reach" : "stand")
            f.props.append(Frame.Prop("nappy", 0.0, 0.03, 0.25, size: 1.1))
        }
        for i in 0..<5 {
            let away = end.on && i != 3
            f.props.append(
                Frame.Prop(
                    "mallard", Float(i) * 0.42 - 0.85, 0, -1.9 + Float(i % 2) * 0.35,
                    way: away ? .pi + Float(i) * 0.1 - 0.2 : Float(2 - i) * 0.12, tip: abs(sinf(t * 3 + Float(i))) * 0.05,
                    size: 1.9))
        }
        f.pram = Frame.Pose(1.15, 0, -2.6, -0.5, "")
        f.eye = [0.1, 1.7, 4.5]
        f.aim = [0, 0.82, 0]
        f.lens = 44
        return f
    }
}

// MARK: the potty

/// Now. Right now. She can't concentrate with all this noise, and neither could you.
public struct Potty: Act {
    let easy: Bool
    private var t: Float = 0, done: Float = 0, noise: [Float] = [0, 0, 0, 0], next: Float = 1.4, heard = 0, hushed = 0,
        put: Float = 0, end = Curtain(), said: Float = 2.5, k = 0
    static let who: [(x: Float, z: Float)] = [(-0.34, -2.1), (0.20, -2.35), (0.74, -2.35), (1.16, -1.9)]
    private var hush = Lines([
        "Shh! Sorry. She's busy.", "Not the trumpet! Not yet!", "Could you sneeze quietly? Thank you. Into a scarf.",
        "Ice cream van! Read the room!"
    ])
    private var broke = Lines([
        "She's gone shy. So have I.", "Lost it. We go again. No pressure.", "She'd like to know what that was."
    ])
    init(easy: Bool) { self.easy = easy }
    private var warn: Float { easy ? 2.4 : 1.6 }
    public var over: Bool { end.over }
    public var quality: Double { max(0.4, 1 - Double(heard) * 0.13) }
    public var best: Move? { noise.indices.filter { noise[$0] > 0.35 }.max { noise[$0] < noise[$1] }.map { .tap($0) } }
    public var set: Backdrop {
        var b = Backdrop()
        b.ground = .stone
        b.pieces = [
            .init("royal_albert_hall", 0, 0, -88), .init("street_lamp", -4.2, 0, -3.2), .init("street_lamp", 4.2, 0, -3.2)
        ]
        return b
    }
    public var panel: Panel {
        var p = Panel(
            end.on
                ? "She did it! On the potty!"
                : put > 0 ? "Not now. She's lost her place." : "She needs quiet. Tap anybody who's about to make a noise.")
        p.meter = Double(min(1, done))
        p.asking = Set(noise.indices.filter { noise[$0] > 0 })
        if !end.on { p.targets = Potty.who.map { [$0.x, 1.45, $0.z] } }
        return p
    }
    public mutating func tap(_ i: Int) -> [Acts.Event] {
        guard !end.on, noise.indices.contains(i), noise[i] > 0 else { return [] }
        noise[i] = 0
        hushed += 1
        guard said < 0 else { return [.play(.pop)] }
        said = 3
        return [.play(.pop), .say("Dad", hush.next())]
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        var out: [Acts.Event] = []
        t += dt
        said -= dt
        next -= dt
        put = max(0, put - dt)
        end.tick(dt)
        guard !end.on else { return out }
        if put <= 0 { done += dt / (easy ? 13 : 16) }
        if next < 0 {
            next = easy ? 1.9 : max(0.95, 1.55 - done * 0.6)
            k += 1
            let i = (k * 3 + k / 4) % 4
            if noise[i] == 0 { noise[i] = 0.01 }
        }
        for i in noise.indices where noise[i] > 0 {
            noise[i] += dt
            if noise[i] > warn {
                noise[i] = 0
                heard += 1
                put = 1.5
                out += [.play([Acts.Sound.honk, .woof, .note, .poor][i])]
                if said < 0 {
                    said = 3
                    out.append(.say("Dad", broke.next()))
                }
            }
        }
        if done >= 1 {
            end.start(6.2)
            noise = [0, 0, 0, 0]
            out += [.play(.cheer), .play(.fanfare), .play(.giggle), .say("baby", "I DID IT!")]
        }
        return out
    }
    public var frame: Frame {
        var f = Frame()
        let u = end.on ? 6.2 - (end.left ?? 0) : 0
        let up = !end.on || u < 0.7
        if up {
            // sitting, fully screened: only her face can be seen
            f.bea = Frame.Pose(0, 0.14, -0.05, 0, "rest")
            f.props.append(Frame.Prop("blanket", 0, 0, 0.26))
            f.mood = put > 0 ? "amazed" : done > 0.75 ? "calm" : "calm"
            f.gaze = put > 0 ? 0.7 * sinf(t * 5) : sinf(t * 0.8) * 0.15
        } else {
            f.bea = Frame.Pose(0, 0, 0.35, 0, "hop")
            f.bea.y = abs(sinf(t * 6)) * 0.10
            f.mood = "happy"
        }
        f.dad = Frame.Pose(-0.54, 0, end.on && !up ? -0.1 : 0.0, 0.4, end.on ? "cheer" : put > 0 ? "shy" : "lend")
        for (i, p) in Potty.who.enumerated() {
            f.folk.append((i * 5 + 1, Frame.Pose(p.x, 0, p.z, -p.x * 0.18, end.on ? "hello" : "idle")))
            let n = noise[i]
            if n > 0 {
                f.props.append(
                    Frame.Prop(
                        "noise", p.x, 1.80, p.z + 0.1, roll: sinf(t * (n > warn * 0.6 ? 26 : 9)) * 0.16,
                        size: min(1, n * 5) * (1.4 + n / warn * 0.8)))
            }
        }
        if end.on {
            for i in 0..<5 { f.folk.append((i * 3 + 2, Frame.Pose(Float(i) * 0.7 - 1.4, 0, -3.3, 0, "hello"))) }
            f.props += Acts.confetti(t, [0, 1.7, 0], n: 30)
        }
        f.props.append(
            Frame.Prop(
                "trumpet", end.on ? 0.90 : 1.10, end.on ? 1.62 : 1.18, -1.62, way: end.on ? -1.15 : -0.1,
                tip: end.on ? -0.35 : 0.5, size: 1.5))
        f.pram = Frame.Pose(1.45, 0, -2.7, -0.6, "")
        f.eye = [0.1, 1.6, 4.1]
        f.aim = [0.03, 0.98, -0.3]
        f.lens = 46
        return f
    }
}
