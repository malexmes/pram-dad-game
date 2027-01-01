import SwiftUI

struct StreetView: View {
    @State private var line = Loading.next()
    @EnvironmentObject var g: Director
    var body: some View {
        ZStack {
            if let w = g.world {
                City3D(world: w).id(ObjectIdentifier(w)).ignoresSafeArea()  // a new street always gets a new picture
                if g.sheet == nil && !g.loading && g.play == nil {
                    VStack(spacing: 0) {
                        Color.clear.frame(height: 200).allowsHitTesting(false)
                        Stick(world: w)
                    }
                    WalkKeys(world: w, go: { if g.day != nil { g.openCare() } }, baby: { if g.day != nil { g.openCare() } }) {
                        g.sheet = .pause
                    }
                    hud
                    RunButton(world: w, tiny: g.day.map { $0.episode < 3 } ?? (g.rush == nil)).padding(.trailing, 24).padding(
                        .bottom, 146
                    ).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                }
            }
            if g.loading { Loading(line: line) }
        }
    }
    private var hud: some View {
        VStack(spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Button {
                    g.sheet = .pause
                } label: {
                    Image(systemName: "pause.fill").font(.system(size: 19))
                }.buttonStyle(Round()).accessibilityLabel("Pause")
                Spacer(minLength: 0)
                if let r = g.rush {
                    RushTop(r: r, left: g.left)
                    Spacer(minLength: 0)
                    SoundButton()
                } else if let d = g.day {
                    VStack(spacing: 5) {
                        HStack(spacing: 6) {
                            Text(d.time).font(.loud(21)).monospacedDigit()
                            Text(
                                d.minutesLeft >= 0
                                    ? "bath in \(d.minutesLeft / 60)h \(String(format: "%02d", d.minutesLeft % 60))"
                                    : "\(-d.minutesLeft) min late"
                            ).font(.text(15, bold: true)).foregroundStyle(d.minutesLeft < 60 ? Ink.red : Ink.grey)
                        }
                        HStack(spacing: 7) {
                            Bar(value: d.walked / 10, tint: Ink.green, height: 9).frame(width: 84)
                            Text(String(format: "%.1f / 10 km", d.walked)).font(.text(14, bold: true)).monospacedDigit()
                        }
                    }.padding(.horizontal, 14).padding(.vertical, 8).background(
                        RoundedRectangle(cornerRadius: 14).fill(Ink.paper)
                    ).overlay(RoundedRectangle(cornerRadius: 14).stroke(Ink.ink, lineWidth: 2.5)).accessibilityElement(
                        children: .combine)
                    Spacer(minLength: 0)
                    SoundButton()
                } else {
                    Text("\(g.me.found.count) of \(Places.marks.count) found").font(.text(17, bold: true)).padding(12).background(
                        RoundedRectangle(cornerRadius: 12).fill(Ink.paper))
                    Spacer(minLength: 0)
                    SoundButton()
                }
            }
            if let d = g.day, case .street(let n) = g.screen {
                Text(
                    "\(d.story.stops[n].name.prefix(1).uppercased() + d.story.stops[n].name.dropFirst()), \(Int(g.left / 10) * 10) m"
                ).font(.text(16, bold: true)).padding(.horizontal, 13).padding(.vertical, 5).background(
                    Capsule().fill(Ink.yellow)
                ).overlay(Capsule().stroke(Ink.ink, lineWidth: 2))
            }
            if let e = g.errand {
                Text("\(e.name.prefix(1).uppercased() + e.name.dropFirst()), \(Int(g.left / 10) * 10) m").font(
                    .text(16, bold: true)
                ).padding(
                    .horizontal, 13
                ).padding(.vertical, 5).background(Capsule().fill(Ink.yellow)).overlay(Capsule().stroke(Ink.ink, lineWidth: 2))
            }
            if let b = g.bubble {
                Speech(b: b)
            }
            Spacer()
            if let r = g.rush { RushButtons(r: r) }
            if let d = g.day {
                HStack(alignment: .bottom) {
                    HStack(spacing: 6) {
                        Image(systemName: "cup.and.saucer.fill").font(.system(size: 15))
                        Bar(value: d.energy / 100, tint: d.energy < 30 ? Ink.red : Color(hex: 0x9b6a3f), height: 9).frame(
                            width: 66)
                    }.padding(10).background(Capsule().fill(Ink.paper)).accessibilityElement().accessibilityLabel(
                        "Dad's energy \(Int(d.energy)) percent")
                    Spacer()
                    Button {
                        g.openCare()
                    } label: {
                        ZStack {
                            Circle().fill(d.crying ? Ink.red : d.fuss > 55 ? Ink.pink : Ink.paper)
                            Circle().trim(from: 0, to: 1 - d.fuss / 100).stroke(
                                d.fuss > 60 ? Ink.red : Ink.green, style: StrokeStyle(lineWidth: 7, lineCap: .round)
                            ).rotationEffect(.degrees(-90)).padding(3.5)
                            BabyFace(mood: g.giggling ? .happy : d.mood, look: g.me.look, older: g.older).padding(14)
                        }.frame(width: 96, height: 96)
                    }.buttonStyle(.plain).accessibilityLabel("Look after the baby")
                }
            }
        }.padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 14).animation(.spring(duration: 0.3), value: g.bubble)
    }
}
struct Loading: View {
    var line = Loading.next(), title = "Unfolding London"
    /// A different one each time, in order, so that nobody sees the same one twice in a day.
    private static var n = Int.random(in: 0..<Words.waits.count)
    static func next() -> String {
        n += 1
        return Words.waits[n % Words.waits.count]
    }
    @State private var on = false
    var body: some View {
        ZStack {
            Ink.sand.ignoresSafeArea()
            VStack(spacing: 18) {
                Image(systemName: "map.fill").font(.system(size: 54)).foregroundStyle(Ink.green).rotation3DEffect(
                    .degrees(on ? 24 : -24), axis: (0, 1, 0)
                ).animation(.easeInOut(duration: 0.8).repeatForever(), value: on)
                Text(title).font(.loud(23))
                Text(line).font(.biro(21)).foregroundStyle(Ink.biro).multilineTextAlignment(.center)
            }.padding(34)
        }.onAppear { on = true }
    }
}
