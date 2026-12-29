import SwiftUI

/// The page before All at Once.
struct RushIntro: View {
    @EnvironmentObject var g: Director
    var body: some View {
        Page(title: "All at Once", note: "One walk. One shop. What could possibly happen?", back: { g.go(.title) }) {
            Card {
                VStack(alignment: .leading, spacing: 16) {
                    line(
                        "heart.fill", Ink.pink, "Home rings",
                        "Your wife would love a few bits from the shop. You won't need to write it down. (You will.)")
                    line(
                        "speaker.wave.3.fill", Ink.yellow, "\(g.me.look.babyName) cries",
                        "She's telling you something. Loudly. Read the clue.")
                    line("cloud.rain.fill", Ink.sky, "It rains", "Cover on for her first. You're washable.")
                    line(
                        "briefcase.fill", Ink.sand, "Work rings",
                        "On your day off! You can always let it ring. It's very freeing.")
                }.padding(.top, 12)
            }
            Text("Follow the arrows. When something comes up, Dad stops safely and puts the brake on. About five minutes.").font(
                .biro(20)
            ).foregroundStyle(
                Ink.biro
            ).multilineTextAlignment(.center)
            if let b = g.me.rush { Text("Your best: \(b)").font(.loud(20)) }
        } foot: {
            Button("Off we go") { g.startRush() }.buttonStyle(BigButton())
        }
    }
    private func line(_ s: String, _ c: Color, _ a: String, _ b: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: s).font(.system(size: 22)).frame(width: 50, height: 50).background(Circle().fill(c)).overlay(
                Circle().stroke(Ink.ink, lineWidth: 2))
            VStack(alignment: .leading, spacing: 1) {
                Text(a).font(.text(19, bold: true))
                Text(b).font(.text(16)).foregroundStyle(Ink.grey).fixedSize(horizontal: false, vertical: true)
            }
        }.accessibilityElement(children: .combine)
    }
}

/// How calm everybody is, and how far the shop is.
struct RushTop: View {
    let r: Rush, left: Double
    var body: some View {
        VStack(spacing: 5) {
            HStack(spacing: 8) {
                Text("Calm").font(.text(16, bold: true))
                Bar(value: r.calm / 100, tint: r.calm < 35 ? Ink.red : r.calm < 65 ? Color(hex: 0xe9a13b) : Ink.green, height: 11)
                    .frame(width: 100)
            }
            Text(left < 900 ? "Corner shop, \(Int(left / 10) * 10) m" : "Corner shop").font(.text(15, bold: true))
                .monospacedDigit()
        }.padding(.horizontal, 14).padding(.vertical, 8).background(RoundedRectangle(cornerRadius: 14).fill(Ink.paper)).overlay(
            RoundedRectangle(cornerRadius: 14).stroke(Ink.ink, lineWidth: 2.5)
        ).accessibilityElement(children: .combine)
    }
}

/// Two buttons at most: the phone when it rings, and the pram when it needs something.
struct RushButtons: View {
    @EnvironmentObject var g: Director
    let r: Rush
    var body: some View {
        HStack(alignment: .bottom) {
            if let p = r.phone {
                Button {
                    g.answer(p)
                } label: {
                    Shaking {
                        VStack(spacing: 1) {
                            Image(systemName: p == .home ? "heart.fill" : "briefcase.fill").font(.system(size: 26))
                            Text(p == .home ? "Home" : "Work").font(.text(17, bold: true))
                            Text(r.open.contains(.home) && r.open.contains(.work) ? "Work, too" : "Ringing").font(.text(13))
                        }.foregroundStyle(Ink.ink).frame(width: 96, height: 96).background(
                            RoundedRectangle(cornerRadius: 22).fill(p == .home ? Ink.pink : Ink.sand)
                        ).overlay(RoundedRectangle(cornerRadius: 22).stroke(Ink.ink, lineWidth: 3))
                    }
                }.buttonStyle(.plain).accessibilityLabel(p == .home ? "Home is ringing. Answer" : "Work is ringing. Answer")
            }
            Spacer()
            if let p = r.pram {
                Button {
                    g.answer(p)
                } label: {
                    VStack(spacing: 4) {
                        ZStack(alignment: .topTrailing) {
                            Circle().fill(p == .rain ? Ink.sky : Ink.red)
                            BabyFace(mood: r.open.contains(.cry) ? .crying : .amazed, look: g.me.look).padding(8)
                            if p == .rain {
                                Image(systemName: "umbrella.fill").font(.system(size: 17)).padding(8).background(
                                    Circle().fill(Ink.yellow))
                            }
                        }.frame(width: 96, height: 96)
                        Text(p == .rain ? "Rain cover" : "Soothe").font(.text(15, bold: true)).padding(.horizontal, 10).padding(
                            .vertical, 3
                        ).background(Capsule().fill(Ink.paper))
                    }
                }.buttonStyle(.plain).accessibilityLabel(p == .rain ? "Put the rain cover on" : "Soothe the baby")
            }
        }
    }
}
private struct Shaking<C: View>: View {
    @EnvironmentObject var g: Director
    @ViewBuilder var content: C
    var body: some View {
        TimelineView(.animation(paused: g.me.settings.calmMotion)) { c in
            let t = c.date.timeIntervalSinceReferenceDate
            content.rotationEffect(.degrees(t.truncatingRemainder(dividingBy: 1.4) < 0.7 ? sin(t * 42) * 4 : 0))
        }
    }
}

/// One of the four, face to face. Two or three answers, and none of them is wrong.
struct RushSheet: View {
    @EnvironmentObject var g: Director
    let m: Rush.Moment
    var body: some View {
        if let r = g.rush {
            VStack(alignment: .leading, spacing: 12) {
                switch m {
                case .home:
                    caller("My favourite person", "Your wife", "heart.fill", Ink.pink)
                    words(r.hello)
                    words(r.ask(g.me.look.babyName))
                    HStack(spacing: 8) {
                        ForEach(r.list) { chip($0.symbol, $0.name) }
                        chip("gift.fill", "Nice")
                    }
                    answer(Rush.fine, 0)
                    answer(Rush.honest, 1)
                case .cry:
                    HStack(spacing: 14) {
                        BabyFace(mood: .crying, look: g.me.look).frame(width: 78)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("What's it, \(g.me.look.babyName)?").font(.loud(21)).minimumScaleFactor(0.7)
                            Text(r.clue).font(.biro(20)).foregroundStyle(Ink.biro).fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    ForEach(Rush.soothing.indices, id: \.self) { answer(Rush.soothing[$0].label, $0) }
                case .rain:
                    caller("Rain", "As seen in no forecast", "cloud.rain.fill", Ink.sky)
                    words("Pull in, brake on. The cover's in the bag, underneath everything you've ever owned.")
                    answer("Cover on, umbrella up", 0)
                case .work:
                    caller("Work", "It's your day off", "briefcase.fill", Ink.sand)
                    words(Rush.working)
                    answer("Take it, brake on", 0)
                    answer("Let it ring. Family day", 1)
                case .pile:
                    Text("ALL AT ONCE").font(.loud(29)).foregroundStyle(Ink.red)
                    words(
                        "The cover's come loose, the dummy's gone, home's typing and work has \"one tiny thing\". Brake on. You've got two hands and a chin."
                    )
                    answer("Deep breath", 0)
                }
            }
        }
    }
    private func caller(_ a: String, _ b: String, _ s: String, _ c: Color) -> some View {
        HStack(spacing: 14) {
            Image(systemName: s).font(.system(size: 26)).frame(width: 60, height: 60).background(Circle().fill(c)).overlay(
                Circle().stroke(Ink.ink, lineWidth: 2.5))
            VStack(alignment: .leading, spacing: 0) {
                Text(a).font(.loud(20)).minimumScaleFactor(0.7).lineLimit(1)
                Text(b).font(.text(16)).foregroundStyle(Ink.grey)
            }
        }
    }
    private func words(_ t: String) -> some View { Text(t).font(.text(18)).fixedSize(horizontal: false, vertical: true) }
    private func chip(_ s: String, _ t: String) -> some View {
        VStack(spacing: 3) {
            Image(systemName: s).font(.system(size: 20)).frame(height: 24)
            Text(t).font(.text(13, bold: true)).lineLimit(1).minimumScaleFactor(0.7)
        }.frame(maxWidth: .infinity, minHeight: 54).background(RoundedRectangle(cornerRadius: 10).fill(Ink.yellow.opacity(0.55)))
            .accessibilityElement(children: .combine)
    }
    private func answer(_ t: String, _ i: Int) -> some View {
        Button(t) { g.deal(m, choice: i) }.buttonStyle(
            BigButton(fill: i == 0 ? Ink.red : Ink.sand, ink: i == 0 ? .white : Ink.ink))
    }
}

struct RushEnd: View {
    @EnvironmentObject var g: Director
    var body: some View {
        if let r = g.rush {
            VStack(alignment: .leading, spacing: 13) {
                HStack(spacing: 14) {
                    BabyFace(mood: .happy, look: g.me.look).frame(width: 78)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(r.title).font(.loud(23)).foregroundStyle(Ink.red).fixedSize(horizontal: false, vertical: true)
                        Text("\(r.total) out of 100").font(.text(18, bold: true))
                    }
                }
                Text(r.thanks(g.me.look.babyName)).font(.biro(21)).foregroundStyle(Ink.biro).fixedSize(
                    horizontal: false, vertical: true)
                HStack {
                    part("Calm", r.calm / 100)
                    part("Shopping", r.shopped ?? 0)
                }
                Button("Again, all at once") { g.startRush() }.buttonStyle(BigButton())
                Button("Front page") { g.leave() }.buttonStyle(BigButton(fill: Ink.sand, ink: Ink.ink))
            }
        }
    }
    private func part(_ t: String, _ v: Double) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("\(t) \(Int(v * 100))").font(.text(15, bold: true))
            Bar(value: v, tint: Ink.green, height: 9)
        }.frame(maxWidth: .infinity)
    }
}
