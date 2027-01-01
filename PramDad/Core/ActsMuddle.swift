import Foundation

/// The clean dummy's in the bag. So is everything else.
public struct Rummage: Act {
    let months: Double
    private var t: Float = 0, found = 0, since: Float = 9, idle: Float = 0, end = Curtain(), order: [Int]
    init(_ months: Double, seed: UInt64) {
        self.months = months
        var d = Dice(seed)
        order = [0, 1, 2]
        order.shuffle(using: &d)
    }
    static let things: [(name: String, say: String)] = [
        ("passport", "My passport! I've been looking for that since March."), ("raisins", "Raisins. Loose. Warm. Moving on."),
        ("cream", "Last year's sun cream. Hello, old friend."), ("sock", "A sock. Not hers. Not mine. Not asking."),
        ("spoon", "A spoon. From a café we've never been to."), ("dummy", "A clean one! I never doubted it. I doubted it a lot.")
    ]
    public var over: Bool { end.over }
    public var quality: Double { max(0.6, 1 - Double(max(0, t - 12)) * 0.03) }
    public var best: Move? { end.on || since < 0.9 ? nil : .tap(found % 3) }
    public var set: Backdrop { Acts.street() }
    public var panel: Panel {
        var p = Panel(
            end.on
                ? "Found it. It was where you'd put it."
                : found == 0 ? "Try a pocket. Any pocket." : "Not that. Try another pocket.")
        p.buttons = end.on ? [] : order.map { ["Side pocket", "Top pocket", "Right at the bottom"][$0] }
        p.meter = Double(found) / 6
        return p
    }
    public mutating func tap(_ i: Int) -> [Acts.Event] {
        guard !end.on, since > 0.6, (0..<3).contains(i) else { return [] }
        (since, idle) = (0, 0)
        found += 1
        if found == 6 { end.start(4.6) }
        return [.play(found == 6 ? .good : .pop), .say("Dad", Rummage.things[found - 1].say)]
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        t += dt
        since += dt
        idle += dt
        end.tick(dt)
        return !end.on && idle > 6 ? tap(0) : []
    }
    public var frame: Frame {
        var f = Frame()
        f.dad = Frame.Pose(-0.45, 0, -0.55, 0.3, "floor")
        f.face = end.on ? "glad" : since < 0.8 ? "wow" : ""
        Acts.seat(&f, months, 0.75, -0.5, way: -0.25)
        f.mood = end.on ? "calm" : found < 3 ? "crying" : "amazed"
        f.props = [Frame.Prop("bag", -0.28, 0, 0.12, way: 0.15, size: 1.15)]
        for i in 0..<found {
            let (n, last, fresh) = (Rummage.things[i].name, i == 5, i == found - 1 && since < 0.6)
            let up =
                last ? SIMD3<Float>(f.pram?.x ?? 0, 0.95, 0) : [-0.50 + Float(i % 3) * 0.40, 0.01, 0.70 + Float(i / 3) * 0.36]
            if last, !fresh {
                f.props.append(Frame.Prop(n, 0, 0, 0.055, size: 1.3, on: .mouth))
                continue
            }
            let p = Acts.lob([-0.28, 0.35, 0.12], up, fresh ? since / 0.6 : 1, up: 0.55)
            f.props.append(
                Frame.Prop(
                    n, p.x, n == "spoon" && !fresh ? 0.03 : p.y, p.z, way: Float(i) * 0.8 - 1,
                    tip: fresh ? (1 - since / 0.6) * 6 : n == "spoon" ? 1.5 : 0, size: n == "sock" ? 1.2 : 1.8))
        }
        // the pigeon's keeping the old one
        let strut = sinf(t * 1.3)
        let z: Float = 0.45
        f.props.append(Frame.Prop("pigeon", 0.72 + strut * 0.06, 0, z, way: -0.9, tip: abs(sinf(t * 4)) * 0.08, size: 1.5))
        f.props.append(Frame.Prop("dummy", 0.51 + strut * 0.06, 0.34, z + 0.17, way: -0.9, tip: 1.4, size: 1.3))
        f.eye = [0.1, 1.85, 4.3]
        f.aim = [0.05, 0.62, 0]
        f.lens = 42
        return f
    }
}

/// Teddy's been handed in to London. One of these people's got him.
public struct Lookout: Act {
    let months: Double
    private var t: Float = 0, x: Float = -2, n = 0, wrong = 0, seen = 0, end = Curtain(), shy: Float = 0
    init(_ months: Double) { self.months = months }
    static let parade: [(seed: Int, thing: String, no: String)] = [
        (7, "loaf", "That's a loaf. Sorry. Lovely loaf."), (3, "bobble", "That's a hat. He's put it back on. Sorry."),
        (10, "teddy", ""), (20, "giraffe", "Giraffe. Close. No."), (4, "pear", "That's a pear. I panicked.")
    ]
    private var who: (seed: Int, thing: String, no: String) { Lookout.parade[n] }
    private var near: Bool { abs(x) < 1.0 }
    public var over: Bool { end.over }
    public var quality: Double { max(0.35, 1 - Double(wrong) * 0.12 - Double(max(0, seen - 1)) * 0.1) }
    public var best: Move? { !end.on && who.thing == "teddy" && near && shy <= 0 ? .tap(0) : nil }
    public var set: Backdrop { Acts.street(1) }
    public var panel: Panel {
        var p = Panel(end.on ? "He's had a lovely time. He's been to a meeting." : "Somebody's got Teddy. Tap when you see him.")
        p.buttons = end.on ? [] : ["That's him!"]
        return p
    }
    public mutating func tap(_ i: Int) -> [Acts.Event] {
        guard !end.on, shy <= 0 else { return [] }
        guard near else { return [] }
        guard who.thing == "teddy" else {
            wrong += 1
            shy = 1.4
            return [.play(.poor), .play(.giggle), .say("Dad", who.no)]
        }
        end.start(5.5)
        return [
            .play(.good), .play(.giggle), .say("A kind stranger", "He was on a wall, looking at the view. We've had a chat.")
        ]
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        t += dt
        shy = max(0, shy - dt)
        end.tick(dt)
        guard !end.on else {
            x += (0.35 - x) * min(1, dt * 3)
            return []
        }
        x += dt * (shy > 0 ? 0.5 : 1.15)
        guard x > 2 else { return [] }
        x = -2
        if who.thing == "teddy" {
            seen += 1
            if seen > 2 {  // in the end, Teddy sees them
                x = 0
                return tap(0)
            }
            n = (n + 1) % 5
            return [.say("Dad", "Was that... no. Was it? It was. He'll come round again.")]
        }
        n = (n + 1) % 5
        return []
    }
    public var frame: Frame {
        var f = Frame()
        f.dad = Frame.Pose(-0.62, 0, 0.05, 0.9, end.on ? "cheer" : "shy")
        f.face = end.on ? "glad" : shy > 0 ? "wow" : ""
        Acts.seat(&f, months, 0.45, 0.75, way: -0.2)
        f.mood = end.on ? "happy" : near && who.thing == "teddy" ? "amazed" : "sad"
        let stop = end.on || shy > 0
        f.folk = [(who.seed, Frame.Pose(x, 0, -0.95, stop ? -0.1 : .pi / 2, end.on ? "hello" : stop ? "idle" : "walk"))]
        // held up, so that anybody looking for it can see it
        f.props = [
            Frame.Prop(
                who.thing, x + (stop ? 0.28 : 0.30), 1.52 + abs(sinf(t * 5)) * 0.03, -0.72, way: stop ? 0 : 0.5,
                size: who.thing == "teddy" ? 1.5 : 2)
        ]
        for (i, s) in [9].enumerated() {
            f.folk.append((s, Frame.Pose(Float(i) * 2.4 - 1.3, 0, -3.4, Float(i) - 0.4, "idle")))
        }
        f.eye = [0.05, 1.7, 4.3]
        f.aim = [0, 1.0, -0.2]
        f.lens = 43
        return f
    }
}

/// She's asleep. There's a man with a leaf blower. There's one leaf. Catch it, and he can go home.
public struct OneLeaf: Act {
    let months: Double, easy: Bool
    private var t: Float = 0, a: Float = 0, got = 0, slips: Float = 0, lost = 0, end = Curtain()
    init(_ months: Double, easy: Bool) { (self.months, self.easy) = (months, easy) }
    private static let lines = [
        "Had it! He's blown it out of my hand. Sorry, he says.", "Had it again! He's very good at his job.",
        "Got you. In the pocket. Shh. Shh. Off. Turn it off."
    ]
    private var at: SIMD3<Float> {
        let r: Float = easy ? 0.42 : 0.58
        return [sinf(a * 0.9) * r + 0.05, 1.05 + sinf(a * 1.7) * 0.28, 0.35 + cosf(a * 0.7) * 0.15]
    }
    public var over: Bool { end.over }
    public var quality: Double { max(0.4, 1 - Double(max(0, t - 10)) * 0.02) }
    public var best: Move? { slips <= 0 && !end.on && t > 1.5 ? .tap(0) : nil }
    public var set: Backdrop {
        var b = Acts.green()
        b.late = true
        return b
    }
    public var panel: Panel {
        var p = Panel(end.on ? "Silence. You can hear the leaf." : "There's only one leaf. Catch it.")
        p.targets = end.on || slips > 0 ? [] : [at]
        p.meter = Double(got) / 3
        return p
    }
    public mutating func tap(_ i: Int) -> [Acts.Event] {
        guard !end.on, slips <= 0, i == 0 else { return [] }
        got += 1
        slips = 1.5
        if got == 3 {
            end.start(5)
            return [.play(.pop), .say("Dad", OneLeaf.lines[2])]
        }
        return [.play(.pop), .say("Dad", OneLeaf.lines[got - 1])]
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        t += dt
        slips = max(0, slips - dt)
        let was = end.left ?? 9
        end.tick(dt)
        if let l = end.left {
            return was > 2.4 && l <= 2.4
                ? [.play(.coo), .say("Man with a leaf blower", "(whispers) I'll do the other leaf tomorrow.")] : []
        }
        a += dt * (easy ? 1.1 : 1.6)
        return t > 14 + Float(got) * 7 && slips <= 0 ? tap(0) : []  // it lands on him in the end
    }
    public var frame: Frame {
        var f = Frame()
        f.dad = Frame.Pose(-0.58, 0, -0.35, 0.5, end.on ? "bob" : slips > 0 ? "cheer" : "ready")
        if end.on { f.dad.clip = "stand" }
        f.face = end.on ? "glad" : slips > 0.8 ? "wow" : ""
        Acts.seat(&f, months, -0.05, 0.80, way: 0.1)
        if months < 6 { f.pram = Frame.Pose(0.0, 0, 0.75, 1.2, "") }
        f.mood = end.on ? "asleep" : Int(t * 0.8) % 3 == 0 ? "amazed" : "calm"
        // a long way off for a man with one leaf
        f.folk = [(0, Frame.Pose(0.92, 0, -1.9, end.on ? 0.2 : -0.9, end.on && (end.left ?? 9) < 2.4 ? "hello" : "lift"))]
        f.folk[0].pose.speed = 0.02  // he only holds it: he isn't going anywhere
        // off means off, and pointing at nobody
        f.props = [
            end.on
                ? Frame.Prop("blower", 1.02, 0.92, -1.55, way: 1.1, tip: 0.9, size: 1.2)
                : Frame.Prop("blower", 0.70, 0.98, -1.52, way: -0.9, tip: sinf(t * 20) * 0.03, size: 1.2)
        ]
        if slips > 0 {
            let u = min(1, slips / 1.5)
            if !end.on || u > 0.2 {
                f.props.append(
                    Frame.Prop(
                        "leaf", -0.42, end.on ? 1.0 + u * 0.3 : 1.5 + (1 - u) * 0.5, 0.05, way: u * 9, tip: 1 + u * 4, size: 1.7))
            }
        } else if !end.on {
            f.props.append(Frame.Prop("leaf", at.x, at.y, at.z, way: a * 2, tip: 0.9 + sinf(a * 3) * 0.5, size: 2))
        }
        if end.on {
            for k in 0..<2 {
                let u = (t * 0.4 + Float(k) * 0.5).truncatingRemainder(dividingBy: 1)
                f.props.append(
                    Frame.Prop("zed", 0.1 + u * 0.15, 1.18 + u * 0.4, 0.8, roll: sinf(u * 6) * 0.3, size: 0.7 + u * 0.7))
            }
        }
        f.eye = [0.1, 1.65, 4.3]
        f.aim = [0.05, 0.92, -0.1]
        f.lens = 42
        return f
    }
}

/// The umbrella has ideas of its own. Lean it into the wind.
public struct Brolly: Act {
    let months: Double, easy: Bool
    private var t: Float = 0, lean: Float = 0, held: Float = 0, blown: Float = 0, flips = 0, strain: Float = 0, end = Curtain(),
        said: Float = 2.5,
        k = 0
    init(_ months: Double, easy: Bool) { (self.months, self.easy) = (months, easy) }
    private static let chat = [
        "Into the wind. Into the... which way is it going?", "It's fine! I'm steering! I'm a ship!",
        "She's bone dry. I'm mostly soup."
    ]
    /// Which way the wind's coming from: it changes its mind slowly.
    private var wind: Float { sinf(t * (easy ? 0.8 : 1.15)) * 0.8 + sinf(t * 2.1) * 0.2 }
    private var long: Float { easy ? 8 : 10 }
    public var over: Bool { end.over }
    public var quality: Double { max(0.35, 1 - Double(flips) * 0.16) }
    public var best: Move? { .slide(Double(0.5 + wind * 0.5)) }
    public var set: Backdrop {
        var b = Acts.street()
        b.late = true
        return b
    }
    public var panel: Panel {
        var p = Panel(
            end.on
                ? "It's stopped raining. It was waiting for you."
                : blown > 0 ? "Inside out! She'd like that again." : "Slide, and lean into the wind.")
        p.slide = !end.on
        p.meter = Double(min(1, held / long))
        return p
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        t += dt
        said -= dt
        blown = max(0, blown - dt)
        end.tick(dt)
        lean += ((end.on ? 0 : Float(hand.x - 0.5) * 2) - lean) * min(1, dt * 8)
        guard !end.on else { return [] }
        if t > 34 { held = long }
        let off = abs(lean - wind)
        if blown <= 0 {
            held += dt * (off < 0.5 ? 1 : 0.35)
            strain = off > (easy ? 0.95 : 0.75) ? strain + dt : max(0, strain - dt * 2)
            if strain > 0.5 {
                (strain, blown) = (0, 1.5)
                flips += 1
                said = 3
                return [.play(.poor), .play(.giggle), .say("baby", months < 10 ? "(shrieks with joy)" : "Again!")]
            }
        }
        if held >= long {
            end.start(5)
            return [.play(.good), .play(.giggle), .say("Dad", "Dry as a bone! Her, I mean. Oh. It's stopped.")]
        }
        guard said < 0, k < 3 else { return [] }
        said = 4
        k += 1
        return [.say("Dad", Brolly.chat[k - 1])]
    }
    public var frame: Frame {
        var f = Frame()
        f.dad = Frame.Pose(-0.34, 0, -0.45, 0.15, "ask")
        f.face = end.on ? "glad" : blown > 0 ? "wow" : ""
        Acts.seat(&f, months, 0.05, 0.5, way: 0.1)
        if months < 6 { f.pram = Frame.Pose(0.1, 0, 0.55, 1.2, "") }
        f.mood = blown > 0 || end.on ? "happy" : "amazed"
        let out = blown > 0
        f.props = [
            Frame.Prop(
                out ? "brollyout" : "brolly", -0.60, 1.52, -0.22, tip: 0.12,
                roll: -(end.on ? 0.1 : lean * 0.55) + (out ? sinf(t * 18) * 0.06 : 0), size: 1)
        ]
        if !end.on {
            for i in 0..<34 {
                let r = Float(i) * 0.618
                let x = (r - r.rounded(.down)) * 4.4 - 2.2
                let u = (t * 1.5 + Float(i) * 0.137).truncatingRemainder(dividingBy: 1)
                let z = -1.8 + Float(i * 7 % 10) * 0.32
                let px = x - wind * u * 0.9
                if z > -0.9, z < 0.9, abs(px + 0.3) < 0.75 { continue }  // it's an umbrella, after all
                f.props.append(Frame.Prop("drop", px, 3.0 - u * 3.0, z, roll: -wind * 0.3, size: 1))
            }
        }
        f.eye = [-0.1, 1.6, 4.5]
        f.aim = [-0.24, 1.30, -0.1]
        f.lens = 47
        return f
    }
}

/// One rice cake and nine pigeons. They only move when he isn't looking.
public struct Footsteps: Act {
    let months: Double, easy: Bool
    private var t: Float = 0, fed: Float = 0, near: Float = 0, look = false, bites = 0, said: Float = 0, end = Curtain(),
        still: Float = 0
    init(_ months: Double, easy: Bool) { (self.months, self.easy) = (months, easy) }
    private static let cool = [
        "They're all looking at the sky. Every one of them.", "That one's pretending to be a shoe.",
        "He's whistling. Pigeons can't whistle."
    ]
    private var long: Float { easy ? 6 : 8 }
    public var over: Bool { end.over }
    public var quality: Double { max(0.35, 1 - Double(bites) * 0.22) }
    public var best: Move? { .hold(!end.on && (look ? near > 0.15 : near > 0.72)) }
    public var set: Backdrop { Acts.green() }
    public var panel: Panel {
        var p = Panel(
            end.on
                ? "She had one lick. Nine pigeons say thank you."
                : look
                    ? "They've stopped. Let go to feed her."
                    : near > 0.6 ? "They're nearly here! Hold to stare." : "Feeding her. Keep an eye on them.")
        p.hold = end.on ? nil : look ? "Staring" : "Hold to stare"
        p.meter = Double(min(1, fed / long))
        return p
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        t += dt
        said -= dt
        end.tick(dt)
        guard !end.on else { return [] }
        let was = look
        look = hand.down
        if look {
            still += dt
            near = max(0, near - dt * 0.55)
            if !was, said < 0 {
                said = 4
                return [.say("Dad", Footsteps.cool[Int(t) % 3])]
            }
        } else {
            still = 0
            fed += dt
            near += dt * (easy ? 0.30 : 0.42)
        }
        if near >= 1 {
            near = 0.25
            bites += 1
            return [
                .play(.poor), .play(.giggle),
                .say("Dad", bites == 1 ? "He's had a bite! He didn't even ask." : "That's two bites. That's a booking.")
            ]
        }
        if fed >= long || t > 40 {
            end.start(5)
            return [.play(.good), .play(.giggle), .say("Dad", "Safe! All yours, poppet. ...She's dropped it.")]
        }
        return []
    }
    public var frame: Frame {
        var f = Frame()
        f.dad = Frame.Pose(-0.52, 0, -0.45, look ? 0.55 : 0.5, end.on ? "oops" : look ? "stand" : "lend")
        f.face = end.on ? "wow" : look ? "wow" : ""
        Acts.seat(&f, months, -0.05, -0.15, way: 0.15)
        f.mood = end.on || look ? "happy" : "amazed"
        let drop = end.left.map { Acts.ease((4.6 - $0) / 0.5) } ?? 0
        f.props = [
            Frame.Prop(
                "ricecake", 0.08 + drop * 0.05, Acts.mix(0.88, 0.03, drop), 0.22 + drop * 0.45, tip: drop > 0.9 ? 1.57 : 0.3,
                size: 1.2)
        ]
        for i in 0..<9 {
            let a = (Float(i) - 4) * 0.23 + Float(i % 2) * 0.05
            let ring: Float =
                end.on
                ? Acts.mix(0.95, 0.34 + Float(i % 3) * 0.12, drop)
                : Acts.mix(1.30 + Float(i % 3) * 0.20, 0.62 + Float(i % 3) * 0.12, near)
            let x = 0.1 + sinf(a) * ring * (end.on ? 1.4 : 0.9)
            let z = Float(0.30) + cosf(a) * ring * 0.85
            let to = atan2f(0.1 - x, 0.35 - z)
            // caught: each of them is looking at something else
            let shy = look && !end.on ? Float(i * 5 % 7) - 3 : 0
            let step = !look && !end.on ? abs(sinf(t * 9 + Float(i))) * 0.03 : 0
            f.props.append(
                Frame.Prop(
                    "pigeon", x, step, z, way: to + shy * 0.55,
                    tip: end.on ? abs(sinf(t * 7 + Float(i))) * 0.5 : look && i % 3 == 0 ? -0.35 : 0, size: 1.1))
        }
        f.eye = [0.1, 2.3, 4.9]
        f.aim = [0.02, 0.86, 0.3]
        f.lens = 46
        return f
    }
}

/// She's worked out the buckle. He does one up. She does one down.
public struct Buckles: Act {
    let months: Double, easy: Bool
    private var t: Float = 0, up = [false, false, false], done = 0, undo = 0, next: Float = 0, end = Curtain(), dice: Dice,
        lap: Float = 0
    init(_ months: Double, easy: Bool, seed: UInt64) {
        (self.months, self.easy) = (months, easy)
        dice = Dice(seed)
    }
    private static let parts = ["Left arm", "Right arm", "Middle"]
    private static let lines = [
        "That's one. That's... that was one.", "How? She hasn't even got thumbs yet. She's got thumbs.",
        "It's like putting a duvet cover on an octopus."
    ]
    public var over: Bool { end.over }
    public var quality: Double { max(0.4, 1 - Double(max(0, t - 12)) * 0.03) }
    public var best: Move? { end.on || lap < 0.35 ? nil : up.firstIndex(of: false).map { .tap($0) } }
    public var set: Backdrop { Acts.street(1) }
    public var panel: Panel {
        var p = Panel(end.on ? "All clicked in. She's checked yours, too." : "Do up all three, before she undoes them.")
        p.buttons = end.on ? [] : zip(Buckles.parts, up).map { $1 ? "" : $0 }
        p.meter = Double(up.filter { $0 }.count) / 3
        return p
    }
    public mutating func tap(_ i: Int) -> [Acts.Event] {
        guard !end.on, up.indices.contains(i), !up[i] else { return [] }
        up[i] = true
        lap = 0
        done += 1
        next = easy ? 2.4 : 1.7
        guard !up.contains(false) else { return [.play(.step)] }
        if undo < 3, t < 30 {  // she lets him think he's won
            next = 0.55
            return [.play(.step)]
        }
        end.start(4.6)
        return [.play(.good), .say("Dad", "Click. Click. Click. Checked twice. Nobody breathe.")]
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        t += dt
        lap += dt
        end.tick(dt)
        guard !end.on else { return [] }
        if lap > 7, let i = up.firstIndex(of: false) { return tap(i) }
        next -= dt
        guard next < 0, undo < 3, up.contains(true) else { return [] }
        let on = up.indices.filter { up[$0] }
        up[dice.pick(on)] = false
        undo += 1
        next = 2
        return [.play(.pop), .play(.giggle), .say("Dad", Buckles.lines[undo - 1])]
    }
    public var frame: Frame {
        var f = Frame()
        f.dad = Frame.Pose(-0.50, 0, -0.1, 0.8, end.on ? "cheer" : lap < 0.5 ? "reach" : "lend")
        f.face = end.on ? "glad" : undo > 0 && next > 1 ? "wow" : ""
        f.pram = Frame.Pose(0.12, 0, -0.05, 0.1, "")
        f.riding = true
        f.mood = "happy"
        f.gaze = sinf(t * 1.4) * 0.3
        let where3: [SIMD3<Float>] = [[0.24, 0.80, 0.34], [0.02, 0.80, 0.34], [0.13, 0.62, 0.42]]
        for i in 0..<3 {
            let wag = up[i] ? 0 : sinf(t * 9 + Float(i)) * 0.5
            f.props.append(Frame.Prop(up[i] ? "clipon" : "clipoff", where3[i].x, where3[i].y, where3[i].z, roll: wag, size: 1))
        }
        f.eye = [0.25, 1.65, 3.9]
        f.aim = [-0.04, 1.0, 0.05]
        f.lens = 43
        return f
    }
}
