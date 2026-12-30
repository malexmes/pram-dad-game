import Foundation

/// Lines a player hears once each, in order, and then again from the top.
struct Lines {
    private var n = 0
    let all: [String]
    init(_ all: [String]) { self.all = all }
    mutating func next() -> String {
        n += 1
        return all[(n - 1) % all.count]
    }
}

// MARK: milk

/// She's hungry, and there's a gull. Her head goes round after it, and the bottle has to go round after her head.
public struct Feed: Act {
    public enum Guest { case gull, dog }
    let guest: Guest, easy: Bool
    private var t: Float = 0, milk: Float = 0, look: Float = 0, hold: Float = 0, on = false, end = Curtain(), missed: Float = 0,
        said: Float = 2, swaps = 0, side: Float = 1
    private var lost = Lines([
        "That's your ear. That's also your ear.", "Milk's this way, poppet. This way. The other this way.",
        "You've fed your cheek. It was very grateful."
    ])
    private var seen: Lines
    init(guest: Guest, easy: Bool) {
        self.guest = guest
        self.easy = easy
        seen = Lines(
            guest == .gull
                ? [
                    "Yes, it's a gull. It wants my sandwich.", "He's walked round the back. He thinks we can't see him.",
                    "Don't look at him. That's how it starts."
                ]
                : [
                    "Yes! It's a dog! It was a dog last time, too.", "He's off to the left. No, he's back. He's thorough.",
                    "I think he'd like some. He's had his lunch, poppet."
                ])
    }
    private var length: Float { easy ? 11 : 14 }
    /// How far round the visitor is. He stops at each side for a bit, because he knows that he's being watched.
    private var stroll: Float {
        let s = sinf(t * (easy ? 0.75 : 0.95))
        return max(-1, min(1, s * 1.35))
    }
    public var over: Bool { end.over }
    public var quality: Double { min(1, Double(milk) + 0.05) }
    public var best: Move? { .slide(Double(look / 2.0 + 0.5)) }
    public var set: Backdrop {
        var b = Backdrop()
        b.ground = guest == .gull ? .pave : .grass
        b.pieces =
            guest == .gull
            ? [.init("wall", 0, 0, -3.6), .init("river", 0, -0.5, -34), .init("st_pauls", 6, -3, -210, size: 0.8)]
            : [.init("park_bench", -2.9, 0, -2.4, way: 3.64)]
        b.trees = guest == .gull ? [] : Acts.park()
        return b
    }
    public var panel: Panel {
        var p = Panel(
            end.on
                ? "Every last drop."
                : on ? "She's drinking. Keep going round with her." : "Slide the bottle to wherever her mouth's gone.")
        p.slide = !end.on
        p.meter = Double(min(1, milk))
        return p
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        var out: [Acts.Event] = []
        t += dt
        said -= dt
        end.tick(dt)
        look += (stroll - look) * min(1, dt * 3.2)
        hold += (Float(hand.x - 0.5) * 2 - hold) * min(1, dt * 14)
        guard !end.on else { return out }
        let was = on
        on = abs(hold - look) < (easy ? 0.42 : 0.30)
        if on {
            milk += dt / (length * 0.72)
            missed = 0
            if !was { out.append(.play(.pop)) }
        } else {
            missed += dt
        }
        if stroll * side < -0.6 {
            side = -side
            swaps += 1
            if swaps % 2 == 1, said < 0 {
                said = 3.4
                out.append(.say("Dad", seen.next()))
                if guest == .dog { out.append(.play(.woof)) } else { out.append(.play(.honk)) }
            }
        }
        if missed > 1.6, said < 0 {
            said = 3.4
            missed = 0
            out.append(.say("Dad", lost.next()))
        }
        if milk >= 1 || t > length * 1.7 {
            end.start(3.4)
            out.append(.play(.good))
            out.append(
                guest == .gull
                    ? .say("Dad", "All gone! So has my sandwich. I was watching you.")
                    : .say("Dad", "All gone! The dog's owner clapped. The dog's owner is six."))
        }
        return out
    }
    public var frame: Frame {
        var f = Frame()
        f.dad = Frame.Pose(0, 0, -0.1, 0, end.on ? "carry" : "carry")
        f.bea = Frame.Pose(-0.29, 1.10, 0.24, -.pi / 2, "lie", tip: -1.18)
        f.spin = 0.95
        f.gaze = end.on ? 0 : look * 0.75
        f.mood = end.on ? "happy" : on ? "calm" : "amazed"
        if !end.on {
            f.props.append(Frame.Prop("bottle", 0, 0, on ? 0 : 0.03, way: hold * 0.75, on: .mouth))
        }
        let x = stroll * 0.92
        let v = cosf(t * (easy ? 0.75 : 0.95))
        let walking = abs(stroll) < 0.99
        let way: Float = walking ? (v > 0 ? .pi / 2 : -.pi / 2) : 0
        if guest == .gull {
            // along the top of the wall behind them, or right up close once the bottle's empty
            f.props.append(
                Frame.Prop(
                    end.on ? "gullup" : "gull", x * 1.05, 0.91 + (walking ? abs(sinf(t * 9)) * 0.02 : 0) + (end.on ? 0.25 : 0),
                    -3.55, way: way, size: 1.7))
            if end.on { f.props.append(Frame.Prop("bun", 1.05 * x, 1.52, -3.35, size: 1.5)) }
        } else {
            f.props.append(
                Frame.Prop("*corgi", x * 1.1, 0.55 + (walking ? abs(sinf(t * 8)) * 0.03 : 0), -0.95, way: way, size: 1.35))
            f.props.append(Frame.Prop("ledge", 0, 0, -0.95))
        }
        f.eye = [0.12, 1.66, 1.95]
        f.aim = [0.04, 1.30, 0]
        f.lens = 46
        return f
    }
}

// MARK: photos

/// Everybody looks at the camera. Everybody. Forty-one goes, and one that counts.
public struct Snaps: Act {
    struct Look {
        var dad = "stand", way: Float = 0, bea = "", mood = "happy", gaze: Float = 0, prop: Frame.Prop? = nil, say = ""
    }
    let place: String, easy: Bool
    private var t: Float = 0, taken = 0, kept = 0, still: Float = 0, note = "", shown: Look?, end = Curtain(), idle: Float = 0,
        turn = 0
    private static let count = [1, 17, 40, 41]
    init(_ place: String, easy: Bool) {
        self.place = place
        self.easy = easy
    }
    private var alone: Bool { place == "hilltop" }
    private var bad: [Look] {
        switch place {
        case "borough":
            [
                Look(mood: "asleep", say: "Eyes shut. Hers. Lovely one of you, though."),
                Look(dad: "oops", mood: "amazed", say: "Mid-sneeze. You look like a startled owl."),
                Look(
                    mood: "amazed", prop: .init("pigeonup", 0.0, 1.22, 1.25, way: 1.0, size: 1.1),
                    say: "Beautiful. That's the pigeon's best side."),
                Look(prop: .init("thumb", -0.13, 1.36, 1.75, roll: -0.5, size: 1.5), say: "A lovely picture of your thumb.")
            ]
        case "parliament":
            [
                Look(dad: "cheer", say: "You've covered the clock. It's ninety-six metres tall."),
                Look(mood: "asleep", say: "It's one o'clock somewhere. She's asleep in all of them."),
                Look(dad: "oops", mood: "crying", say: "It bonged. Everybody jumped. Including the clock.")
            ]
        case "palace":
            [
                Look(dad: "bow", say: "You bowed. Nobody was there. You bowed again."),
                Look(mood: "asleep", say: "A royal yawn. Very well received."),
                Look(dad: "shy", mood: "amazed", say: "You're waving at a guard. He isn't allowed to wave back.")
            ]
        case "stpancras":
            [
                Look(bea: "wail", mood: "amazed", gaze: 1.1, say: "Very dignified. That's the strap in her mouth."),
                Look(
                    dad: "oops", mood: "happy", gaze: -1.0, say: "She's looking at a taxi. You're looking at a bill for a taxi."),
                Look(mood: "asleep", say: "Eyes shut. Mouth full. Architecture lovely.")
            ]
        default:
            [
                Look(bea: "hop", mood: "happy", say: "That's the top of her hat. It's a good hat."),
                Look(bea: "sulk", mood: "calm", gaze: 0.4, say: "Standing all by herself. Sitting down."),
                Look(bea: "up", mood: "amazed", gaze: -0.8, say: "She's seen a kite. That's a picture of a neck.")
            ]
        }
    }
    private var fine: Look { Look(dad: place == "palace" ? "stand" : "stand", bea: alone ? "stand" : "", mood: "happy", say: "") }
    private var nice: String {
        [
            "borough": "Perfect! Every eye open. It's on video. It's eleven minutes long.",
            "parliament": "Perfect! Except it's one of the pavement. You had it the wrong way round.",
            "palace": "Perfect! You'd like one more, to be safe. That's how this happens.",
            "stpancras": "So dignified! Shame about the man eating a pasty behind you.",
            "hilltop": "Lovely! One more. You always say one more."
        ][place] ?? "Lovely!"
    }
    private var last: Look {
        switch place {
        case "borough": Look(dad: "stand", way: .pi, say: "Number forty-one! Every eye open. You're facing the wrong way.")
        case "parliament": Look(dad: "ask", way: 0.9, say: "The biggest clock in London, and you're asking a man the time.")
        case "palace": Look(dad: "bow", bea: "up", say: "She did the wave. The slow one. You're the footman.")
        case "stpancras":
            Look(
                dad: "stand", bea: "wail", mood: "happy", gaze: 1.1,
                say: "She's licking the pushchair. It's the best one of the lot.")
        default: Look(bea: "point", mood: "happy", say: "She looked at you, and held out her hand. You nearly missed it.")
        }
    }
    private var ready: Bool { taken == 3 }
    private var span: (Float, Float) { easy ? (1.1, 1.9) : (1.25, 1.25) }
    private var good: Bool { ready || t.truncatingRemainder(dividingBy: span.0 + span.1) > span.0 }
    private var now: Look { shown ?? (good ? fine : bad[(Int(t / (span.0 + span.1)) + turn) % bad.count]) }
    public var over: Bool { end.over }
    public var quality: Double { min(1, 0.45 + Double(kept) * 0.2) }
    public var best: Move? {
        still <= 0 && !end.on && good && t.truncatingRemainder(dividingBy: span.0 + span.1) > span.0 + 0.25 ? .tap(0) : nil
    }
    public var set: Backdrop {
        var b = Backdrop()
        b.ground = alone ? .grass : place == "palace" ? .stone : .pave
        switch place {
        case "borough": b.pieces = [.init("southwark_cathedral", -4, 0, -105, way: 0.5)]
        case "parliament":
            b.pieces = [.init("elizabeth_tower", 11, 0, -150), .init("park_bench", -3.4, 0, -3, way: 3.74)]
            b.trees = [(1, -11, -15, 0.7), (2, -17, -22, 0.8)]
        case "palace": b.pieces = [.init("buckingham_palace", -16, 0, -120)]
        case "stpancras": b.pieces = [.init("towers", 20, 0, -85)]
        default:
            b.trees = [(1, -12, -13, 0.55), (0, 13, -15, 0.6)]
            b.pieces = [.init("st_pauls", 34, -30, -330), .init("park_bench", 3.0, 0, -3.2, way: 2.54)]
            b.late = true
        }
        return b
    }
    public var panel: Panel {
        var p = Panel(ready ? "Last one. Everybody still. Nobody breathe." : "Tap when every single eye is open.")
        p.buttons = still > 0 || end.on ? [] : ["Take it"]
        p.lens = true
        p.note = still > 0 || end.on ? note : nil
        p.still = still > 0 || end.on
        p.white = still > (end.on ? 9 : 1.72)
        return p
    }
    public mutating func tap(_ i: Int) -> [Acts.Event] {
        guard still <= 0, !end.on else { return [] }
        idle = 0
        let was = good
        shown = ready ? last : now
        note = "Photo \(Snaps.count[min(3, taken)]). " + (ready ? last.say : was ? nice : now.say)
        taken += 1
        if was { kept += 1 }
        still = 2.1
        if taken == 4 {
            end.start(4.6)
            return [.play(.shutter), .play(.good), .play(.giggle)]
        }
        return [.play(.shutter)]
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        end.tick(dt)
        if end.on {
            still = max(0, still - dt)
            return []
        }
        if still > 0 {
            still -= dt
            if still <= 0 {
                shown = nil
                turn += 1
                t = ready ? span.0 : 0
            }
            return []
        }
        t += dt
        idle += dt
        return idle > 9 ? tap(0) : []  // the timer goes off by itself
    }
    public var frame: Frame {
        var f = Frame()
        let l = now
        f.mood = l.mood
        f.gaze = l.gaze
        if alone {
            f.dad.hidden = true
            f.bea = Frame.Pose(0, 0, 0, 0, l.bea.isEmpty ? "stand" : l.bea)
            if l.bea == "hop" { f.bea.y = 0.16 }
            f.eye = [0.1, 0.82, 2.1]
            f.aim = [0, 0.52, 0]
            f.lens = 44
            return f
        }
        if place == "borough" || place == "parliament" {  // too small to sit up, so she's in his arms
            let back = l.way > 2
            f.dad = Frame.Pose(0, 0, 0, l.way, back || l.dad == "stand" ? "carry" : "carry")
            f.bea = back ? Frame.Pose(-0.13, 1.06, -0.24, 0.1, "lie") : Frame.Pose(-0.29, 1.10, 0.34, -.pi / 2, "lie", tip: -1.18)
            f.spin = back ? 0 : 1.15
            if l.dad == "oops" { f.dad.tip = 0.12 }
            if l.dad == "cheer" {
                f.dad.y = 0.12
                f.bea.y += 0.12
            }
        } else {
            f.pram = Frame.Pose(0.30, 0, 0.1, -0.12, "")
            f.riding = true
            f.bea = Frame.Pose(0, 0, 0, 0, l.bea)
            f.dad = Frame.Pose(-0.36, 0, -0.18, l.way + 0.1, l.dad)
        }
        if place == "palace" {
            for i in 0..<6 {
                f.folk.append(
                    (
                        i * 3 + 1,
                        Frame.Pose(
                            Float(i) * 1.0 - 2.5, 0, -3.4 - Float(i % 2) * 0.7, end.on ? 0.1 : 2.9, end.on ? "hello" : "idle")
                    ))
            }
        } else {
            f.folk.append(
                (
                    4,
                    Frame.Pose(
                        0.95, 0, -2.6, place == "parliament" && end.on ? -1.2 : 0.4,
                        place == "parliament" && end.on ? "hello" : "idle")
                ))
        }
        if let p = l.prop { f.props.append(p) }
        let close = f.pram == nil
        f.eye = [0.02, 1.58, close ? 2.15 : 3.5]
        f.aim = [0, close ? 1.34 : 1.04, 0]
        f.lens = 46
        return f
    }
}
