import Foundation

extension Acts {
    /// The scene for what Dad has decided to do about something that went wrong, if it has one: what happened, a full stop, and his choice.
    static func trouble(_ id: String, months: Double, easy: Bool, seed: UInt64) -> (any Act)? {
        switch id {
        case "poo.table": Whiff(months, easy: easy)
        case "poo.bench", "smell.loo": Wipes(months, easy: easy)
        case "poo.parent": Borrow(months)
        case "nigel_back.grip": Lunge(months, baker: false, easy: easy)
        case "nigel_baker.grip": Lunge(months, baker: true, easy: easy)
        case "call_quick.take": Muted(months, easy: easy)
        case "call_camera.nod": Upstaged(months, easy: easy)
        case "call_share.present": Slides(months)
        case "phone.grip": Juggle(months, easy: easy)
        case "dummy.chase": Rummage(months, seed: seed)
        case "toy.back": Lookout(months)
        case "awake.rock": OneLeaf(months, easy: easy)
        case "shower.brolly": Brolly(months, easy: easy)
        case "pigeon.save": Footsteps(months, easy: easy)
        case "strap.catch": Buckles(months, easy: easy, seed: seed)
        case "clipboard.baby": Chat(months)
        case "no.wait": Sock()
        default: nil
        }
    }
    /// Everything that goes wrong in the street and is acted out.
    public static let troubles = [
        "poo.table", "poo.bench", "poo.parent", "nigel_back.grip", "nigel_baker.grip", "call_quick.take", "call_camera.nod",
        "call_share.present", "phone.grip", "dummy.chase", "toy.back", "awake.rock", "shower.brolly", "pigeon.save",
        "strap.catch", "clipboard.baby", "no.wait"
    ]
    /// Any old street, well away from the road.
    static func street(_ kind: Int = 0) -> Backdrop {
        var b = Backdrop()
        b.ground = .pave
        b.pieces = [.init(kind == 0 ? "terrace" : "towers", kind == 0 ? 0 : 8, 0, kind == 0 ? -17 : -55)]
        b.pieces.append(.init("street_lamp", -2.9, 0, -4.2))
        return b
    }
    static func green() -> Backdrop {
        var b = Backdrop()
        b.trees = park(-12)
        return b
    }
    /// The pram, with her in it, turned so that she can be seen.
    static func seat(_ f: inout Frame, _ months: Double, _ x: Float, _ z: Float, way: Float = 0.25) {
        f.pram = Frame.Pose(x, 0, z, months < 6 ? 1.2 : way, "")
        f.riding = true
    }
    /// Up in the air and down again, from one place to another.
    static func lob(_ a: SIMD3<Float>, _ b: SIMD3<Float>, _ u: Float, up: Float = 0.7) -> SIMD3<Float> {
        let k = max(0, min(1, u))
        return a + (b - a) * k + [0, 4 * up * k * (1 - k), 0]
    }
}

/// There's a queue for the changing table. It won't be there for long.
public struct Whiff: Act {
    let months: Double, easy: Bool
    private var t: Float = 0, u: Float = -0.3, gone: [Float] = [], misses = 0, slips = 0, end = Curtain(), wait: Float = 0
    init(_ months: Double, easy: Bool) { (self.months, self.easy) = (months, easy) }
    private static let crowd = [7, 3, 20, 10]
    private static let kind = [
        "Ooh, hello, little... oh. Oh! After you.", "No, no. After you. Please. Please.",
        "I don't need it now. I think I'm cured.",
        "I work here. I don't any more."
    ]
    private var hit: Bool { u > (easy ? 0.55 : 0.68) && u < 1.22 }
    public var over: Bool { end.over }
    public var quality: Double { max(0.35, 1 - Double(misses) * 0.15) }
    public var best: Move? { hit && u > 0.85 && !end.on ? .tap(0) : nil }
    public var set: Backdrop {
        var b = Backdrop()
        b.ground = .pave
        b.pieces = [.init("cabin", 0.62, 0, -4.6), .init("street_lamp", -2.3, 0, -3.4)]
        b.trees = Acts.park(-12)
        return b
    }
    public var panel: Panel {
        var p = Panel(end.on ? "Straight in. What lovely people." : "Tap when the whiff gets to them.")
        p.buttons = end.on ? [] : ["Excuse us"]
        p.meter = Double(gone.count) / 4
        return p
    }
    public mutating func tap(_ i: Int) -> [Acts.Event] {
        guard !end.on, wait <= 0 else { return [] }
        guard hit else {
            guard u > 0.1 else { return [] }
            misses += 1
            wait = 0.5
            return [
                .play(.poor),
                .say(
                    "Dad",
                    ["Not yet. It hasn't landed.", "Excuse us! Sorry. Early. Give it a second."][misses % 2])
            ]
        }
        return clear()
    }
    private mutating func clear() -> [Acts.Event] {
        let n = gone.count
        gone.append(0)
        u = -0.55
        slips = 0
        if gone.count == 4 { end.start(5) }
        return [.play(gone.count == 4 ? .good : .pop), .say("Somebody in the queue", Whiff.kind[n])]
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        t += dt
        wait = max(0, wait - dt)
        for i in gone.indices { gone[i] += dt }
        let was = end.left ?? 9
        end.tick(dt)
        if let l = end.left {
            return was > 2.4 && l <= 2.4 ? [.say("Dad", "Thank you! Sorry. Thank you. Don't breathe in.")] : []
        }
        u += dt * (easy ? 0.5 : 0.66)
        guard u > 1.4 else { return [] }
        slips += 1
        u = -0.3
        // nobody can hold their breath for ever
        if slips > 2 { return clear() }
        return [.play(.poor), .say("Dad", "It went past. It's coming round again.")]
    }
    private func spot(_ i: Int) -> SIMD3<Float> { [0.62, 0, -0.2 - Float(i) * 0.95] }
    public var frame: Frame {
        var f = Frame()
        let go = end.left.map { Acts.ease((3.2 - $0) / 2.9) } ?? 0
        let way: Float = go > 0 ? .pi - 0.35 : 0.5
        let x = Acts.mix(-0.72, 0.50, go)
        let z = Acts.mix(-0.55, -3.5, go)
        f.dad = Frame.Pose(x, 0, z, way, go > 0 && go < 1 ? "stroll" : "idle")
        f.dad.speed = go > 0 && go < 1 ? 1 : 0
        f.pram = Frame.Pose(x + sinf(way) * 0.95, 0, z + cosf(way) * 0.95, way, "")
        f.riding = true
        f.mood = "proud"
        f.face = end.on ? "glad" : ""
        for (i, seed) in Whiff.crowd.enumerated() {
            let p = spot(i)
            guard i < gone.count else {
                let near = i == gone.count && u > 0.7
                f.folk.append((seed, Frame.Pose(p.x, 0, p.z, near ? -0.5 : .pi - 0.3, near ? "hello" : "idle")))
                continue
            }
            let k = Acts.ease((gone[i] - 0.5) / 1.1)
            f.folk.append(
                (
                    seed,
                    Frame.Pose(
                        p.x + k * (0.42 + Float(i) * 0.16), 0, p.z - k * 0.2, k > 0 && k < 1 ? 1.57 : -0.5,
                        k > 0 && k < 1 ? "walk" : "hello", tip: k == 0 ? -0.14 : 0)
                ))
        }
        if !end.on, u > 0 {
            let to = spot(gone.count)
            let from: SIMD3<Float> = [-0.3, 0.95, 0.3]
            let q = from + (SIMD3(to.x, 1.5, to.z + 0.12) - from) * u
            f.props.append(
                Frame.Prop("whiff", q.x, q.y + sinf(t * 5) * 0.05, q.z, way: sinf(t * 2) * 0.4, size: 0.7 + u * 0.5))
        }
        f.eye = [-0.75, 1.95, 4.5]
        f.aim = [0.1, 0.95, -0.6]
        f.lens = 44
        return f
    }
}

/// One wipe should do it. It has never once been one wipe.
public struct Wipes: Act {
    let months: Double, easy: Bool
    private var t: Float = 0, used = 0, since: Float = 9, idle: Float = 0, end = Curtain(), extra = 0
    init(_ months: Double, easy: Bool) { (self.months, self.easy) = (months, easy) }
    private var all: Int { easy ? 10 : 14 }
    /// How many he thinks it'll take. He's always wrong.
    private var hoped: Int { used < 1 ? 1 : used < 3 ? 3 : used < 7 ? 7 : all }
    public var over: Bool { end.over }
    public var quality: Double { max(0.5, 1 - Double(max(0, t - 11)) * 0.03) }
    public var best: Move? { end.on || since < 0.45 ? nil : .tap(0) }
    public var set: Backdrop { Acts.green() }
    public var panel: Panel {
        var p = Panel(
            end.on ? "Clean as a whistle. The whistle was packed, too." : "Wipe \(used + 1) of \(hoped). One hand on her.")
        p.buttons = end.on ? [] : ["Wipe"]
        p.meter = Double(used) / Double(hoped)
        return p
    }
    public mutating func tap(_ i: Int) -> [Acts.Event] {
        guard !end.on, since > 0.25 else { return [] }
        used += 1
        (since, idle) = (0, 0)
        if used == all {
            end.start(6)
            return [.play(.good), .say("Dad", "Done! \(all) wipes. That's nearly a personal best.")]
        }
        switch used {
        case 1: return [.play(.step), .say("Dad", "One wipe. That should do it.")]
        case 3: return [.play(.step), .say("Dad", "Three. Nobody needs more than three.")]
        case 5: return [.play(.giggle), .say("Dad", "It's on her hat. How's it on her hat?")]
        case 7: return [.play(.poor), .say("Dad", "Pigeon down! It's all right, he's only being dramatic.")]
        case 10: return [.play(.step), .say("Dad", "There's one on my head, isn't there? Don't tell me.")]
        default: return [.play(.step)]
        }
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        t += dt
        since += dt
        idle += dt
        let was = end.left ?? 9
        end.tick(dt)
        if let l = end.left {
            if was > 3.2, l <= 3.2 { return [.play(.prr), .say("baby", "(prrrp)")] }
            if was > 1.9, l <= 1.9 { return [.play(.giggle), .say("Dad", "And there's the encore.")] }
            return []
        }
        return idle > 5 ? tap(0) : []
    }
    public var frame: Frame {
        var f = Frame()
        f.bea = Frame.Pose(-0.34, 0.05, 0.62, -.pi / 2, "lieup", tip: -1.5)
        f.spin = 0.25
        f.mood = end.left.map { $0 < 3.2 } ?? false ? "proud" : used == 7 ? "amazed" : "happy"
        f.dad = Frame.Pose(-0.1, 0, -0.10, 0.1, "floor")
        f.face = end.left.map { $0 < 3.2 && $0 > 1.9 } ?? false ? "wow" : end.on ? "glad" : ""
        f.pram = Frame.Pose(-1.05, 0, -1.3, 0.5, "")
        f.props = [
            Frame.Prop("mat", -0.02, 0, 0.62, way: .pi / 2),
            Frame.Prop("blanket", -0.12, 0.17, 0.80, tip: -1.45, size: 0.42)
        ]
        for i in 0..<used {  // over his shoulder they go
            let a = Float(i) * 2.4
            let r = 0.06 + 0.02 * Float(i % 5)
            let to: SIMD3<Float> = [0.72 + cosf(a) * r, 0.02 + Float(i) * 0.030, 0.12 + sinf(a) * r]
            if i == 9 {  // this one doesn't make it
                let u = used == 10 ? since / 0.5 : 1
                if u < 1 {
                    let p = Acts.lob([0, 0.45, 0.5], [-0.1, 1.0, -0.1], u, up: 0.5)
                    f.props.append(Frame.Prop("wipe", p.x, p.y, p.z, tip: u * 7, size: 1.2))
                } else {
                    f.props.append(Frame.Prop("wipe", 0, 0, 0, way: 0.4, size: 1.5, on: .dad))
                }
                continue
            }
            let u = i == used - 1 ? since / 0.5 : 1
            let p = Acts.lob([0, 0.45, 0.5], to, u, up: 0.6)
            f.props.append(Frame.Prop("wipe", p.x, p.y, p.z, way: a + u * 3, tip: u < 1 ? u * 6 : 0.12, size: 1.2))
        }
        if used >= 5 {  // somebody comes to see what all the fuss is about
            let down = used > 7 || used == 7 && since > 0.25
            let back = end.left.map { $0 < 2.6 } ?? false
            let near = used == 5 ? min(1, since / 0.6) : 1
            f.props.append(
                Frame.Prop(
                    "pigeon", 1.15 - near * 0.3, down && !back ? 0.09 : 0, 1.05, way: -1.0, roll: down && !back ? 1.5 : 0,
                    size: 1.3))
        }
        f.eye = [0.2, 1.7, 4.1]
        f.aim = [0.12, 0.46, 0.2]
        f.lens = 40
        return f
    }
}

/// All he has to do is ask. She says yes before he gets there, and then she can't stop.
public struct Borrow: Act {
    let months: Double
    private var t: Float = 0, nerve: Float = 0, asked = 0, yes: Float?, got: [Float] = [], end = Curtain(), idle: Float = 0
    init(_ months: Double) { self.months = months }
    private static let lent = ["mat", "nappy", "folded", "nappy", "jumper", "teddy"]
    private static let gifts = [
        "And nappies! Take nappies.", "And a blanket. Mine did it at a wedding.", "More nappies. It was my wedding.",
        "Spare jumper. It's yours. I've got nine.", "And Teddy. He's seen worse."
    ]
    private static let thanks = ["Thank you", "That's so kind", "No, really", "I couldn't", "Honestly", "Thank you again"]
    public var over: Bool { end.over }
    public var quality: Double { 1 }
    public var best: Move? { yes == nil ? .hold(true) : end.on || (got.last ?? 9) < 0.9 ? nil : .tap(0) }
    public var set: Backdrop { Acts.street() }
    public var panel: Panel {
        var p = Panel(
            end.on
                ? "All you had to do was ask."
                : yes == nil ? "Hold, and find your nerve." : "Say thank you. See what happens.")
        if yes == nil { p.hold = "Ask for help" } else if !end.on { p.buttons = [Borrow.thanks[min(5, got.count)]] }
        p.meter = yes == nil ? Double(min(1, nerve)) : Double(got.count) / 6
        return p
    }
    public mutating func tap(_ i: Int) -> [Acts.Event] {
        guard yes != nil, !end.on, (got.last ?? 9) > 0.5, got.count < 6 else { return [] }
        idle = 0
        got.append(0)
        let n = got.count
        if n == 6 {
            end.start(5)
            return [.play(.good), .say("Another parent", "Well done for asking. I cried in a lift.")]
        }
        return [.play(.pop), .say("Another parent", Borrow.gifts[n - 1])]
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        t += dt
        idle += dt
        end.tick(dt)
        for i in got.indices { got[i] += dt }
        if let y = yes {
            yes = y + dt
            return idle > 6 ? tap(0) : []
        }
        nerve += hand.down || t > 12 ? dt / 5.2 : 0
        if nerve >= 0.86 {
            yes = 0
            idle = 0
            return [.play(.good), .say("Another parent", "Yes! Whatever it is, yes. I can smell it from here.")]
        }
        let k = Int(nerve / 0.22)
        guard nerve > 0.02, k >= asked, k < 4 else { return [] }
        asked = k + 1
        return [
            .say(
                "Dad", ["Er.", "Hello! Sorry. Hello. Sorry.", "It's a lovely pram. Is it a pram?", "I wonder if you could..."][k])
        ]
    }
    public var frame: Frame {
        var f = Frame()
        let arms = !got.isEmpty
        f.dad = Frame.Pose(-0.34, 0, -0.45, arms ? 0.35 : 0.75, arms ? "bowl" : yes != nil ? "cheer" : "shy")
        f.face = got.count > 3 ? "wow" : yes != nil ? "glad" : ""
        Acts.seat(&f, months, months < 6 ? -0.30 : -0.42, 0.85, way: 0.35)
        f.mood = "proud"
        f.folk = [(13, Frame.Pose(0.62, 0, -0.55, -0.75, yes != nil ? "hello" : "idle"))]
        let w = f.dad.way
        var h: Float = 1.02
        for (i, age) in got.enumerated() {
            let n = Borrow.lent[i]
            let tall: Float = n == "mat" ? 0.03 : n == "nappy" ? 0.085 : n == "teddy" ? 0.1 : 0.10
            let at: SIMD3<Float> = [f.dad.x + sinf(w) * 0.37, h, f.dad.z + cosf(w) * 0.37]
            let p = Acts.lob([0.5, 1.1, -0.3], at, age / 0.55, up: 0.45)
            let wob = end.on ? 0 : sinf(t * 3 + Float(i)) * 0.012 * Float(i)
            f.props.append(
                Frame.Prop(
                    n, p.x + wob, p.y, p.z, way: n == "mat" ? w + .pi / 2 : w, tip: age < 0.55 ? age * 11 : 0,
                    size: n == "mat" ? 0.62 : n == "nappy" ? 1.35 : 1.1))
            h += tall
        }
        f.eye = [0.1, 1.75, 4.2]
        f.aim = [0.02, 0.98, -0.1]
        f.lens = 42
        return f
    }
}
