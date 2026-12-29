import SwiftUI

/// The eight little games share one clock, one score and one rule: ten seconds or so, and never a dead end.
final class Play: ObservableObject {
    struct Thing: Identifiable { let id = UUID(); var x: Double, y: Double, vx: Double, vy: Double, kind: Int, hit = false }
    let game: Game, easy: Bool, auto: Bool, finish: (Double) -> Void
    @Published var t = 0.0; @Published var score = 0.0; @Published var x = 0.5; @Published var y = 0.5; @Published var things: [Thing] = []; @Published var step = 0; @Published var order: [Int] = []; @Published var flash = ""; @Published var over = false
    var held = false, want = 0.5, spin = 0.0, tries = 0, wrong = 0, lane = 1, glow = 0.0, seed = Dice(UInt64.random(in: 1...9_999_999)); private var last: Date?, spawn = 0.0, tapped = -1
    let length: Double
    init(_ g: Game, easy: Bool, auto: Bool, finish: @escaping (Double) -> Void) { game = g; self.easy = easy; self.auto = auto; self.finish = finish; length = [.bottle: 9, .nappy: 20, .rock: 10, .catching: 11, .photo: 14, .bump: 16, .grip: 8, .dash: 10, .ask: 30][g]!; order = Array(0..<5).shuffled() }
    func tick(_ now: Date) {
        guard !over else { return }; let dt = min(0.05, last.map { now.timeIntervalSince($0) } ?? 0); last = now; guard dt > 0 else { return }; t += dt; glow = max(0, glow - dt * 2)
        switch game {
        case .bottle: want = 0.5 + 0.30 * sin(t * (easy ? 0.7 : 1.05)) + 0.09 * sin(t * 2.3); if auto { x += (want - x) * dt * 4 }; if abs(x - want) < (easy ? 0.20 : 0.13) { score += dt / (length * 0.78) }
        case .nappy: if auto, t > Double(step + 1) * 1.3 { tap(order.firstIndex(of: step)!) }
        case .rock: spin = t * (easy ? 2.3 : 2.9); if auto { let k = Int((spin / .pi).rounded()); if abs(spin / .pi - Double(k)) < 0.05 && k != tapped { swing() } }
        case .catching: spawn -= dt; if spawn <= 0 && t < length - 2 { spawn = easy ? 1.25 : 0.95; let to = seed.unit() * 0.8 + 0.1; things.append(Thing(x: 0.5, y: 0.12, vx: (to - 0.5) / 1.6, vy: -0.32, kind: tries % 4)); tries += 1 }
            if auto, let n = things.filter({ !$0.hit && $0.vy > 0 }).max(by: { $0.y < $1.y }) { x += (n.x - x) * dt * 9 }
            for i in things.indices { things[i].x += things[i].vx * dt; things[i].y += things[i].vy * dt; things[i].vy += 0.82 * dt; if !things[i].hit && things[i].vy > 0 && abs(things[i].y - 0.80) < 0.05 && abs(things[i].x - x) < (easy ? 0.17 : 0.13) { things[i].hit = true; score += 1; glow = 1; Sound.shared.play(.pop); Buzz.tap() } }; things.removeAll { $0.hit || $0.y > 1.2 }
        case .photo: want = 0.5 + 0.42 * sin(t * (easy ? 0.9 : 1.3)); if auto && abs(want - 0.5) < 0.05 && looking && glow <= 0 { snap() }
        case .bump: spin += dt * (easy ? 0.75 : 1.05); if spin > 1 { spin = 0; wrong += 1; next(0.2) } else if auto && spin > 0.76 { land() }
        case .grip: want += (sin(t * 1.9) * 0.55 + sin(t * 3.7) * 0.4) * dt * (easy ? 0.55 : 0.9); let pull = auto ? 0.5 - want : (x - 0.5); want = min(1, max(0, want + pull * dt * 2.4)); if abs(want - 0.5) < 0.24 { score += dt / (length * 0.85) }
        case .dash: spawn -= dt; if spawn <= 0 && t < length - 1.6 { spawn = easy ? 1.15 : 0.85; tries += 1; things.append(Thing(x: Double(Int(seed.next() % 3)), y: -0.15, vx: 0, vy: easy ? 0.5 : 0.66, kind: tries % 3)) }
            if auto, let n = things.filter({ $0.y > 0.2 && $0.y < 0.8 }).first, Int(n.x) == lane { lane = lane == 1 ? (things.contains { Int($0.x) == 0 && $0.y > 0.2 } ? 2 : 0) : 1 }
            for i in things.indices { things[i].y += things[i].vy * dt; if !things[i].hit && abs(things[i].y - 0.80) < 0.06 && Int(things[i].x) == lane { things[i].hit = true; wrong += 1; glow = 1; Buzz.thud(); Sound.shared.play(.poor, 0.4) } }; things.removeAll { $0.y > 1.2 }
        case .ask: if held || auto { score = min(1, score + dt / (easy ? 2.6 : 3.4)) } else { score = max(0, score - dt * 0.5) }; let k = min(3, Int(score * 4)); if k != step { step = k; Sound.shared.play(.tap, 0.4); Buzz.tap() }; if score >= 1 { end() }
        }
        if t >= length { end() }
    }
    func tap(_ i: Int) { guard !over else { return }; if order[i] == step { step += 1; Sound.shared.play(.pop); Buzz.tap(); if step == 5 { end() } } else if order[i] > step { wrong += 1; glow = 1; flash = ["Not yet. Not yet!", "That is the clean one!", "In what world, Dad?"][wrong % 3]; Buzz.bad(); Sound.shared.play(.poor, 0.4) } }
    func swing() { let k = Int((spin / .pi).rounded()), off = abs(spin / .pi - Double(k)); guard k != tapped else { return }; tapped = k; tries += 1; if off < (easy ? 0.27 : 0.19) { score += 1; glow = 1; Buzz.tap(); Sound.shared.play(.coo, 0.25) } else { flash = "Easy. Easy." ; Buzz.bad() } }
    var looking: Bool { sin(t * 2.1) + 0.5 * sin(t * 3.3) > -0.15 }
    func snap() { guard glow <= 0 else { return }; glow = 1; tries += 1; Sound.shared.play(.shutter); Buzz.tap(); let q = max(0, 1 - abs(want - 0.5) * 2.6) * (looking ? 1 : 0.35); score = max(score, q); flash = !looking ? "Eyes shut." : q > 0.8 ? "That is the one!" : q > 0.5 ? "Not bad. Bit of thumb." : "Lovely picture of a bin."; if tries == 3 || q > 0.9 { over = true; let s = score; DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) { self.finish(s) } } }
    func land() { let q = max(0, 1 - max(0, abs(spin - 0.80) - (easy ? 0.09 : 0.05)) * 4); next(q) }
    private func next(_ q: Double) { score += q; step += 1; spin = 0; glow = q; flash = q > 0.8 ? "Bump." : q > 0.4 ? "Bump!" : "BUMP."; q > 0.6 ? Buzz.tap() : Buzz.thud(); Sound.shared.play(.step); if step == 6 { end() } }
    var quality: Double { switch game { case .bottle, .grip: min(1, score); case .nappy: step < 5 ? Double(step) * 0.1 : max(0.15, 1 - Double(wrong) * 0.16 - max(0, t - 9) * 0.05); case .rock: min(1, score / (easy ? 5 : 7)); case .catching: min(1, score / max(1, Double(tries) * 0.85)); case .photo: score; case .bump: score / 6; case .dash: max(0, 1 - Double(wrong) * 0.2); case .ask: 1 } }
    func end() { guard !over else { return }; over = true; let q = quality; DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { self.finish(q) } }
    var how: String { switch game { case .bottle: "Drag to tip the bottle. Follow the mouth."; case .nappy: "Tap them in the right order. The baby will not help."; case .rock: "Tap when the moon reaches either side."; case .catching: "Drag the hat. Catch what comes out."; case .photo: "Tap when the baby is in the frame and looking."; case .bump: "Tap as the wheel meets the step."; case .grip: "Pull against it. Keep it in the middle."; case .dash: "Tap left or right. Mind the puddles."; case .ask: "Hold to find your nerve. Let go and it slips away." } }
}

struct MiniGame: View {
    @StateObject private var p: Play; let title: String, look: Look
    init(_ t: Trial, look: Look, auto: Bool, done: @escaping (Double) -> Void) { _p = StateObject(wrappedValue: Play(t.game, easy: t.easy, auto: auto, finish: done)); title = t.title; self.look = look }
    var body: some View {
        TimelineView(.animation) { c in
            VStack(alignment: .leading, spacing: 10) {
                Text(title).font(.loud(20)).foregroundStyle(Ink.ink).fixedSize(horizontal: false, vertical: true)
                Text(p.flash.isEmpty ? p.how : p.flash).font(.biro(19)).foregroundStyle(p.flash.isEmpty ? Ink.biro : Ink.red)
                board.frame(maxWidth: .infinity).frame(height: 268).clipShape(RoundedRectangle(cornerRadius: 12))
                Bar(value: 1 - p.t / p.length, tint: p.t > p.length - 3 ? Ink.red : Ink.green, height: 8)
            }.onChange(of: c.date) { _, d in p.tick(d) }
        }
    }
    private func sway(_ i: Int) -> CGFloat { CGFloat(sin(p.t * (2 + Double(i) * 0.4) + Double(i))) }
    private func kit(_ i: Int) -> some View { let k = p.order[i]; return Button { p.tap(i) } label: { VStack(spacing: 3) { Canvas { c, s in Draw.kit(c, s, k) }.frame(width: 54, height: 44); Text(["Old one off", "Wipe", "Wipe again", "Clean one on", "Poppers"][k]).font(.text(13, bold: true)).foregroundStyle(Ink.ink) }.frame(width: 98, height: 74).background(RoundedRectangle(cornerRadius: 12).fill(Ink.paper)).overlay(RoundedRectangle(cornerRadius: 12).stroke(Ink.ink, lineWidth: 2)) }.buttonStyle(.plain).opacity(k < p.step ? 0.15 : 1) }
    @ViewBuilder private var board: some View {
        GeometryReader { g in let w = g.size.width, h = g.size.height
            switch p.game {
            case .bottle: ZStack { Color(hex: 0xcfe6e4); Canvas { c, s in Draw.bottle(c, s, tip: p.x, want: p.want, near: abs(p.x - p.want) < 0.16, fill: 1 - p.quality) }; BabyFace(mood: abs(p.x - p.want) < 0.16 ? .happy : .sad, look: look).frame(width: 150).position(x: w * 0.27, y: h * 0.62 - (p.want - 0.5) * h * 0.42) }.contentShape(Rectangle()).gesture(DragGesture(minimumDistance: 0).onChanged { p.x = min(1, max(0, 1 - $0.location.y / h)) })
            case .nappy: ZStack { Color(hex: 0xf3d9d4); BabyFace(mood: p.glow > 0 ? .amazed : .happy, look: look).frame(width: 96).position(x: w / 2 + sin(p.t * 5) * 16, y: 56); ForEach(0..<5, id: \.self) { i in kit(i).position(x: w * [CGFloat(0.18), 0.5, 0.82, 0.32, 0.68][i] + sway(i) * 5, y: h * (i < 3 ? 0.56 : 0.85)) } }
            case .rock: ZStack { Color(hex: 0x24405f); Canvas { c, s in Draw.night(c, s, swing: cos(p.spin), glow: p.glow) }; BabyFace(mood: p.score > 5 ? .asleep : p.score > 2 ? .calm : .sad, look: look).frame(width: 96).rotationEffect(.degrees(cos(p.spin) * 9)).position(x: w / 2, y: h * 0.66) }.contentShape(Rectangle()).onTapGesture { p.swing() }
            case .catching: ZStack { Color(hex: 0xd8ead0); Canvas { c, s in for t in p.things { Draw.toy(c, CGPoint(x: t.x * s.width, y: t.y * s.height), t.kind, spin: t.y * 5) }; Draw.hat(c, CGPoint(x: p.x * s.width, y: s.height * 0.86), s.width * 0.13, glow: p.glow) }; BabyFace(mood: .happy, look: look).frame(width: 86).position(x: w / 2, y: 46) }.contentShape(Rectangle()).gesture(DragGesture(minimumDistance: 0).onChanged { p.x = min(0.95, max(0.05, $0.location.x / w)) })
            case .photo: ZStack { Color(hex: 0xa9d3e6); Canvas { c, s in Draw.view(c, s) }; BabyFace(mood: p.looking ? .happy : .asleep, look: look).frame(width: 128).position(x: p.want * w, y: h * 0.66); Canvas { c, s in Draw.frame(c, s, glow: p.glow) } }.contentShape(Rectangle()).onTapGesture { p.snap() }
            case .bump: ZStack { Color(hex: 0xe9dcc4); Canvas { c, s in Draw.steps(c, s, n: p.step, at: p.spin, pram: Color(hex: Palette.prams[look.pram % 5])) } }.contentShape(Rectangle()).onTapGesture { p.land() }
            case .grip: ZStack { Color(hex: 0xc9dbe8); Canvas { c, s in Draw.gust(c, s, at: p.want, pull: p.x, t: p.t) } }.contentShape(Rectangle()).gesture(DragGesture(minimumDistance: 0).onChanged { p.x = min(1, max(0, $0.location.x / w)) }.onEnded { _ in p.x = 0.5 })
            case .dash: ZStack { Color(hex: 0xd9d2c4); Canvas { c, s in Draw.pavement(c, s, p.things, lane: p.lane, t: p.t, glow: p.glow, pram: Color(hex: Palette.prams[look.pram % 5])) }; BabyFace(mood: p.glow > 0 ? .amazed : .happy, look: look).frame(width: 46).position(x: w * (0.2 + 0.3 * Double(p.lane)), y: h * 0.78) }.animation(.easeOut(duration: 0.12), value: p.lane).contentShape(Rectangle()).gesture(DragGesture(minimumDistance: 0).onEnded { v in p.lane = min(2, max(0, p.lane + (v.location.x < w / 2 ? -1 : 1))) })
            case .ask: ZStack { Color(hex: 0xe8dcc6); VStack(spacing: 18) { Text(Trouble.asking[p.step]).font(.biro(p.step == 3 ? 27 : 23)).multilineTextAlignment(.center).padding(16).frame(maxWidth: .infinity, minHeight: 96).background(RoundedRectangle(cornerRadius: 16).fill(Ink.paper)); Bar(value: p.score, tint: Ink.green, height: 18); Text(p.held ? "Keep going, Dad" : "Hold here").font(.text(20, bold: true)).foregroundStyle(.white).frame(maxWidth: .infinity, minHeight: 60).background(RoundedRectangle(cornerRadius: 14).fill(p.held ? Ink.green : Ink.red)) }.padding(16) }.contentShape(Rectangle()).gesture(DragGesture(minimumDistance: 0).onChanged { _ in p.held = true }.onEnded { _ in p.held = false })
            }
        }
    }
}

/// Everything in the little games is drawn here, with a pen-and-paper line round it.
enum Draw {
    static let ink = Ink.ink
    static func shape(_ c: GraphicsContext, _ p: Path, _ f: Color, _ w: CGFloat = 2.5) { c.fill(p, with: .color(f)); c.stroke(p, with: .color(ink), style: StrokeStyle(lineWidth: w, lineCap: .round, lineJoin: .round)) }
    static func oval(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> Path { Path(ellipseIn: CGRect(x: x - w / 2, y: y - h / 2, width: w, height: h)) }
    static func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat = 6) -> Path { Path(roundedRect: CGRect(x: x - w / 2, y: y - h / 2, width: w, height: h), cornerRadius: r) }
    static func line(_ c: GraphicsContext, _ pts: [CGPoint], _ w: CGFloat = 2.5, _ col: Color = ink) { var p = Path(); p.addLines(pts); c.stroke(p, with: .color(col), style: StrokeStyle(lineWidth: w, lineCap: .round, lineJoin: .round)) }

    static func bottle(_ c: GraphicsContext, _ s: CGSize, tip: Double, want: Double, near: Bool, fill: Double) {
        var g = c; g.translateBy(x: s.width * 0.73, y: s.height * 0.60 - (tip - 0.5) * s.height * 0.42); g.rotate(by: .degrees(-12))
        shape(g, box(18, 0, 116, 54, 14), .white.opacity(0.75)); g.fill(box(18 + 52 * (1 - fill), 0, max(6, 104 * fill), 44, 10), with: .color(Color(hex: 0xfff6df))); for i in 0..<4 { line(g, [CGPoint(x: -14 + CGFloat(i) * 22, y: 24), CGPoint(x: -14 + CGFloat(i) * 22, y: 14)], 2, ink.opacity(0.5)) }
        shape(g, box(-46, 0, 18, 58, 5), Ink.yellow); shape(g, oval(-64, 0, 24, 28), Color(hex: 0xe9b48a)); shape(g, oval(-77, 0, 13, 13), Color(hex: 0xe9b48a)); if near { for i in 0..<3 { c.fill(oval(s.width * 0.47, s.height * 0.2 + CGFloat(i) * 13, 7, 7), with: .color(Ink.red.opacity(0.8 - Double(i) * 0.2))) } }
    }
    static func kit(_ c: GraphicsContext, _ s: CGSize, _ k: Int) {
        let x = s.width / 2, y = s.height / 2; func nappy(_ f: Color) { var p = Path(); p.move(to: CGPoint(x: x - 22, y: y - 15)); p.addLine(to: CGPoint(x: x + 22, y: y - 15)); p.addLine(to: CGPoint(x: x + 22, y: y - 4)); p.addQuadCurve(to: CGPoint(x: x + 8, y: y + 16), control: CGPoint(x: x + 9, y: y)); p.addLine(to: CGPoint(x: x - 8, y: y + 16)); p.addQuadCurve(to: CGPoint(x: x - 22, y: y - 4), control: CGPoint(x: x - 9, y: y)); p.closeSubpath(); shape(c, p, f) }
        switch k { case 0: nappy(Color(hex: 0xd9c08a)); for i in 0..<3 { var q = Path(); let a = x - 12 + CGFloat(i) * 12; q.move(to: CGPoint(x: a, y: 5)); q.addQuadCurve(to: CGPoint(x: a, y: 0), control: CGPoint(x: a + 5, y: 3)); c.stroke(q, with: .color(Ink.green), lineWidth: 2) }
        case 1, 2: shape(c, box(x, y + 6, 40, 22, 5), Ink.sky); var p = Path(); p.move(to: CGPoint(x: x - 11, y: y - 2)); p.addQuadCurve(to: CGPoint(x: x + 9, y: y - 2), control: CGPoint(x: x - 8, y: y - 26)); p.closeSubpath(); shape(c, p, .white); if k == 2 { shape(c, oval(x + 17, y - 9, 13, 13), Ink.yellow, 2) }
        case 3: nappy(.white); c.fill(oval(x, y - 6, 8, 8), with: .color(Ink.pink)); default: shape(c, box(x, y, 40, 30, 8), Ink.pink); for i in 0..<3 { shape(c, oval(x - 12 + CGFloat(i) * 12, y, 7, 7), .white, 1.8) } }
    }
    static func night(_ c: GraphicsContext, _ s: CGSize, swing: Double, glow: Double) {
        for i in 0..<18 { let x = CGFloat((i * 71) % 100) / 100 * s.width, y = CGFloat((i * 37) % 60) / 100 * s.height; c.fill(oval(x, y, 3, 3), with: .color(.white.opacity(0.55))) }
        for q in [0.14, 0.86] { c.stroke(oval(s.width * q, s.height * 0.24, 54, 54), with: .color(.white.opacity(0.65)), style: StrokeStyle(lineWidth: 2.5, dash: [5, 5])) }
        let x = s.width * (0.5 + 0.36 * swing), y = s.height * (0.24 + 0.05 * (1 - swing * swing)); c.fill(oval(x, y, 44 + glow * 16, 44 + glow * 16), with: .color(Ink.yellow.opacity(0.25 + glow * 0.3))); c.fill(oval(x, y, 40, 40), with: .color(Ink.yellow)); c.fill(oval(x + 9, y - 5, 33, 33), with: .color(Color(hex: 0x24405f)))
        var p = Path(); p.addArc(center: CGPoint(x: s.width / 2, y: s.height * 0.60), radius: 84, startAngle: .degrees(22 + swing * 8), endAngle: .degrees(158 + swing * 8), clockwise: false); p.closeSubpath(); shape(c, p, Ink.green)
    }
    static func toy(_ c: GraphicsContext, _ p: CGPoint, _ k: Int, spin: Double) {
        var g = c; g.translateBy(x: p.x, y: p.y); g.rotate(by: .radians(spin)); switch k { case 0: shape(g, oval(0, 0, 30, 30), .clear, 7); g.stroke(oval(0, 0, 30, 30), with: .color(Ink.red), lineWidth: 4); shape(g, oval(0, -16, 14, 14), Ink.yellow, 2)
        case 1: var q = Path(); q.addLines([CGPoint(x: -20, y: -8), CGPoint(x: 20, y: 0), CGPoint(x: -20, y: 8)]); q.closeSubpath(); shape(g, q, Color(hex: 0xe8762c)); line(g, [CGPoint(x: -20, y: 0), CGPoint(x: -31, y: -7)], 4, Ink.green); line(g, [CGPoint(x: -20, y: 0), CGPoint(x: -31, y: 6)], 4, Ink.green)
        case 2: shape(g, box(0, 0, 14, 34, 7), Color(hex: 0xc79a6b)); shape(g, oval(0, -18, 22, 26), Color(hex: 0xc79a6b)); default: shape(g, oval(0, 5, 28, 24), Color(hex: 0x9fb2c4)); shape(g, oval(0, -11, 22, 20), Color(hex: 0x9fb2c4)); shape(g, oval(-10, -20, 9, 9), Color(hex: 0x9fb2c4)); shape(g, oval(10, -20, 9, 9), Color(hex: 0x9fb2c4)); g.fill(oval(-4, -12, 3, 3), with: .color(ink)); g.fill(oval(4, -12, 3, 3), with: .color(ink)) }
    }
    static func hat(_ c: GraphicsContext, _ p: CGPoint, _ r: CGFloat, glow: Double) { var q = Path(); q.move(to: CGPoint(x: p.x - r, y: p.y - 12)); q.addQuadCurve(to: CGPoint(x: p.x + r, y: p.y - 12), control: CGPoint(x: p.x, y: p.y + 58 + glow * 8)); q.closeSubpath(); shape(c, q, Color(hex: 0x27406b), 3); shape(c, oval(p.x, p.y - 12, r * 2, 14), Color(hex: 0x16294a), 3); shape(c, oval(p.x, p.y + 27, 14, 14), Ink.yellow, 2) }
    static func view(_ c: GraphicsContext, _ s: CGSize) {
        c.fill(Path(CGRect(x: 0, y: s.height * 0.72, width: s.width, height: s.height)), with: .color(Color(hex: 0xb9c59a))); let x = s.width * 0.5, b = s.height * 0.74; for (q, w, h) in [(0.12, 70.0, 74.0), (0.30, 54, 96), (0.72, 74, 84), (0.90, 60, 66)] { c.fill(Path(CGRect(x: s.width * q - w / 2, y: b - h, width: w, height: h)), with: .color(Color(hex: 0xd9b98d))); for i in 0..<6 { c.fill(Path(CGRect(x: s.width * q - w / 2 + 10 + CGFloat(i % 3) * w / 3.4, y: b - h + 14 + CGFloat(i / 3) * 26, width: 9, height: 14)), with: .color(Color(hex: 0x7b93a3))) } }
        shape(c, Path(CGRect(x: x - 17, y: b - 146, width: 34, height: 146)), Color(hex: 0xe5c98f), 2); shape(c, box(x, b - 138, 42, 42, 2), Color(hex: 0xe5c98f), 2); shape(c, oval(x, b - 138, 32, 32), .white, 2); line(c, [CGPoint(x: x, y: b - 138), CGPoint(x: x, y: b - 150)], 2); line(c, [CGPoint(x: x, y: b - 138), CGPoint(x: x + 8, y: b - 134)], 2); var r = Path(); r.addLines([CGPoint(x: x - 21, y: b - 159), CGPoint(x: x, y: b - 194), CGPoint(x: x + 21, y: b - 159)]); r.closeSubpath(); shape(c, r, Color(hex: 0x6b7f56), 2)
    }
    static func frame(_ c: GraphicsContext, _ s: CGSize, glow: Double) { let r = CGRect(x: s.width * 0.22, y: 12, width: s.width * 0.56, height: s.height - 24), L: CGFloat = 26; for (x, y, a, b) in [(r.minX, r.minY, 1.0, 1.0), (r.maxX, r.minY, -1, 1), (r.minX, r.maxY, 1, -1), (r.maxX, r.maxY, -1, -1)] { line(c, [CGPoint(x: x + L * a, y: y), CGPoint(x: x, y: y), CGPoint(x: x, y: y + L * b)], 5, .white) }; if glow > 0 { c.fill(Path(CGRect(origin: .zero, size: s)), with: .color(.white.opacity(glow * 0.8))) } }
    static func pram(_ c: GraphicsContext, _ x: CGFloat, _ y: CGFloat, _ col: Color, _ k: CGFloat = 1) { var g = c; g.translateBy(x: x, y: y); g.scaleBy(x: k, y: k); line(g, [CGPoint(x: -26, y: 14), CGPoint(x: 22, y: 34)], 4); line(g, [CGPoint(x: 26, y: 14), CGPoint(x: -22, y: 34)], 4); line(g, [CGPoint(x: -34, y: -4), CGPoint(x: -56, y: -24)], 5); var b = Path(); b.move(to: CGPoint(x: -36, y: -8)); b.addLine(to: CGPoint(x: 36, y: -8)); b.addQuadCurve(to: CGPoint(x: -36, y: -8), control: CGPoint(x: 0, y: 56)); b.closeSubpath(); shape(g, b, col, 3); var h = Path(); h.move(to: CGPoint(x: 4, y: -8)); h.addArc(center: CGPoint(x: 4, y: -8), radius: 33, startAngle: .degrees(270), endAngle: .degrees(0), clockwise: false); h.closeSubpath(); shape(g, h, col, 3); for w in [-22.0, 22] { shape(g, oval(w, 38, 26, 26), .white, 5); g.fill(oval(w, 38, 6, 6), with: .color(ink)) } }
    static func steps(_ c: GraphicsContext, _ s: CGSize, n: Int, at: Double, pram col: Color) {
        let sw = s.width / 7, sh: CGFloat = 22, top: CGFloat = 106; var p = Path(); p.move(to: CGPoint(x: 0, y: top)); for i in 0..<7 { p.addLine(to: CGPoint(x: sw * CGFloat(i + 1), y: top + sh * CGFloat(i))); p.addLine(to: CGPoint(x: sw * CGFloat(i + 1), y: top + sh * CGFloat(i + 1))) }; p.addLine(to: CGPoint(x: s.width, y: s.height)); p.addLine(to: CGPoint(x: 0, y: s.height)); p.closeSubpath(); shape(c, p, Color(hex: 0xc9b79a), 3)
        let k = min(5, n); pram(c, sw * (CGFloat(k) + 0.55) + sw * 0.8 * at, top + sh * CGFloat(k) - 44 + (at > 0.8 ? (at - 0.8) * 60 : -sin(at * .pi) * 3), col, 0.86)
        c.fill(box(s.width / 2, s.height - 24, s.width - 60, 20, 10), with: .color(Ink.paper)); c.fill(box(30 + (s.width - 60) * 0.80, s.height - 24, (s.width - 60) * 0.17, 20, 8), with: .color(Color(hex: 0x7cc08a))); c.stroke(box(s.width / 2, s.height - 24, s.width - 60, 20, 10), with: .color(ink), lineWidth: 2.5); shape(c, oval(30 + (s.width - 60) * at, s.height - 24, 24, 24), Ink.red)
    }
    static func gust(_ c: GraphicsContext, _ s: CGSize, at: Double, pull: Double, t: Double) {
        for i in 0..<6 { let y = 22 + CGFloat(i) * 36, o = CGFloat((t * 190 + Double(i) * 83).truncatingRemainder(dividingBy: Double(s.width) + 90)) - 70; var p = Path(); p.move(to: CGPoint(x: o, y: y)); p.addQuadCurve(to: CGPoint(x: o + 62, y: y), control: CGPoint(x: o + 30, y: y - 13)); c.stroke(p, with: .color(.white.opacity(0.85)), style: StrokeStyle(lineWidth: 3.5, lineCap: .round)) }
        c.fill(box(s.width / 2, s.height * 0.5, s.width * 0.48, s.height * 0.78, 14), with: .color(.white.opacity(0.35))); c.stroke(box(s.width / 2, s.height * 0.5, s.width * 0.48, s.height * 0.78, 14), with: .color(ink.opacity(0.6)), style: StrokeStyle(lineWidth: 2.5, dash: [7, 6]))
        let x = s.width * at, y = s.height * 0.46 + sin(t * 9) * 4, hand = CGPoint(x: s.width * (0.5 + (pull - 0.5) * 0.6), y: s.height * 0.92); line(c, [CGPoint(x: x, y: y + 20), hand], 6, Color(hex: 0x7a5a3a)); var u = Path(); u.addArc(center: CGPoint(x: x, y: y + 14), radius: 58, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false); u.closeSubpath(); shape(c, u, Ink.red, 3); for q in [-0.33, 0.33] { var r = Path(); r.move(to: CGPoint(x: x, y: y - 44)); r.addQuadCurve(to: CGPoint(x: x + 58 * q, y: y + 14), control: CGPoint(x: x + 66 * q, y: y - 24)); c.stroke(r, with: .color(ink), lineWidth: 2.5) }; line(c, [CGPoint(x: x, y: y - 44), CGPoint(x: x, y: y - 54)], 4); shape(c, oval(hand.x, hand.y, 34, 28), Color(hex: 0xe5ac85), 3)
    }
    static func pavement(_ c: GraphicsContext, _ s: CGSize, _ things: [Play.Thing], lane: Int, t: Double, glow: Double, pram col: Color) {
        let off = CGFloat((t * 150).truncatingRemainder(dividingBy: 54)); for i in -1..<8 { line(c, [CGPoint(x: 0, y: CGFloat(i) * 54 + off), CGPoint(x: s.width, y: CGFloat(i) * 54 + off)], 1.5, ink.opacity(0.18)) }; for q in [0.35, 0.65] { line(c, [CGPoint(x: s.width * q, y: 0), CGPoint(x: s.width * q, y: s.height)], 1.5, ink.opacity(0.18)) }
        for o in things { let x = s.width * (0.2 + 0.3 * o.x), y = o.y * s.height; switch o.kind { case 0: c.fill(oval(x, y, 74, 34), with: .color(Color(hex: 0x7fb2cc))); c.stroke(oval(x - 6, y - 2, 40, 14), with: .color(.white.opacity(0.7)), lineWidth: 2); case 1: var p = Path(); p.addLines([CGPoint(x: x - 19, y: y + 18), CGPoint(x: x - 4, y: y - 26), CGPoint(x: x + 4, y: y - 26), CGPoint(x: x + 19, y: y + 18)]); p.closeSubpath(); shape(c, p, Color(hex: 0xe8762c)); line(c, [CGPoint(x: x - 11, y: y), CGPoint(x: x + 11, y: y)], 7, .white); default: shape(c, oval(x, y, 44, 26), Color(hex: 0x8d97a3)); shape(c, oval(x + 19, y - 13, 18, 17), Color(hex: 0x5f7d78)); c.fill(oval(x + 21, y - 14, 3.5, 3.5), with: .color(ink)); line(c, [CGPoint(x: x + 28, y: y - 12), CGPoint(x: x + 35, y: y - 10)], 4, Ink.yellow) } }
        let x = s.width * (0.2 + 0.3 * Double(lane)) + (glow > 0 ? sin(glow * 30) * 5 : 0), y = s.height * 0.80; for d in [-28.0, 28] { shape(c, box(x + d, y + 26, 11, 24, 4), ink, 1); shape(c, box(x + d * 0.8, y - 34, 8, 16, 3), ink, 1) }; shape(c, box(x, y - 4, 54, 74, 25), col, 3); shape(c, box(x, y - 6, 40, 54, 19), Ink.paper, 2)
    }
}
