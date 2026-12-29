import SwiftUI

struct MiniGame: View {
    @StateObject private var p: Play
    let title: String, look: Look, older: Bool, carry: Bool
    init(_ t: Trial, look: Look, older: Bool, auto: Bool, done: @escaping (Double) -> Void) {
        _p = StateObject(wrappedValue: Play(t.game, easy: t.easy, auto: auto, rush: t.rush, finish: done))
        title = t.title
        self.look = look
        self.older = older
        carry = t.carry
    }
    var body: some View {
        TimelineView(.animation) { c in
            VStack(alignment: .leading, spacing: 10) {
                Text(title).font(.loud(20)).foregroundStyle(Ink.ink).fixedSize(horizontal: false, vertical: true)
                Text(p.flash.isEmpty ? p.how : p.flash).font(.biro(19)).foregroundStyle(p.flash.isEmpty ? Ink.biro : Ink.red)
                board.frame(maxWidth: .infinity).frame(height: p.game == .ask ? 380 : 268).clipShape(
                    RoundedRectangle(cornerRadius: 12))
                Bar(value: 1 - p.t / p.length, tint: p.t > p.length - 3 ? Ink.red : Ink.green, height: 8)
            }.onChange(of: c.date) { _, d in p.tick(d) }
        }
    }
    private func sway(_ i: Int) -> CGFloat { CGFloat(sin(p.t * (2 + Double(i) * 0.4) + Double(i))) }
    private func kit(_ i: Int) -> some View {
        let k = p.order[i]
        return Button {
            p.tap(i)
        } label: {
            VStack(spacing: 3) {
                Canvas { c, s in Draw.kit(c, s, k) }.frame(width: 54, height: 44)
                Text(["Old one off", "Wipe", "Wipe again", "Clean one on", "Poppers"][k]).font(.text(13, bold: true))
                    .foregroundStyle(Ink.ink)
            }.frame(width: 98, height: 74).background(RoundedRectangle(cornerRadius: 12).fill(Ink.paper)).overlay(
                RoundedRectangle(cornerRadius: 12).stroke(Ink.ink, lineWidth: 2))
        }.buttonStyle(.plain).opacity(k < p.step ? 0.15 : 1)
    }
    @ViewBuilder private var board: some View {
        GeometryReader { g in
            let w = g.size.width
            let h = g.size.height
            switch p.game {
            case .bottle:
                ZStack {
                    Color(hex: 0xcfe6e4)
                    Canvas { c, s in
                        Draw.bottle(c, s, tip: p.x, want: p.want, near: abs(p.x - p.want) < 0.16, fill: 1 - p.quality)
                    }
                    BabyFace(mood: abs(p.x - p.want) < 0.16 ? .happy : .sad, look: look, older: older).frame(width: 150).position(
                        x: w * 0.27, y: h * 0.62 - (p.want - 0.5) * h * 0.42)
                }.contentShape(Rectangle()).gesture(
                    DragGesture(minimumDistance: 0).onChanged { p.x = min(1, max(0, 1 - Double($0.location.y / h))) })
            case .nappy:
                ZStack {
                    Color(hex: 0xf3d9d4)
                    BabyFace(mood: p.glow > 0 ? .amazed : .happy, look: look, older: older).frame(width: 96).position(
                        x: w / 2 + sin(p.t * 5) * 16, y: 56)
                    ForEach(0..<5, id: \.self) { i in
                        kit(i).position(
                            x: w * [CGFloat(0.18), 0.5, 0.82, 0.32, 0.68][i] + sway(i) * 5, y: h * (i < 3 ? 0.56 : 0.85))
                    }
                }
            case .rock:
                ZStack {
                    Color(hex: 0x24405f)
                    Canvas { c, s in Draw.night(c, s, swing: cos(p.spin), glow: p.glow) }
                    BabyFace(mood: p.score > 5 ? .asleep : p.score > 2 ? .calm : .sad, look: look, older: older).frame(width: 96)
                        .rotationEffect(.degrees(cos(p.spin) * 9)).position(x: w / 2, y: h * 0.66)
                }.contentShape(Rectangle()).onTapGesture { p.swing() }
            case .catching:
                ZStack {
                    Color(hex: 0xd8ead0)
                    Canvas { c, s in
                        for t in p.things { Draw.toy(c, CGPoint(x: t.x * s.width, y: t.y * s.height), t.kind, spin: t.y * 5) }
                        Draw.hat(c, CGPoint(x: p.x * s.width, y: s.height * 0.86), s.width * 0.13, glow: p.glow)
                    }
                    BabyFace(mood: .happy, look: look, older: older).frame(width: 86).position(x: w / 2, y: 46)
                }.contentShape(Rectangle()).gesture(
                    DragGesture(minimumDistance: 0).onChanged { p.x = min(0.95, max(0.05, Double($0.location.x / w))) })
            case .photo:
                ZStack {
                    Color(hex: 0xa9d3e6)
                    Canvas { c, s in Draw.view(c, s) }
                    BabyFace(mood: p.looking ? .happy : .asleep, look: look, older: older).frame(width: 128).position(
                        x: p.want * w, y: h * 0.66)
                    Canvas { c, s in Draw.frame(c, s, glow: p.glow) }
                }.contentShape(Rectangle()).onTapGesture { p.snap() }
            case .bump:
                ZStack {
                    Color(hex: 0xe9dcc4)
                    Canvas { c, s in Draw.steps(c, s, n: p.step, at: p.spin, pram: Color(hex: Palette.pram(look))) }
                }.contentShape(Rectangle()).onTapGesture { p.land() }
            case .grip:
                ZStack {
                    Color(hex: 0xc9dbe8)
                    Canvas { c, s in Draw.gust(c, s, at: p.want, pull: p.x, t: p.t) }
                }.contentShape(Rectangle()).gesture(
                    DragGesture(minimumDistance: 0).onChanged { p.x = min(1, max(0, Double($0.location.x / w))) }.onEnded { _ in
                        p.x = 0.5
                    })
            case .dash:
                ZStack {
                    Color(hex: 0xd9d2c4)
                    Canvas { c, s in
                        Draw.pavement(
                            c, s, p.things, lane: p.lane, t: p.t, glow: p.glow, pram: Color(hex: Palette.pram(look)))
                    }
                    BabyFace(mood: p.glow > 0 ? .amazed : .happy, look: look, older: older).frame(width: 46).position(
                        x: w * (0.2 + 0.3 * Double(p.lane)), y: h * 0.78)
                }.animation(.easeOut(duration: 0.12), value: p.lane).contentShape(Rectangle()).gesture(
                    DragGesture(minimumDistance: 0).onEnded { v in
                        p.lane = min(2, max(0, p.lane + (v.location.x < w / 2 ? -1 : 1)))
                    })
            case .mute: MuteBoard(p: p, look: look, older: older)
            case .plates: PlatesBoard(p: p)
            case .basket: BasketBoard(p: p)
            case .ask:
                ZStack(alignment: .bottom) {
                    Set3D(cue: p.score >= 1 ? 1 : 0) {
                        Stage(carry ? .steps : .ask, look: look, episode: older ? 5 : 1, mood: .calm)
                    }
                    VStack(spacing: 8) {
                        if p.score < 1 {
                            Text(Trouble.asking[p.step]).font(.biro(21)).multilineTextAlignment(.center).padding(.horizontal, 14)
                                .padding(
                                    .vertical, 7
                                ).background(RoundedRectangle(cornerRadius: 14).fill(Ink.paper))
                            Spacer(minLength: 0)
                            Bar(value: p.score, tint: Ink.green, height: 12)
                            Text(p.held ? "You're a natural! Nearly" : "Hold here").font(.text(20, bold: true)).foregroundStyle(
                                .white
                            )
                            .frame(
                                maxWidth: .infinity, minHeight: 54
                            ).background(RoundedRectangle(cornerRadius: 14).fill(p.held ? Ink.green : Ink.red))
                        } else {
                            Text("\"Of course.\"").font(.biro(24)).padding(.horizontal, 18).padding(.vertical, 6).background(
                                RoundedRectangle(cornerRadius: 14).fill(Ink.yellow))
                            Spacer(minLength: 0)
                        }
                    }.padding(12)
                }.contentShape(Rectangle()).gesture(
                    DragGesture(minimumDistance: 0).onChanged { _ in p.held = true }.onEnded { _ in p.held = false })
            }
        }
    }
}
