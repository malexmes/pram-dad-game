import Foundation

// MARK: no

/// Five snacks, five kinds of no. There is a sixth snack, and he is eating it.
public struct Snack: Act {
    private var t: Float = 0, refused: Set<Int> = [], now = -1, clock: Float = 9, end = Curtain(), said: Float = 1, hint = 0,
        bite: Float = 0
    static let snacks: [(id: String, name: String, no: String, dad: String, clip: String)] = [
        ("banana", "Banana", "No.", "A clear no. Good. We know where we are.", "stand"),
        ("ricecake", "Rice cake", "No no no.", "Three nos. That's one each, and one for the pigeon.", "flat"),
        ("raisins", "Raisins", "Not that one.", "They're all that one. It's a box.", "up"),
        ("cheese", "Cheese", "It's looking at me.", "It isn't. Is it? It is a bit.", "hop"),
        ("pear", "Pear", "(lies down)", "She's gone under the bench. With dignity.", "sulk")
    ]
    public var over: Bool { end.over }
    public var quality: Double { min(1, max(0.7, 1.12 - Double(refused.count) * 0.06)) }
    public var best: Move? {
        guard !end.on, clock > 1.3 else { return nil }
        return .tap(refused.count >= 5 ? 5 : (0..<5).first { !refused.contains($0) } ?? 5)
    }
    public var set: Backdrop {
        var b = Backdrop()
        b.ground = .pave
        b.trees = Acts.park(-10)
        b.pieces = [.init("park_bench", -0.3, 0, -0.75, way: .pi), .init("street_lamp", 3.2, 0, -4)]
        return b
    }
    public var panel: Panel {
        var p = Panel(
            end.on
                ? "Yes! It's the one you're eating."
                : refused.count >= 3 ? "She keeps looking at your bun." : "What does she fancy? Tap one.")
        p.buttons =
            end.on
            ? []
            : Snack.snacks.enumerated().map { refused.contains($0) ? "" : $1.name } + (refused.count >= 3 ? ["Your bun"] : [])
        p.meter = Double(refused.count) / 5
        return p
    }
    public mutating func tap(_ i: Int) -> [Acts.Event] {
        guard !end.on, clock > 0.9 else { return [] }
        if i == 5 {
            guard refused.count >= 3 else { return [] }
            end.start(5)
            return [.play(.good), .play(.giggle), .say("baby", "Mine. Mmm. Mine.")]
        }
        guard (0..<5).contains(i), !refused.contains(i) else { return [] }
        refused.insert(i)
        now = i
        clock = 0
        said = 1.35
        return [.play(.poor), .say("baby", Snack.snacks[i].no)]
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        t += dt
        clock += dt
        end.tick(dt)
        if end.on {
            if (end.left ?? 0) < 3.2, said != -9 {
                said = -9
                return [.say("Dad", "Of course. Enjoy it. I'll have the pear.")]
            }
            return []
        }
        if said > 0 {
            said -= dt
            if said <= 0, now >= 0 { return [.say("Dad", Snack.snacks[now].dad)] }
        }
        if clock > 14 { return tap(refused.count >= 5 ? 5 : (0..<5).first { !refused.contains($0) } ?? 5) }
        return []
    }
    public var frame: Frame {
        var f = Frame()
        f.dad = Frame.Pose(-0.40, 0, -0.62, 0.2, "sit")
        let fresh = now >= 0 && clock < 2.6
        f.bea = Frame.Pose(0.30, 0, 0.12, -0.25, end.on ? "play" : fresh ? Snack.snacks[now].clip : "stand")
        f.mood = end.on ? "happy" : fresh ? (now == 4 ? "crying" : "sad") : refused.count >= 3 ? "amazed" : "calm"
        f.gaze = end.on ? 0 : fresh ? 0.75 * sinf(clock * 7) * max(0, 1 - clock / 1.6) : refused.count >= 3 ? 0.6 : 0
        for (i, s) in Snack.snacks.enumerated() {
            if refused.contains(i) {
                let k = min(1, i == now ? clock * 2.2 : 1)
                f.props.append(
                    Frame.Prop(
                        s.id, Acts.mix(0.15, 0.22 + Float(i % 3) * 0.2, k), sinf(k * .pi) * 0.6 + 0.02,
                        Acts.mix(0.42, 1.55 + Float(i / 3) * 0.25, k), way: k * 5, tip: i == now ? k * 2.4 * (1 - k) * 4 : 0,
                        size: 1.6))
            } else {
                f.props.append(Frame.Prop(s.id, Float(i) * 0.22 - 0.46, 0.02, 0.92, way: 0.3, size: 1.6))
            }
        }
        f.props.append(Frame.Prop("rug", 0, 0, 0.95, size: 0.5))
        if end.on {
            f.props.append(Frame.Prop("bun", 0.26, 0.53, 0.32, way: -0.3, size: 1.3))
        } else {
            f.props.append(Frame.Prop("bun", -0.33, 1.0, -0.22, way: 0.2, size: 1.35))
        }
        f.pram = Frame.Pose(1.15, 0, -1.7, -0.5, "")
        f.eye = [0.15, 1.7, 4.3]  // room for six buttons
        f.aim = [0.04, 0.38, 0]
        f.lens = 44
        return f
    }
}

// MARK: a sock

/// Big feelings. Every button makes it worse. The answer is to put the thumb down, sit with her and wait.
public struct Sock: Act {
    private var t: Float = 0, calm: Float = 0, quiet: Float = 0, loud: Float = 1, tries = 0, near: Float = 0, end = Curtain(),
        used: Set<Int> = [], said: Float = 3, told = false,
        spoke = 0
    static let fixes: [(name: String, hers: String, his: String)] = [
        ("Reason with her", "NO WORDS!", "I explained it. I had three good points. She's louder."),
        ("Offer a biscuit", "NO BISCUIT! Biscuit! NO!", "It's in two pieces now. That's my fault, too."),
        ("Do the funny walk", "NO WALK!", "A jogger laughed. She didn't. Nor did I, really.")
    ]
    public var over: Bool { end.over }
    public var quality: Double { max(0.55, 1 - Double(tries) * 0.08) }
    public var best: Move? { nil }  // that is the whole point
    public var set: Backdrop {
        var b = Backdrop()
        b.trees = Acts.park(-12)
        b.pieces = [.init("park_bench", 2.9, 0, -2.6, way: 2.64)]
        b.late = true
        return b
    }
    public var panel: Panel {
        var p = Panel(
            end.on
                ? "You didn't fix it. You stayed."
                : quiet > 1.2
                    ? "That's it. Stay close. You don't have to say anything."
                    : tries > 0
                        ? "That made it louder. Maybe don't do anything." : "She's got a very big feeling. What will you do?")
        p.buttons = end.on || calm > 0.45 ? [] : Sock.fixes.enumerated().map { used.contains($0) ? "" : $1.name }
        p.meter = Double(min(1, calm))
        return p
    }
    public mutating func tap(_ i: Int) -> [Acts.Event] {
        guard !end.on, calm <= 0.45, Sock.fixes.indices.contains(i), !used.contains(i) else { return [] }
        used.insert(i)
        tries += 1
        quiet = -0.6
        loud = 1
        calm = max(0, calm - 0.2)
        said = 1.7
        spoke = i
        return [.play(.cry), .say("baby", Sock.fixes[i].hers)]
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        t += dt
        end.tick(dt)
        near += ((quiet > 1 || end.on ? 1 : 0) - near) * min(1, dt * 1.2)
        if end.on { return [] }
        quiet = hand.down ? min(quiet, 0) : quiet + dt
        if said > 0 {
            said -= dt
            if said <= 0, tries > 0 { return [.say("Dad", Sock.fixes[spoke].his)] }
        }
        if quiet > 1 || t > 45 {  // big feelings pass, whatever anybody does
            calm += dt / 11
            loud = max(0, 1 - calm * 2.2)
        }
        if calm > 0.42, !told {
            told = true
            return [.say("Dad", "I'm here. I'm not going anywhere. My leg's gone, for a start.")]
        }
        if calm >= 1 {
            end.start(5.4)
            return [.play(.coo), .play(.good), .say("baby", "Sock.")]
        }
        return []
    }
    public var frame: Frame {
        var f = Frame()
        f.bea = Frame.Pose(
            0.30, 0, 0, end.on ? -0.25 : 0.05, end.on ? "floor" : calm > 0.4 ? "sulk" : tries > 0 && quiet < 0.6 ? "flat" : "sulk"
        )
        if f.bea.clip == "flat" { f.bea = Frame.Pose(0.30, 0.06, 0.32, 0.2, "flat", tip: -1.35) }  // full length on the grass, kicking
        f.mood = end.on ? "happy" : calm > 0.65 ? "calm" : calm > 0.35 ? "sad" : "crying"
        f.gaze = end.on ? 0 : calm < 0.35 ? sinf(t * 6) * 0.3 : 0
        let x = Acts.mix(-0.70, -0.30, near)
        if quiet < 0.8, tries > 0 {
            f.dad = Frame.Pose(-0.45, 0, -0.45, 0.5, ["ask", "lend", "bob"][spoke])
        } else {
            f.dad = Frame.Pose(x, 0, -0.10, 0.30 * near + 0.1, "floor")
        }
        if tries > 0, spoke == 1, quiet < 3 {
            f.props = [Frame.Prop("ricecake", -0.05, 0.01, 0.62), Frame.Prop("crust", 0.12, 0.01, 0.76)]
        }
        f.props.append(
            end.on
                ? Frame.Prop("sock", 0.17, 0.26, 0.24, way: 0.4, size: 0.9)
                : Frame.Prop("sock", 0.50, 0.0, 0.62, way: 0.9, tip: 1.5, size: 1.25))
        for i in 0..<5 { f.props.append(Frame.Prop("daisy", Float(i) * 0.7 - 1.6, 0, 0.9 + Float(i % 2) * 0.3, size: 1.5)) }
        f.pram = Frame.Pose(1.05, 0, -1.9, -0.5, "")
        f.eye = [0.1, 1.25, 3.4]
        f.aim = [0, 0.5, 0]
        f.lens = 44
        return f
    }
}

// MARK: lunch

/// Squares. No, triangles. No, whole.
public struct Sandwich: Act {
    private var t: Float = 0, stage = 0, clock: Float = 0, wrong = 0, end = Curtain(), joined: Set<Int> = [], cut: Float = 0,
        said: Float = 0.8, follow = ""
    // 0 whole, she wants squares; 1 squares, she wants triangles; 2 triangles, she wants it whole again
    static let wants = ["Squares!", "No! Triangles!", "No! Not broken. Whole!"]
    static let cuts = ["Cut squares", "Cut triangles", "Leave it whole"]
    public var over: Bool { end.over }
    public var quality: Double { max(0.4, 1 - Double(wrong) * 0.12 - Double(max(0, t - 30)) * 0.01) }
    public var best: Move? {
        guard !end.on, clock > 1.7 else { return nil }
        return stage < 2 ? .tap(stage) : .tap((0..<4).first { !joined.contains($0) } ?? 0)
    }
    public var set: Backdrop {
        var b = Backdrop()
        b.ground = .stone
        b.pieces = [
            .init("natural_history_museum", 0, 0, -120), .init("street_lamp", -3.8, 0, -4),
            .init("park_bench", 0, 0, -0.62, way: .pi)
        ]
        b.trees = [(1, -8, -12, 0.6), (2, 9, -13, 0.65)]
        return b
    }
    public var panel: Panel {
        var p = Panel(
            end.on
                ? "She had the crust. You had the rest."
                : stage == 0
                    ? "She wants squares."
                    : stage == 1 ? "She wants triangles now." : "She wants it whole. Tap the pieces back together.")
        if !end.on, clock > 1.2 {
            if stage < 2 { p.buttons = Sandwich.cuts } else { p.targets = (0..<4).map { q($0, 0.18) + [0, 0.05, 0] } }
        }
        p.meter = (Double(stage) + Double(joined.count) / 4) / 3
        return p
    }
    private func q(_ i: Int, _ gap: Float) -> SIMD3<Float> {
        let s: [(Float, Float)] =
            stage == 2 || end.on ? [(0, -1.2), (1.2, 0), (0, 1.2), (-1.2, 0)] : [(-1, -1), (1, -1), (1, 1), (-1, 1)]
        return [0.0 + s[i].0 * gap, 0.585, 0.72 + s[i].1 * gap]
    }
    public mutating func tap(_ i: Int) -> [Acts.Event] {
        guard !end.on, clock > 1.2 else { return [] }
        if stage == 2 {
            guard (0..<4).contains(i), joined.insert(i).inserted else { return [] }
            guard joined.count == 4 else { return [.play(.pop)] }
            end.start(6)
            follow = "It's whole! It's been held together with butter. And hope."
            said = 0.4
            return [.play(.good)]
        }
        guard i == stage else {
            wrong += 1
            return [.play(.poor), .say("baby", ["NO. \(Sandwich.wants[stage])", "Why, though?", "Not that way."][wrong % 3])]
        }
        stage += 1
        (clock, cut, said) = (0, 1, 1.5)
        follow = stage == 1 ? "Squares! Four of them. All my own work." : "Triangles. Like the shop does. Better than the shop."
        return [.play(.pop), .say("Dad", follow)]
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        t += dt
        clock += dt
        cut = max(0, cut - dt * 2)
        end.tick(dt)
        if said > 0 {
            said -= dt
            if said <= 0 {
                if end.on {
                    if follow.isEmpty { return [.play(.giggle), .say("baby", "Daddy have it.")] }
                    defer { (follow, said) = ("", 2.4) }
                    return [.say("Dad", follow)]
                }
                return [.play(.cry), .say("baby", Sandwich.wants[stage])]
            }
        }
        if !end.on, clock > 12 { return tap(stage < 2 ? stage : (0..<4).first { !joined.contains($0) } ?? 0) }
        return []
    }
    public var frame: Frame {
        var f = Frame()
        f.dad = Frame.Pose(-0.34, 0, -0.52, 0.15, "sit")
        f.bea = Frame.Pose(0.32, 0.10, -0.40, -0.12, end.on ? "play" : clock > 1.5 || stage == 0 ? "wail" : "play")
        f.bea.y = 0.16
        f.mood = end.on ? "happy" : clock > 1.5 ? (stage == 0 ? "calm" : "crying") : "amazed"
        f.gaze = end.on ? 0 : clock > 1.5 && stage > 0 ? sinf(t * 7) * 0.35 : 0
        f.props = [Frame.Prop("table", 0, 0, 0.72), Frame.Prop("plate", 0, 0.555, 0.72, size: 1.75)]
        let open: Float = stage == 0 ? 0.0875 : 0.125 + cut * 0.05
        if stage == 2 || end.on {
            for i in 0..<4 {
                let gap: Float = joined.contains(i) ? 0.049 : 0.10
                let p = q(i, gap)
                f.props.append(Frame.Prop("triangle", p.x, 0.577, p.z, way: -Float(i) * .pi / 2, size: 1.75))
            }
        } else {
            for i in 0..<4 {
                let p = q(i, open)
                f.props.append(Frame.Prop("square", p.x, 0.577, p.z, way: [Float.pi, .pi / 2, 0, -.pi / 2][i], size: 1.75))
            }
        }
        f.pram = Frame.Pose(1.2, 0, -1.8, -0.5, "")
        f.eye = [0.08, 1.55, 3.5]
        f.aim = [0.0, 0.80, 0.1]
        f.lens = 44
        return f
    }
}
