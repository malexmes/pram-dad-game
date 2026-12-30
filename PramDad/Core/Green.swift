import Foundation

/// Teapot Green, the playground of the last day. It is made up, and so is everything in it. This file holds who is where and what they do.
/// No drawing, so that it can be tested. She runs ahead by herself, and nothing starts until Dad is beside her.
public struct Green {
    /// Somebody's place: metres from the middle of the lawn, with the gate at +z. `tip` leans them forward.
    public struct Pose: Equatable {
        public var x: Float, y: Float, z: Float, way: Float, clip: String
        public var tip: Float = 0, speed: Float = 0, hidden = false
        public init(_ x: Float, _ y: Float, _ z: Float, _ way: Float, _ clip: String, tip: Float = 0) {
            (self.x, self.y, self.z, self.way, self.clip, self.tip) = (x, y, z, way, clip, tip)
        }
        public var spot: Spot { Spot(Double(x), Double(z)) }
        func far(_ o: Spot) -> Float { Float(spot.far(o)) }
    }
    public enum Thing: String, CaseIterable { case egg, toast, gate, teapot, lemon, spoon, jelly, swing, home }
    public enum Act {
        case hop(Float)
        case on, look, found, lead, climb, slide, still, spin, down, up
        case push(Float)
        case wobble, share, talk, carry
    }
    /// One press of the button: what it says, where Dad stands for it, what happens and how long it takes.
    public struct Step {
        public let label: String, act: Act, secs: Float, dad: Spot, clip: String, who: String, line: String
        init(
            _ label: String, _ act: Act, _ secs: Float, _ x: Double, _ z: Double, _ clip: String, _ who: String, _ line: String
        ) {
            (self.label, self.act, self.secs, dad, self.clip, self.who, self.line) = (
                label, act, secs, Spot(x, z), clip, who, line
            )
        }
    }
    public struct Turn {
        public let thing: Thing, call: String, hint: String, at: Spot, steps: [Step], end: String
    }
    public enum Mode: Equatable { case run, slip, wait, act, off, over }
    public enum Event: Equatable {
        case say(String, String)
        case pop, giggle, good, over
    }
    public enum Role { case swing, runner, spoon, lemon, slider }
    public struct Kid {
        public var pose: Pose, role: Role
        var goal = Spot(0, 0), left: Float = 0, pace: Float, stage = 0, seat: Float = 0
    }
    public struct Grown { public let at: Spot, way: Float, clip: String }

    public private(set) var n = 0, k = 0, mode = Mode.run, t: Float = 0
    public private(set) var bea = Pose(0.7, 0, 11.2, .pi, "stand"), kids: [Kid] = []
    public private(set) var dad = Pose(-0.4, 0, 11.6, .pi, "stand")
    public private(set) var lemon: Float = 0, tilt: Float = 0.2, swing: Float = 0, other: Float = 0, squash: Float = 0,
        wobble: Float = 0
    /// How long she has stood and waited for Dad, in seconds.
    public private(set) var away: Float = 0
    private var from = Pose(0, 0, 0, 0, "stand"), dadFrom = Pose(0, 0, 0, 0, "stand"), clock: Float = 0, amp: Float = 0,
        beat: Float = 0,
        lemonFrom: Float = 0, chat: Float = 9, quiet: Float = 0, dice: Dice, called = false, heard: [Int] = []

    public init(seed: UInt64, kids count: Int = 8) {
        dice = Dice(seed)
        let all: [Role] = [.swing, .runner, .runner, .spoon, .lemon, .slider, .runner, .lemon]
        for (i, r) in all.prefix(max(0, min(8, count))).enumerated() {
            let a = Green.open[i % Green.open.count]
            var kid = Kid(
                pose: Pose(Float(a.x), 0, Float(a.z), Float(i), "stand"), role: r, goal: a, pace: 1.7 + Float(i % 3) * 0.25)
            kid.seat = i == 4 ? 2.1 : 4.2
            kids.append(kid)
        }
        seats()
    }
    public var turn: Turn { Green.turns[min(n, Green.turns.count - 1)] }
    public var step: Step { turn.steps[min(k, turn.steps.count - 1)] }
    public var done: Int { min(n, Green.turns.count - 1) }
    /// The button is there when Dad is where he needs to be.
    public var near: Bool {
        mode == .wait && (Float(dad.spot.far(step.dad)) < 1.7 || (!bea.hidden && dad.far(bea.spot) < 2.1))
    }
    /// Where the player should be going.
    public var target: Spot { mode == .wait && (bea.hidden || dad.far(bea.spot) < 4) ? step.dad : bea.spot }
    /// Nobody can fail. A dad who keeps up gets a little more for it.
    public var quality: Double { max(0.72, 1 - Double(away) / 400) }

    public mutating func tap() -> [Event] {
        guard near else { return [] }
        mode = .act
        t = 0
        from = bea
        dadFrom = dad
        lemonFrom = lemon
        if case .push(let a) = step.act { (amp, beat) = (a, amp > 0.01 ? beat : 0) }
        quiet = 3.6
        return [.pop, .say(step.who, step.line)]
    }

    /// `me` and `way` are where the player has walked Dad to. They are ignored while he is helping.
    public mutating func tick(_ dt: Float, me: Spot, way: Float, speed: Float) -> [Event] {
        clock += dt
        t += dt
        chat -= dt
        quiet -= dt
        var out: [Event] = []
        if mode != .act && mode != .off {
            dad = Pose(Float(me.x), Green.height(me), Float(me.z), way, "stand")
            dad.speed = speed
        }
        things(dt)
        switch mode {
        case .run: out += run(dt)
        case .slip:
            let to = Green.hide
            Green.walk(&bea, to: to, 1.2, dt, straight: true)
            if bea.far(to) < 0.12 {
                bea.way = .pi / 2
                mode = .wait
                t = 0
                out.append(.giggle)
            }
        case .wait:
            wait(dt)
            if !near { away += dt }
        case .act:
            helping(dt)
            if t >= step.secs { out += next() }
        case .off:
            leave(dt)
            if t >= (turn.thing == .swing ? 2.4 : 0.9) { out += on() }
        case .over: break
        }
        crowd(dt)
        if chat < 0, quiet < 0, mode != .over {
            chat = 15
            out.append(overheard())
        }
        return out
    }

    // MARK: Bea

    private mutating func run(_ dt: Float) -> [Event] {
        var out: [Event] = []
        if !called && t > 0.7 {
            called = true
            quiet = 3
            out.append(.say("baby", turn.call))
        }
        // she never gets far: when he falls behind she stops, turns round and waits
        if dad.far(bea.spot) > (bea.clip == "stand" ? 6.5 : 9) {
            bea.clip = "stand"
            bea.speed = 0
            away += dt
            Green.face(&bea, dad.spot, dt)
            return out
        }
        guard called else { return out }
        Green.walk(&bea, to: turn.at, turn.thing == .home ? 1.1 : 2.0, dt)
        if bea.far(turn.at) < 0.25 {
            mode = turn.thing == .toast ? .slip : .wait
            t = 0
        }
        return out
    }
    private mutating func wait(_ dt: Float) {
        bea.speed = 0
        switch turn.thing {
        case .toast: bea.clip = "hop"
        case .teapot where bea.hidden: break
        case .teapot, .egg, .jelly, .gate, .home:
            if k == 0 || turn.thing == .teapot {
                bea.clip = "up"
                Green.face(&bea, dad.spot, dt)
            } else {
                rest()
            }
        case .lemon, .spoon, .swing:
            if k == 0 || turn.thing == .lemon && k == 1 {
                bea.clip = "up"
                Green.face(&bea, dad.spot, dt)
            } else {
                rest()
            }
        }
    }
    /// Sitting or standing on whatever it is, while it moves.
    private mutating func rest() { if let p = seat { bea = p } }
    private var seat: Pose? {
        switch turn.thing {
        case .egg: return Pose(-8.45, 0.61 - squash * 0.3, -3, .pi / 2, "stand")
        case .spoon: return Green.board(tilt, 2.1, "slide")
        case .lemon: return Green.wheel(lemon, "slide")
        case .swing: return Green.cup(swing, 9.2)
        case .jelly: return Pose(0.9, 0, 4.6, -2.0, "hop")
        case .home: return Pose(0.6, 0, 11.2, .pi, "stand")
        default: return nil
        }
    }
    private mutating func helping(_ dt: Float) {
        let s = step
        let u = min(1, t / s.secs)
        // Dad gets into place first, in half a second, and looks at her
        let q = Green.ease(min(1, t / 0.5))
        dad.x = dadFrom.x + (Float(s.dad.x) - dadFrom.x) * q
        dad.z = dadFrom.z + (Float(s.dad.z) - dadFrom.z) * q
        dad.y = Green.height(dad.spot)
        dad.clip = q < 1 && dadFrom.far(s.dad) > 0.3 ? "stroll" : s.clip
        dad.speed = dad.clip == "stroll" ? 1.3 : 0
        Green.face(&dad, bea.spot, dt * 1.5)
        bea.speed = 0
        switch s.act {
        case .on: if let to = seat { lift(to, u) }
        case .hop(let high):
            let a = abs(sinf(t * 4.2)) * high * min(1, (s.secs - t) * 2)
            squash = max(0, 0.16 - a) * min(1, t * 4)
            bea = Pose(-8.45, 0.61 + a - squash * 0.3, -3, .pi / 2, "hop")
        case .look:
            Green.face(&dad, Spot(s.dad.x, s.dad.z - 2), dt * 2)
            bea.clip = "hop"
        case .found: Green.walk(&bea, to: turn.at, 1.5, dt, straight: true)
        case .lead:
            let z = 13.0 - 5.0 * Green.ease(max(0, u - 0.1) / 0.9)
            let going = u > 0.12 && u < 0.97
            bea = Pose(0, 0, z, .pi, going ? "hold" : "up")
            bea.speed = going ? 1.1 : 0
            dad = Pose(-0.5, 0, z + 0.05, .pi, going ? "stroll" : "lend")
            dad.speed = bea.speed
        case .climb:
            let a = 4.6 - 2.2 * u
            bea = Pose(-0.7071 * a, max(0, min(1, (4.2 - a) / 1.54)), -8.5 + 0.7071 * a, 2.356, "climb")
            bea.speed = 0.5
            bea.hidden = u > 0.97
        case .slide:
            bea = Green.chute(max(0, t - 0.5) / (s.secs - 1.1))
            bea.hidden = t < 0.5
        case .still:
            let stop = Float.pi + 2 * .pi * ((lemonFrom + 0.6 - .pi) / (2 * .pi)).rounded(.up)
            lemon = lemonFrom + (stop - lemonFrom) * (1 - (1 - u) * (1 - u))
            bea.clip = "up"
        case .spin:
            let was = lemon
            lemon = lemonFrom + 2 * .pi * Green.ease(u)
            rest()
            // he walks round beside her, all the way
            dad = Pose(8.6 + cosf(lemon) * 2.15, 0, 1.4 + sinf(lemon) * 2.15, -lemon, "stroll")
            dad.speed = max(0, lemon - was) / max(0.001, dt) * 2.15
            if dad.speed < 0.2 { dad.clip = "lend" }
        case .down, .up, .push, .wobble: rest()
        case .share: bea = Pose(0.9, 0, 4.6, -0.43, "up")
        case .talk: bea = Pose(0.6, 0, 11.2, .pi, "stand")
        case .carry:
            lift(Pose(dad.x + sinf(dad.way) * 0.34, 0.74, dad.z + cosf(dad.way) * 0.34, dad.way + .pi, "play"), min(1, u * 1.5))
        }
    }
    private mutating func next() -> [Event] {
        let end = turn.steps.count
        k += 1
        t = 0
        if k < end {
            mode = .wait
            if turn.thing == .teapot, !bea.hidden { mode = .run }  // back to the steps, for another go
            return [.giggle]
        }
        if turn.thing == .home {
            mode = .over
            return [.over]
        }
        quiet = 3.6
        from = bea
        mode = .off
        return [.good, .giggle, .say("Dad", turn.end)]
    }
    /// Down again, into Dad's arms and on to the grass.
    private mutating func leave(_ dt: Float) {
        amp = max(0, amp - dt * 0.3)
        let stay: Float = turn.thing == .swing ? 1.4 : 0
        if t < stay {
            rest()
            from = bea
            return
        }
        switch turn.thing {
        case .egg, .lemon, .spoon, .swing:
            lift(Pose(Float(turn.at.x), 0, Float(turn.at.z), bea.way, "stand"), min(1, (t - stay) / 0.9))
        default: bea.clip = "stand"
        }
        bea.speed = 0
    }
    private mutating func on() -> [Event] {
        n += 1
        k = 0
        t = 0
        mode = .run
        called = false
        bea.y = 0
        bea.tip = 0
        return []
    }
    /// Up in his arms, over and down.
    private mutating func lift(_ to: Pose, _ u: Float) {
        let q = Green.ease(max(0, min(1, (u - 0.25) / 0.65)))
        func m(_ a: Float, _ b: Float) -> Float { a + (b - a) * q }
        var p = Pose(m(from.x, to.x), m(from.y, to.y) + sinf(q * .pi) * 0.35, m(from.z, to.z), 0, q > 0.7 ? to.clip : "up")
        p.way = from.way + Steer.wrap(to.way - from.way) * q
        p.tip = m(from.tip, to.tip)
        bea = p
    }

    // MARK: what moves

    private mutating func things(_ dt: Float) {
        beat += dt
        let mine = mode == .act || mode == .wait || mode == .off
        let aboard = mine && k > 0
        // the lemon goes round at less than a walk, and stops for anybody getting on
        if !(turn.thing == .lemon && mine) || mode == .wait && k == 0 { lemon += dt * 0.5 }
        var want: Float = 0.2  // the other child is on the low end until she sits down
        if turn.thing == .spoon, mode == .act {
            switch step.act {
            case .down: want = -0.2
            case .up: want = 0.2 * cosf(t * 2.4)
            default: break
            }
        } else if turn.thing == .spoon, aboard {
            want = k == 2 ? -0.2 : 0.2
        }
        tilt += (want - tilt) * min(1, dt * 4)
        if turn.thing != .swing || !aboard { amp = max(0, amp - dt * 0.2) }
        swing = -amp * sinf(beat * 2.2)
        other = -0.3 * sinf(clock * 2.2 + 1)
        if turn.thing != .egg || mode != .act { squash = max(0, squash - dt) }
        var shake = 0.012 * sinf(clock * 5)
        if turn.thing == .jelly, mode == .act { shake = 0.09 * sinf(t * 11) * max(0, 1 - t / step.secs) }
        wobble = shake
    }

    // MARK: getting about

    /// Everything that anybody has to walk round, as circles that never touch each other.
    static let round: [(at: Spot, r: Double)] = [
        (Spot(1.1, -7), 5.35), (Spot(-9, -3), 2.5), (Spot(10.1, -8), 2.6), (Spot(8.6, 1.4), 2.0), (Spot(-7.3, 6.4), 3.1),
        (Spot(5.2, 8.2), 2.9), (Spot(-1.15, 3.85), 1.8), (Spot(-3.9, 11.9), 1.4), (Spot(4.5, 12.2), 0.8), (Spot(7.7, -2.9), 0.75),
        (Spot(1.7, 10.4), 0.8)
    ]
    static let hide = Spot(-6.775, 6.4)
    static let open: [Spot] = [
        Spot(0, 0), Spot(-4, 1), Spot(4, 3.5), Spot(-11.5, 1.5), Spot(12, 5), Spot(-1, 8.5), Spot(5.6, -1.4), Spot(-6, -7.6),
        Spot(-12, 4), Spot(2, 6), Spot(-4, -1.2)
    ]
    /// The way to go next: straight there, or along the edge of whatever is in between.
    public static func ahead(_ p: Spot, _ goal: Spot) -> Float {
        var g = goal
        // beside a thing, but on its other side: round the outside first, then in
        for c in round where g.far(c.at) < c.r - 0.05 {
            let out = atan2(g.x - c.at.x, g.z - c.at.z)
            let off = Double(Steer.wrap(Float(atan2(p.x - c.at.x, p.z - c.at.z) - out)))
            if abs(off) > 0.2 && p.far(goal) > 1 { g = Spot(c.at.x + sin(out) * (c.r + 0.1), c.at.z + cos(out) * (c.r + 0.1)) }
        }
        let (gx, gz) = (g.x - p.x, g.z - p.z)
        let far = max(0.001, (gx * gx + gz * gz).squareRoot())
        var best = far
        var way = atan2(gx, gz)
        for c in round where g.far(c.at) >= c.r - 0.05 {
            let (x, z) = (c.at.x - p.x, c.at.z - p.z)
            let along = (x * gx + z * gz) / far
            let side = (x * gz - z * gx) / far  // above zero: it is on the right-hand side of the line
            guard along > 0, along - c.r < best, abs(side) < c.r else { continue }
            let d = max(0.001, (x * x + z * z).squareRoot())
            let turn = d > c.r + 0.05 ? asin(min(1, (c.r + 0.1) / d)) : 1.75
            // the swings have the fence on one side: there is only one way round them
            let left = c.r == 2.6 && p.x > 9 ? c.at.z > p.z : side >= 0
            way = atan2(x, z) + (left ? -turn : turn)
            best = max(0, along - c.r)
        }
        return Float(way)
    }
    static func inside(_ p: Spot) -> Bool { p.x * p.x / (15.7 * 15.7) + p.z * p.z / (13.7 * 13.7) <= 1 }
    private static func walk(_ p: inout Pose, to g: Spot, _ pace: Float, _ dt: Float, straight: Bool = false) {
        let left = p.far(g)
        guard left > 0.02 else {
            p.speed = 0
            return
        }
        let want = straight ? Float(atan2(g.x - Double(p.x), g.z - Double(p.z))) : Green.ahead(p.spot, g)
        p.way += Steer.wrap(want - p.way) * min(1, dt * 9)
        let v = min(pace, max(0.5, left * 2.5))
        let l = min(left, v * dt)
        p.x += sinf(want) * l
        p.z += cosf(want) * l
        (p.y, p.tip, p.speed, p.hidden) = (0, 0, v, false)
        p.clip = v > 1.6 ? "dash" : "toddle"
    }
    private static func face(_ p: inout Pose, _ s: Spot, _ dt: Float) {
        let d = Float(atan2(s.x - Double(p.x), s.z - Double(p.z)))
        if p.far(s) > 0.05 { p.way += Steer.wrap(d - p.way) * min(1, dt * 7) }
    }
    static func ease(_ x: Float) -> Float { x * x * (3 - 2 * x) }
    /// The white of the egg is soft and as high as a doorstep.
    public static func height(_ p: Spot) -> Float { 0.2 * ease(max(0, min(1, (2.35 - Float(p.far(Spot(-9, -3)))) / 0.3))) }

    // MARK: places to sit

    static func board(_ tilt: Float, _ x: Float, _ clip: String) -> Pose {
        let y: Float = x > 0 ? 0.12 : 0
        return Pose(
            5.2 + x * cosf(tilt) - y * sinf(tilt), 0.62 + x * sinf(tilt) + y * cosf(tilt), 8.2, x > 0 ? -.pi / 2 : .pi / 2, clip,
            tip: x > 0 ? tilt : -tilt)
    }
    static func wheel(_ a: Float, _ clip: String) -> Pose {
        Pose(8.6 + cosf(a) * 0.98, 0.34, 1.4 + sinf(a) * 0.98, atan2f(-cosf(a), -sinf(a)), clip)
    }
    static func cup(_ a: Float, _ x: Float) -> Pose { Pose(x, 2.5 - 2.03 * cosf(a), -8 - 2.03 * sinf(a), 0, "play", tip: a) }
    /// The inside of the spout, from the dark end to the grass.
    private static let spout: [SIMD3<Float>] = [
        [2.05, 1.47, -7.15], [2.37, 1.5, -6.92], [2.64, 1.47, -6.73], [2.89, 1.39, -6.55], [3.16, 1.27, -6.36],
        [3.49, 1.08, -6.12], [3.82, 0.86, -5.88], [4.14, 0.67, -5.65], [4.43, 0.49, -5.43], [4.72, 0.35, -5.21],
        [4.99, 0.28, -5.01], [5.24, 0.26, -4.83], [5.5, 0.24, -4.65]
    ]
    static func chute(_ u: Float) -> Pose {
        let q = max(0, min(1, u))
        let f = q * (0.55 + 0.45 * q) * Float(spout.count - 1)
        let i = min(spout.count - 2, Int(f))
        let (a, b) = (spout[i], spout[i + 1])
        let p = a + (b - a) * (f - Float(i))
        let d = b - a
        return Pose(
            p.x, p.y + 0.05, p.z, atan2f(d.x, d.z), "slide", tip: atan2f(-d.y, (d.x * d.x + d.z * d.z).squareRoot()))
    }

    // MARK: everybody else

    /// The other grown-ups. There is one beside every child who is on something.
    public static let grown: [Grown] = [
        Grown(at: Spot(11, -9.65), way: 0, clip: "idle"), Grown(at: Spot(1.7, 10.4), way: 2.1, clip: "idle"),
        Grown(at: Spot(12.3, 2.4), way: -1.8, clip: "idle"), Grown(at: Spot(7.7, -2.9), way: -2.2, clip: "idle"),
        Grown(at: Spot(4.5, 12.2), way: 2.9, clip: "hello"), Grown(at: Spot(-3.0, 12.42), way: .pi, clip: "sit")
    ]
    private mutating func seats() {
        for i in kids.indices {
            switch kids[i].role {
            case .swing: kids[i].pose = Green.cup(other, 11)
            case .spoon: kids[i].pose = Green.board(tilt, -2.45, "slide")
            case .lemon: kids[i].pose = Green.wheel(lemon + kids[i].seat, "slide")
            default: break
            }
        }
    }
    private mutating func crowd(_ dt: Float) {
        seats()
        let first = kids.firstIndex { $0.role == .runner }
        let snack = turn.thing == .jelly && k == 1 && mode == .act
        for i in kids.indices where kids[i].role == .runner || kids[i].role == .slider {
            var c = kids[i]
            if c.role == .slider, slide(&c, dt) {
                kids[i] = c
                continue
            }
            c.left -= dt
            if snack {  // word gets round about the rice cakes
                let a = Double(i) * 1.3 + 0.4
                c.goal = Spot(0.2 + cos(a) * 1.5, 6.1 + sin(a) * 0.8)
            } else if let first, i > first, c.role == .runner, i == first + 1 {
                c.goal = kids[first].pose.spot  // a game of tag. Nobody has ever caught anybody
            }
            let near: Float = snack ? 0.4 : c.goal == kids[first ?? 0].pose.spot && i != first ? 1.1 : 0.4
            if c.pose.far(c.goal) < near {
                if c.left < 0 && !snack {
                    c.goal = dice.pick(Green.open)
                    c.left = 0
                } else {
                    c.pose.speed = 0
                    c.pose.clip = snack ? "up" : i % 2 == 0 ? "hop" : "stand"
                    if snack { Green.face(&c.pose, bea.spot, dt) }
                }
            } else {
                Green.walk(&c.pose, to: c.goal, c.pace, dt)
                c.left = 1.5 + Float(dice.unit()) * 2.5
            }
            apart(&c.pose, i)
            kids[i] = c
        }
    }
    /// Up the steps, through the pot, down the spout and round again. Never while it is her turn.
    private mutating func slide(_ c: inout Kid, _ dt: Float) -> Bool {
        let foot = Spot(-3.25, -5.25)
        c.left += dt
        switch c.stage {
        case 0:
            if turn.thing == .teapot || n > 0 && Green.turns[n - 1].thing == .teapot && mode == .run && t < 2 { return false }
            Green.walk(&c.pose, to: foot, c.pace, dt)
            if c.pose.far(foot) < 0.3 { (c.stage, c.left) = (1, 0) }
        case 1:
            let a = 4.6 - c.left * 0.62
            c.pose = Pose(-0.7071 * a, max(0, min(1, (4.2 - a) / 1.54)), -8.5 + 0.7071 * a, 2.356, "climb")
            c.pose.speed = 0.62
            if a < 2.45 { (c.stage, c.left) = (2, 0) }
        case 2:
            c.pose.hidden = true
            if c.left > 1.5 { (c.stage, c.left) = (3, 0) }
        default:
            c.pose = Green.chute(c.left / 1.7)
            if c.left > 2.3 {
                c.pose = Pose(6.0, 0, -4.2, 0.9, "stand")
                (c.stage, c.left) = (0, 0)
            }
        }
        return true
    }
    /// Nobody runs into anybody. Children give way to Bea and to Dad, and everybody stays on the grass.
    private func apart(_ p: inout Pose, _ i: Int) {
        func from(_ o: Pose, _ r: Float) {
            guard !o.hidden, o.y < 0.3 else { return }
            let (x, z) = (p.x - o.x, p.z - o.z)
            let d = (x * x + z * z).squareRoot()
            guard d < r else { return }
            if d < 0.01 {
                p.x += 0.02
                return
            }
            p.x += x / d * (r - d) * 0.3
            p.z += z / d * (r - d) * 0.3
        }
        from(bea, 0.75)
        from(dad, 0.85)
        for (j, o) in kids.enumerated() where j != i { from(o.pose, 0.6) }
        for c in Green.round where Float(p.spot.far(c.at)) < Float(c.r) - 0.1 {
            let d = max(0.01, Float(p.spot.far(c.at)))
            let out = (Float(c.r) - 0.1 - d) * 0.3
            p.x += (p.x - Float(c.at.x)) / d * out
            p.z += (p.z - Float(c.at.z)) / d * out
        }
        if !Green.inside(p.spot) {
            p.x *= 0.99
            p.z *= 0.99
        }
    }
    private mutating func overheard() -> Event {
        let all = Array(Green.chatter.indices).filter { !heard.contains($0) }
        let i = dice.pick(all.isEmpty ? Array(Green.chatter.indices) : all)
        heard.append(i)
        return .say(Green.chatter[i].0, Green.chatter[i].1)
    }

    /// For the tests and the test player: anything that must never happen.
    public var faults: [String] {
        var f: [String] = []
        if !Green.inside(bea.spot) { f.append("she is over the fence") }
        for c in kids where !Green.inside(c.pose.spot) { f.append("a child is over the fence") }
        var reach: Float = 2.6
        if case .slide = step.act, turn.thing == .teapot { reach = 5.8 }  // he is at the bottom, with his arms out
        if bea.y > 0.05, !bea.hidden, dad.far(bea.spot) > reach { f.append("she is up on something and Dad isn't there") }
        if turn.thing == .swing, amp > 0.4 { f.append("the swing is too high") }
        return f
    }
}
