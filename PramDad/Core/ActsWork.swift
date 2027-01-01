import Foundation

/// Gary's on the phone, and so is everybody else. Hold to mute. Let go when he asks you something.
public struct Muted: Act {
    let months: Double, easy: Bool
    private var t: Float = 0, clock: Float = 0, n = 0, right = 0, leak: Float = 0, heard: Float = 0, down = false, told = -1,
        end = Curtain()
    init(_ months: Double, easy: Bool) { (self.months, self.easy) = (months, easy) }
    /// Who it is, if it's a noise, and what Gary says, if it isn't.
    private static let run: [(noise: Int?, line: String)] = [
        (0, "BABABABA"), (nil, "So, in a word. What do you think?"), (1, "WOOF"), (nil, "Was that a yes? It sounded like a yes."),
        (2, "PARP"), (nil, "I'd like to hear more from whoever that was."), (3, "BABA WOOF PARP PRRRP")
    ]
    private static let overheard = ["They heard that. They're writing it down.", "They heard that. Gary says bless her."]
    private static let muted = ["You're on mute! Best thing you've said all day.", "You're on mute! They're nodding anyway."]
    private var warn: Float { easy ? 1.3 : 0.9 }
    private var long: Float { warn + 1.9 }
    private var loud: Bool { !end.on && Muted.run[n].noise != nil && clock > warn * 0.5 }
    public var over: Bool { end.over }
    public var quality: Double { end.on ? max(0.3, Double(right) / 7) : 0.3 }
    public var best: Move? { .hold(!end.on && Muted.run[n].noise != nil) }
    public var set: Backdrop { Acts.green() }
    public var panel: Panel {
        var p = Panel(
            end.on
                ? "It wasn't her. It was Gary's."
                : Muted.run[n].noise != nil ? "Noise! Hold to mute." : "He's asking you something. Let go!")
        p.hold = end.on ? nil : down ? "Muted" : "Hold to mute"
        p.meter = Double(n) / 7
        return p
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        t += dt
        down = hand.down
        heard = max(0, heard - dt)
        let was = end.left ?? 99
        end.tick(dt)
        if let l = end.left {
            if was > 4.4, l <= 4.4 { return [.play(.cry), .say("A small voice on the line", "DADDY! I'VE DONE A POO!")] }
            if was > 2.3, l <= 2.3 { return [.play(.giggle), .say("Dad", "That wasn't us, Gary. That's one of yours.")] }
            return []
        }
        clock += dt
        guard clock > 0 else { return [] }
        let first = told != n
        told = n
        let r = Muted.run[n]
        var out: [Acts.Event] = []
        if first {
            if let who = r.noise {
                out = [.play([Acts.Sound.giggle, .woof, .note, .honk][who])]
            } else {
                out = [.say("Gary, from work", r.line)]
            }
        }
        // the wrong thing for half a second is too much
        if clock > warn, down != (r.noise != nil) { leak += dt }
        guard clock > long else { return out }
        let ok = leak < (easy ? 1.1 : 0.7)
        right += ok ? 1 : 0
        if !ok {
            heard = 1.5
            out += [.play(.poor), .say("Dad", (r.noise != nil ? Muted.overheard : Muted.muted)[n / 2 % 2])]
        }
        (clock, leak) = (ok ? 0 : -1.2, 0)
        n += 1
        if n == 7 {
            n = 6
            end.start(6.6)
            out += [.play(.good), .say("Gary, from work", "Lovely. I think we all heard that. Oh. Hold on.")]
        }
        return out
    }
    public var frame: Frame {
        var f = Frame()
        let who = Muted.run[n].noise
        f.dad = Frame.Pose(-0.18, 0, -0.75, 0.1, end.on ? "ask" : "shy")
        f.face = end.on ? "glad" : heard > 0 || loud ? "wow" : ""
        Acts.seat(&f, months, 0.0, 0.25, way: 0.1)
        if months < 6 { f.pram = Frame.Pose(0.05, 0, 0.35, 1.2, "") }
        f.mood = end.on || who == 0 || who == 3 ? "happy" : "amazed"
        if !end.on {
            f.props.append(Frame.Prop(down ? "phoneoff" : "phone", -0.33, 1.63, -0.62, way: -0.7, roll: 0.2, size: 1.35))
        }
        // they turn up one by one, and then they don't go away
        let dog = n >= 2
        let horn = n >= 4
        let all = who == 3 && !end.on
        if dog {
            let hop = who == 1 || all ? abs(sinf(t * 11)) * 0.10 : 0
            f.props.append(Frame.Prop("*corgi", 0.66, hop, 0.60, way: .pi - 0.5, size: 1))
        }
        if horn {
            let up: Float = who == 2 || all ? 0.10 : 0
            f.folk.append((2, Frame.Pose(0.78, 0, -1.25, -0.25, "hello")))
            f.props.append(Frame.Prop("trumpet", 0.52, 1.60 + up * 0.4, -1.02, way: -1.15, tip: -0.12 - up, size: 1.7))
        }
        if all || end.on {
            f.props.append(Frame.Prop("pigeonup", -0.66, all ? abs(sinf(t * 9)) * 0.25 : 0, 0.3, way: 0.8, size: 1.4))
        }
        if loud, let who {
            let at: [SIMD3<Float>] = [[0.34, 1.20, 0.3], [0.62, 0.95, 0.6], [0.62, 2.05, -0.9]]
            for i in who == 3 ? [0, 1, 2] : [who] {
                let k = 0.9 + abs(sinf(t * 10 + Float(i))) * 0.35
                f.props.append(Frame.Prop("noise", at[i].x, at[i].y, at[i].z, roll: sinf(t * 16) * 0.12, size: k))
            }
        }
        f.eye = [0.1, 1.7, 4.2]
        f.aim = [0.05, 1.0, -0.2]
        f.lens = 43
        return f
    }
}

/// Cameras on. Somebody keeps getting into the picture. Slide the phone so that they can't.
public struct Upstaged: Act {
    let months: Double, easy: Bool
    private var t: Float = 0, clock: Float = 0, n = 0, clear: Float = 0, right = 0, x: Float = 0, end = Curtain()
    init(_ months: Double, easy: Bool) { (self.months, self.easy) = (months, easy) }
    private static let side: [Float] = [1, -1, 1, -1]
    private static let lines = [
        "There's a man doing lunges. Move left. Nod wisely.", "And now a dog. Other way. \"Great point, Gary.\"",
        "He's brought a trumpet. Left. \"Let's circle back.\"", "She's waving at Finance. Finance is waving."
    ]
    private var long: Float { easy ? 5 : 4 }
    public var over: Bool { end.over }
    public var quality: Double { max(0.35, Double(right) / 4) }
    public var best: Move? { end.on ? .slide(0.5) : .slide(Upstaged.side[n] > 0 ? 0.05 : 0.95) }
    public var set: Backdrop { Acts.street() }
    public var panel: Panel {
        var p = Panel(end.on ? "Everybody waved. Nobody mentioned the carrot." : "Slide, and keep them out of the picture.")
        p.lens = true
        p.slide = !end.on
        p.meter = Double(n) / 4
        return p
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        t += dt
        x += ((end.on ? 0 : Float(hand.x - 0.5) * 2) - x) * min(1, dt * 7)
        end.tick(dt)
        guard !end.on else { return [] }
        var out: [Acts.Event] = clock == 0 ? [.say("Dad", Upstaged.lines[n])] : []
        clock += dt
        if x * Upstaged.side[n] < -0.35 { clear += dt }
        guard clock > long else { return out }
        if clear > 1 { right += 1 }
        out.append(.play(clear > 1 ? .pop : .poor))
        if clear <= 1 { out.append(.say("Gary, from work", "Who's your friend? He's very bendy.")) }
        (clock, clear) = (0, 0)
        n += 1
        if n == 4 {
            n = 3
            end.start(5)
            out = [.play(.cheer), .play(.giggle), .say("Gary, from work", "Best meeting we've ever had. What was it about?")]
        }
        return out
    }
    public var frame: Frame {
        var f = Frame()
        f.dad = Frame.Pose(0, 0, 0, x * 0.25, end.on ? "cheer" : "stand")
        // a wise nod, now and then
        if !end.on, clock > 1.6, clock < 2.6 { f.dad.tip = 0.07 * abs(sinf((clock - 1.6) * .pi * 2)) }
        f.face = end.on ? "glad" : clock < 1 ? "wow" : ""
        // it's been there since breakfast
        f.props = [Frame.Prop("mash", 0, 0, 0, size: 1.5, on: .dad)]
        Acts.seat(&f, months, 0.72, -0.5, way: -0.35)
        f.pram?.x = end.on ? 0.62 : n == 3 ? -0.80 : 2.6
        f.mood = "happy"
        let into = Acts.ease(clock / 0.7) * (1 - Acts.ease((clock - long + 0.5) / 0.5))
        func at(_ i: Int) -> Float {
            end.on ? [0.85, -0.85, 1.25, -0.8][i] : Upstaged.side[i] * (2.6 - (i == n ? into * 1.85 : 0))
        }
        f.folk = [
            (
                1,
                Frame.Pose(
                    at(0), abs(sinf(t * 3)) * 0.02, -1.5, 0, end.on ? "hello" : "lift", tip: end.on ? 0 : sinf(t * 3) * 0.12)
            ),
            (2, Frame.Pose(at(2), 0, -1.7, -0.2, "hello"))
        ]
        if end.on {
            for i in 0..<3 { f.folk.append((i * 4 + 7, Frame.Pose(Float(i) * 0.9 - 0.9, 0, -2.6, 0, "hello"))) }
            f.props += Acts.confetti(t, [0, 1.9, -0.4], n: 14)
        }
        f.props.append(Frame.Prop("trumpet", at(2) - 0.25, 1.66, -1.45, way: -1.15, tip: -0.2, size: 1.7))
        f.props.append(Frame.Prop("*corgi", at(1), end.on ? 0 : abs(sinf(t * 8)) * 0.35, -0.9, way: .pi, size: 1.2))
        f.eye = [x * 0.30, 1.55, 3.3]
        f.aim = [x * 0.40, 1.22, 0]
        f.lens = end.on ? 44 : 37
        return f
    }
}

/// Everybody can see the screen. It isn't the sales figures. There's nothing to do but carry on.
public struct Slides: Act {
    let months: Double
    private var t: Float = 0, n = 0, flip: Float = 9, idle: Float = 0, end = Curtain(), back: Float = -1, chose = 0
    init(_ months: Double) { self.months = months }
    private static let asks: [(a: String, b: String, ra: String, rb: String)] = [
        (
            "\"Our top performer\"", "\"That's my daughter\"", "She's had a very strong quarter.",
            "She's hired. Is she free on Mondays?"
        ),
        (
            "\"Naps are up 9%\"", "\"It's the same photo\"", "Finance here. What's driving the naps?",
            "Finance here. Can we see March again?"
        ),
        ("Next slide", "Stop sharing", "That's the same one. Keep going.", "You've sent us all a heart. We've sent one back."),
        (
            "\"Any questions?\"", "\"And in conclusion\"", "Yes. Can I have the one with the hat?",
            "I'm not crying. It's the spreadsheet."
        )
    ]
    public var over: Bool { end.over }
    public var quality: Double { 1 }
    public var best: Move? { end.on || back >= 0 ? nil : .tap(n % 2) }
    public var set: Backdrop { Acts.green() }
    public var panel: Panel {
        var p = Panel(
            end.on
                ? "They'd like a copy of the slides."
                : n == 0 ? "You're sharing your screen. Say something." : "They're waiting. Say something.")
        p.buttons = end.on || back >= 0 ? [] : [Slides.asks[n].a, Slides.asks[n].b]
        p.meter = Double(n) / 4
        return p
    }
    public mutating func tap(_ i: Int) -> [Acts.Event] {
        guard !end.on, back < 0, (0...1).contains(i) else { return [] }
        (back, chose, idle) = (0, i, 0)
        return [
            .play(n == 2 && i == 1 ? .pop : .giggle), .say("Gary, from work", i == 0 ? Slides.asks[n].ra : Slides.asks[n].rb)
        ]
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        t += dt
        flip += dt
        idle += dt
        end.tick(dt)
        if back >= 0 {
            back += dt
            guard back > 2.5 else { return [] }
            back = -1
            n += 1
            flip = 0
            if n == 4 {
                n = 3
                end.start(4.6)
                return [.play(.cheer), .play(.good), .say("Dad", "Thank you. She'll be here all week. She never leaves.")]
            }
            return [.play(.shutter)]
        }
        return !end.on && idle > 9 ? tap(0) : []
    }
    public var frame: Frame {
        var f = Frame()
        f.dad = Frame.Pose(-0.44, 0, -0.35, 0.3, end.on ? "bow" : back >= 0 ? "ask" : "oops")
        f.face = end.on || back > 0.8 ? "glad" : "wow"
        Acts.seat(&f, months, 0.50, 0.75, way: -0.25)
        f.mood = end.on ? "proud" : n % 2 == 0 ? "happy" : "amazed"
        // the same photo, and then the one with the hat
        let turn = flip < 0.5 ? (1 - Acts.ease(flip / 0.5)) * .pi : 0
        f.props = [Frame.Prop("screen", 0.34, 0.95, -1.0, way: -0.12 + turn, size: 1)]
        if n == 3 { f.props.append(Frame.Prop("party", 0.34 - 0.02, 1.78, -0.93, way: -0.12 + turn, roll: 0.15, size: 1.7)) }
        if n == 2 && back >= 0 && chose == 1 || end.on {
            for i in 0..<9 {
                let u = (t * 0.35 + Float(i) * 0.11).truncatingRemainder(dividingBy: 1)
                f.props.append(
                    Frame.Prop(
                        "heart", sinf(Float(i) * 2.4) * 0.8 + 0.1, 0.8 + u * 1.7, -0.5, way: sinf(t * 2 + Float(i)) * 0.5,
                        size: 1.3))
            }
        }
        f.eye = [0.05, 1.6, 4.2]
        f.aim = [0.03, 1.0, -0.2]
        f.lens = 43
        return f
    }
}

/// Two people with clipboards stopped the wrong baby. She has a few questions of her own.
public struct Chat: Act {
    let months: Double
    private var t: Float = 0, n = 0, since: Float = 9, idle: Float = 0, end = Curtain()
    init(_ months: Double) { self.months = months }
    private static let hers = [
        "Ba. Baba. BA.", "Ba ba ba ba ba. Ba?", "(a very long raspberry)", "(holds out her hand for the pen)"
    ]
    private static let dads = [
        "She says, have you thought about raisins?", "She says, it's only two a month.", "She says, you can cancel at any time.",
        "She says, sign here, here and here."
    ]
    public var over: Bool { end.over }
    public var quality: Double { 1 }
    public var best: Move? { end.on || since < 2.3 ? nil : .tap(0) }
    public var set: Backdrop { Acts.street(1) }
    public var panel: Panel {
        var p = Panel(
            end.on
                ? "They've signed up. Two raisins a month."
                : n == 0 ? "They'd like two minutes. So would she." : "She hasn't finished.")
        p.buttons = end.on ? [] : [["Let her do the talking", "Go on, poppet", "And?", "Tell them what she means"][min(3, n)]]
        p.meter = Double(n) / 4
        return p
    }
    public mutating func tap(_ i: Int) -> [Acts.Event] {
        guard !end.on, since > 1.6, n < 4 else { return [] }
        n += 1
        (since, idle) = (0, 0)
        if n == 4 { end.start(6) }
        return [.play(n == 3 ? .prr : .coo), .say("baby", Chat.hers[n - 1])]
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        t += dt
        idle += dt
        let was = since
        since += dt
        let l = end.left ?? 9
        end.tick(dt)
        if n > 0, was < 1.5, since >= 1.5 { return [.say("Dad", Chat.dads[n - 1])] }
        if let e = end.left, l > 2.2, e <= 2.2 {
            return [.play(.cheer), .say("Charity fundraiser", "I came out with a clipboard. Where's my clipboard?")]
        }
        return !end.on && idle > 7 ? tap(0) : []
    }
    public var frame: Frame {
        var f = Frame()
        f.dad = Frame.Pose(-0.72, 0, -0.55, 0.5, end.on ? "ask" : "idle")
        f.face = n > 1 ? "glad" : ""
        Acts.seat(&f, months, -0.15, 0.55, way: 0.35)
        if months < 6 { f.pram = Frame.Pose(-0.2, 0, 0.6, 1.2, "") }
        f.mood = since < 1.5 ? "happy" : n > 0 ? "proud" : "amazed"
        // the more she says, the closer they listen
        let bow = min(0.16, Float(n) * 0.045)
        f.folk = [
            (8, Frame.Pose(0.34, 0, -0.85, -0.35, end.on ? "hiya" : "board", tip: bow)),
            (5, Frame.Pose(0.84, 0, -0.35, -0.75, end.on ? "hiya" : "board", tip: bow))
        ]
        if since < 1.5, n > 0 {
            for k in 0..<3 {
                let u = (since * 1.4 + Float(k) * 0.33).truncatingRemainder(dividingBy: 1)
                f.props.append(
                    Frame.Prop(
                        n == 3 ? "drop" : "noise", 0.0 + u * 0.35, 1.05 + u * 0.35, 0.75, roll: sinf(t * 10 + Float(k)) * 0.15,
                        size: n == 3 ? 1 : 0.3 + u * 0.3))
            }
        }
        if end.on {  // now she's the one with the clipboard
            f.props.append(Frame.Prop("clipboard", -0.02, 0.80, 0.98, way: 0.2, tip: -0.35, size: 1.2))
        } else {
            f.props.append(Frame.Prop("clipboard", 0.26, 1.16, -0.52, way: -0.35, tip: -0.5, size: 1.1))
        }
        f.props.append(Frame.Prop("clipboard", 0.66, 1.16, -0.08, way: -0.75, tip: -0.5, size: 1.1))
        f.eye = [0.1, 1.7, 4.2]
        f.aim = [0.05, 1.0, -0.1]
        f.lens = 43
        return f
    }
}
