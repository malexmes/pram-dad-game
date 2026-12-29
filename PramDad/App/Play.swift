import SwiftUI

/// The little games share one clock, one score and one rule: ten seconds or so, and never a dead end.
final class Play: ObservableObject {
    struct Thing: Identifiable {
        let id = UUID()
        var x: Double, y: Double, vx: Double, vy: Double, kind: Int, hit = false
    }
    let game: Game, easy: Bool, auto: Bool, finish: (Double) -> Void
    @Published var t = 0.0
    @Published var score = 0.0
    @Published var x = 0.5
    @Published var y = 0.5
    @Published var things: [Thing] = []
    @Published var step = 0
    @Published var order: [Int] = []
    @Published var flash = ""
    @Published var over = false
    var held = false, want = 0.5, spin = 0.0, tries = 0, wrong = 0, lane = 1, glow = 0.0,
        seed = Dice(UInt64.random(in: 1...9_999_999))
    private var last: Date?, spawn = 0.0, tapped = -1
    let length: Double
    let rush: Rush?
    @Published var picked: [Goods] = []
    @Published var level = [0.10, 0.30, 0.0, 0.20]  // the four plates
    var good = 0.0, heard = 0.0
    let which = Int.random(in: 0..<Rush.calls.count)  // which work call it is
    init(_ g: Game, easy: Bool, auto: Bool, rush: Rush? = nil, finish: @escaping (Double) -> Void) {
        game = g
        self.rush = rush
        self.easy = easy
        self.auto = auto
        self.finish = finish
        length =
            [
                .bottle: 9, .nappy: 20, .rock: 10, .catching: 11, .photo: 14, .bump: 16, .grip: 8, .dash: 10, .ask: 30, .mute: 15,
                .plates: 16, .basket: 26
            ][g] ?? 15
        order = Array(0..<5).shuffled()
    }
    func tick(_ now: Date) {
        guard !over else { return }
        let dt = min(0.05, last.map { now.timeIntervalSince($0) } ?? 0)
        last = now
        guard dt > 0 else { return }
        t += dt
        glow = max(0, glow - dt * 2)
        switch game {
        case .bottle:
            want = 0.5 + 0.30 * sin(t * (easy ? 0.7 : 1.05)) + 0.09 * sin(t * 2.3)
            if auto { x += (want - x) * dt * 4 }
            if abs(x - want) < (easy ? 0.20 : 0.13) { score += dt / (length * 0.78) }
        case .nappy: if auto, t > Double(step + 1) * 1.3 { tap(order.firstIndex(of: step)!) }
        case .rock:
            spin = t * (easy ? 2.3 : 2.9)
            if auto {
                let k = Int((spin / .pi).rounded())
                if abs(spin / .pi - Double(k)) < 0.05 && k != tapped { swing() }
            }
        case .catching:
            spawn -= dt
            if spawn <= 0 && t < length - 2 {
                spawn = easy ? 1.25 : 0.95
                let to = seed.unit() * 0.8 + 0.1
                things.append(Thing(x: 0.5, y: 0.12, vx: (to - 0.5) / 1.6, vy: -0.32, kind: tries % 4))
                tries += 1
            }
            if auto, let n = things.filter({ !$0.hit && $0.vy > 0 }).max(by: { $0.y < $1.y }) { x += (n.x - x) * dt * 9 }
            for i in things.indices {
                things[i].x += things[i].vx * dt
                things[i].y += things[i].vy * dt
                things[i].vy += 0.82 * dt
                if !things[i].hit && things[i].vy > 0 && abs(things[i].y - 0.80) < 0.05
                    && abs(things[i].x - x) < (easy ? 0.17 : 0.13)
                {
                    things[i].hit = true
                    score += 1
                    glow = 1
                    Sound.shared.play(.pop)
                    Buzz.tap()
                }
            }
            things.removeAll { $0.hit || $0.y > 1.2 }
        case .photo:
            want = 0.5 + 0.42 * sin(t * (easy ? 0.9 : 1.3))
            if auto && abs(want - 0.5) < 0.05 && looking && glow <= 0 { snap() }
        case .bump:
            spin += dt * (easy ? 0.75 : 1.05)
            if spin > 1 {
                spin = 0
                wrong += 1
                next(0.2)
            } else if auto && spin > 0.76 {
                land()
            }
        case .grip:
            want += (sin(t * 1.9) * 0.55 + sin(t * 3.7) * 0.4) * dt * (easy ? 0.55 : 0.9)
            let pull = auto ? 0.5 - want : (x - 0.5)
            want = min(1, max(0, want + pull * dt * 2.4))
            if abs(want - 0.5) < 0.24 { score += dt / (length * 0.85) }
        case .dash:
            spawn -= dt
            if spawn <= 0 && t < length - 1.6 {
                spawn = easy ? 1.15 : 0.85
                tries += 1
                things.append(Thing(x: Double(Int(seed.next() % 3)), y: -0.15, vx: 0, vy: easy ? 0.5 : 0.66, kind: tries % 3))
            }
            if auto, let n = things.filter({ $0.y > 0.2 && $0.y < 0.8 }).first, Int(n.x) == lane {
                lane = lane == 1 ? (things.contains { Int($0.x) == 0 && $0.y > 0.2 } ? 2 : 0) : 1
            }
            for i in things.indices {
                things[i].y += things[i].vy * dt
                if !things[i].hit && abs(things[i].y - 0.80) < 0.06 && Int(things[i].x) == lane {
                    things[i].hit = true
                    wrong += 1
                    glow = 1
                    Buzz.thud()
                    Sound.shared.play(.poor, 0.4)
                }
            }
            things.removeAll { $0.y > 1.2 }
        case .ask:
            if held || auto { score = min(1, score + dt / (easy ? 2.6 : 3.4)) } else { score = max(0, score - dt * 0.5) }
            let k = min(3, Int(score * 4))
            if k != step {
                step = k
                Sound.shared.play(.tap, 0.4)
                Buzz.tap()
            }
            if score >= 1 { end() }
        case .mute: call(dt)
        case .plates: spinPlates(dt)
        case .basket: if auto, t > Double(picked.count + 1) * 0.9 { pickNext() }
        }
        if t >= length { end() }
    }
    func tap(_ i: Int) {
        guard !over else { return }
        if order[i] == step {
            step += 1
            Sound.shared.play(.pop)
            Buzz.tap()
            if step == 5 { end() }
        } else if order[i] > step {
            wrong += 1
            glow = 1
            flash = ["Not yet. Not yet!", "That's the clean one!", "Nearly! That one goes on her, not you."][wrong % 3]
            Buzz.bad()
            Sound.shared.play(.poor, 0.4)
        }
    }
    func swing() {
        let k = Int((spin / .pi).rounded())
        let off = abs(spin / .pi - Double(k))
        guard k != tapped else { return }
        tapped = k
        tries += 1
        if off < (easy ? 0.27 : 0.19) {
            score += 1
            glow = 1
            Buzz.tap()
            Sound.shared.play(.coo, 0.25)
        } else {
            flash = "Easy. Easy."
            Buzz.bad()
        }
    }
    var looking: Bool { sin(t * 2.1) + 0.5 * sin(t * 3.3) > -0.15 }
    func snap() {
        guard glow <= 0 else { return }
        glow = 1
        tries += 1
        Sound.shared.play(.shutter)
        Buzz.tap()
        let q = max(0, 1 - abs(want - 0.5) * 2.6) * (looking ? 1 : 0.35)
        score = max(score, q)
        flash =
            !looking
            ? "Eyes shut."
            : q > 0.8 ? "That's the one!" : q > 0.5 ? "Lovely. A tiny bit of thumb." : "A lovely portrait of a bin."
        if tries == 3 || q > 0.9 {
            over = true
            let s = score
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { self.finish(s) }
        }
    }
    func land() {
        let q = max(0, 1 - max(0, abs(spin - 0.80) - (easy ? 0.09 : 0.05)) * 4)
        next(q)
    }
    private func next(_ q: Double) {
        score += q
        step += 1
        spin = 0
        glow = q
        flash = q > 0.8 ? "Bump." : q > 0.4 ? "Bump!" : "BUMP."
        q > 0.6 ? Buzz.tap() : Buzz.thud()
        Sound.shared.play(.step)
        if step == 6 { end() }
    }
    var quality: Double {
        switch game {
        case .bottle, .grip: min(1, score)
        case .nappy: step < 5 ? Double(step) * 0.1 : max(0.15, 1 - Double(wrong) * 0.16 - max(0, t - 9) * 0.05)
        case .rock: min(1, score / (easy ? 5 : 7))
        case .catching: min(1, score / max(1, Double(tries) * 0.85))
        case .photo: score
        case .bump: score / 6
        case .dash: max(0, 1 - Double(wrong) * 0.2)
        case .ask: 1
        case .mute: heard > 0 ? min(1, good / (heard * 0.85)) : 0
        case .plates: max(0, 1 - Double(wrong) * 0.13)
        case .basket: rush?.score(picked) ?? 1
        }
    }
    func end() {
        guard !over else { return }
        over = true
        let q = quality
        DispatchQueue.main.asyncAfter(deadline: .now() + (game == .ask ? 4.2 : 0.45)) { self.finish(q) }
    }
    var how: String {
        switch game {
        case .bottle: "Drag to tip the bottle. Follow the mouth."
        case .nappy: "Mat down, one hand on her. Tap them in the right order."
        case .rock: "Tap when the moon reaches either side."
        case .catching: "Drag the hat. Catch what comes out."
        case .photo: "Tap when the baby is in the frame and looking."
        case .bump: "Straps on. Tap as the wheel meets each step."
        case .grip: "Brake on, both hands. Keep it in the middle."
        case .dash: "Nice and steady. Tap left or right around the puddles."
        case .ask: "Hold to pluck up the courage. People love to help."
        case .mute: "Hold to mute. Let go when they ask you."
        case .plates: "Tap whatever's nearly full. You've got this."
        case .basket:
            easy ? "She sent it as a message too. She knows you so well." : "Three things and a treat. You had it a second ago."
        }
    }
}
