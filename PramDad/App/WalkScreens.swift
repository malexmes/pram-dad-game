import SwiftUI

struct Plan: View {
    @EnvironmentObject var g: Director
    let n: Int
    @State private var pick: Way?
    var body: some View {
        let list = g.routes(n)
        let stop = g.day?.story.stops[n]
        VStack(spacing: 0) {
            ZStack(alignment: .bottomLeading) {
                MapView(a: g.place(n - 1), b: g.place(n), way: pick, look: g.me.look)
                Text("© OpenStreetMap contributors").font(.text(11)).padding(4).background(Ink.paper.opacity(0.85))
            }.frame(maxHeight: 285).overlay(alignment: .topLeading) {
                Text("To \(stop?.name ?? "")").font(.loud(20)).padding(.horizontal, 12).padding(.vertical, 8).background(
                    RoundedRectangle(cornerRadius: 8).fill(Ink.yellow)
                ).overlay(RoundedRectangle(cornerRadius: 8).stroke(Ink.ink, lineWidth: 2.5)).padding(12)
            }.overlay(alignment: .bottom) { Rectangle().fill(Ink.ink).frame(height: 3) }
            if let d = g.day {
                HStack(spacing: 14) {
                    Label(d.time, systemImage: "clock.fill")
                    Label(String(format: "%.1f of 10 km", d.walked), systemImage: "figure.walk")
                    Spacer()
                    BabyFace(mood: d.mood, look: g.me.look, older: g.older).frame(width: 40)
                }.font(.text(17, bold: true)).padding(.horizontal, 18).padding(.vertical, 8)
            }
            ScrollView {
                VStack(spacing: 9) {
                    ForEach(list) { r in
                        let on = pick == r.way
                        Button {
                            pick = r.way
                            Buzz.tap()
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: r.way.symbol).font(.system(size: 20, weight: .bold)).frame(width: 30)
                                    .foregroundStyle(on ? Ink.yellow : Ink.green)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(r.way.title).font(.text(18, bold: true))
                                    Text(r.note).font(.text(14)).opacity(0.8).fixedSize(horizontal: false, vertical: true)
                                    Text("Step-free: \(r.stepFree)").font(.text(14, bold: true)).foregroundStyle(
                                        on
                                            ? Ink.yellow
                                            : r.stepFree == "yes" ? Ink.green : r.stepFree == "no" ? Ink.red : Ink.grey)
                                }.multilineTextAlignment(.leading)
                                Spacer(minLength: 4)
                                VStack(alignment: .trailing) {
                                    Text("\(r.minutes) min").font(.text(18, bold: true))
                                    Text(String(format: "%.1f km walked", r.walked)).font(.text(13))
                                }
                            }.foregroundStyle(on ? Ink.paper : Ink.ink).padding(.horizontal, 13).padding(.vertical, 9).background(
                                RoundedRectangle(cornerRadius: 12).fill(on ? Ink.green : Ink.paper)
                            ).overlay(RoundedRectangle(cornerRadius: 12).stroke(Ink.ink, lineWidth: on ? 3 : 1.2))
                        }.buttonStyle(.plain)
                    }
                    Text("Dad drew these lines himself. He's very proud. Please don't navigate by them.").font(.biro(17))
                        .foregroundStyle(
                            Ink.biro)
                }.padding(.horizontal, 16).padding(.vertical, 6)
            }.scrollIndicators(.hidden)
            Button(pick == nil ? "Pick a way" : "Off we go") { if let r = list.first(where: { $0.way == pick }) { g.take(r, n) } }
                .buttonStyle(BigButton()).disabled(pick == nil).opacity(pick == nil ? 0.5 : 1).padding(.horizontal, 20).padding(
                    .bottom, 14
                ).padding(.top, 6)
        }
    }
}

/// The long walk between places, told quickly: a pen line, a pram and things to point at.
struct Stride: View {
    @EnvironmentObject var g: Director
    let n: Int
    @State private var t = 0.0
    @State private var last: Date?
    @State private var told = false
    @State private var seen: Set<Int> = []
    @State private var done = false
    private let things = ["Bus!", "Good dog", "That's a very good door"]
    private var spots: some View {
        GeometryReader { q in
            ForEach(0..<3, id: \.self) { i in
                let at: Double = 0.2 + Double(i) * 0.27
                if t > at && t < at + 0.24 && !seen.contains(i) {
                    spot(i).position(
                        x: q.size.width * [CGFloat(0.28), 0.70, 0.36][i], y: q.size.height * [CGFloat(0.30), 0.42, 0.62][i]
                    ).transition(.scale)
                }
            }
        }
    }
    private func spot(_ i: Int) -> some View {
        Button {
            seen.insert(i)
            g.day?.sight()
            Sound.shared.play(.pop)
            Buzz.tap()
        } label: {
            Label(things[i], systemImage: ["bus.fill", "dog.fill", "door.left.hand.closed"][i]).font(.biro(23)).foregroundStyle(
                Ink.ink
            ).padding(14).background(Capsule().fill(Ink.yellow)).overlay(Capsule().stroke(Ink.ink, lineWidth: 3))
        }.buttonStyle(.plain)
    }
    private func head(_ r: Route?) -> some View {
        VStack {
            Card(hole: false) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(
                        r?.way.walks ?? true
                            ? "Walking to \(g.day?.story.stops[n].name ?? "")" : "Riding to \(g.day?.story.stops[n].name ?? "")"
                    ).font(.loud(19)).fixedSize(horizontal: false, vertical: true)
                    Bar(value: t, tint: Ink.red)
                    Text(
                        g.day?.asleep == true
                            ? "She's asleep! Quick, enjoy your... oh, she's up. No! Asleep."
                            : "Tap what you see. Pointing is ninety per cent of the job."
                    ).font(.biro(18)).foregroundStyle(Ink.biro).fixedSize(horizontal: false, vertical: true)
                }
            }.padding(.horizontal, 14)
            Spacer()
        }
    }
    var body: some View {
        let way = g.route?.way ?? .stepFree
        let r = g.route
        TimelineView(.animation) { c in
            ZStack {
                MapView(a: g.place(n - 1), b: g.place(n), way: way, progress: t, look: g.me.look).ignoresSafeArea()
                spots
                head(r)
            }.onChange(of: c.date) { _, d in
                guard g.sheet == nil else {
                    last = d
                    return
                }
                t = min(1, t + min(0.05, last.map { d.timeIntervalSince($0) } ?? 0) / 7)
                last = d
                if t > 0.5 && !told {
                    told = true
                    g.strideTrouble()
                }
                if t >= 1 && !done {
                    done = true
                    g.arrive(n)
                }
            }
        }
    }
}
