import SwiftUI

struct Extra: View {
    @EnvironmentObject var g: Director
    var body: some View {
        let d = g.day
        let owed = max(0, 9.2 - (d?.walked ?? 0))
        let b = WayBack.of(d?.episode ?? 1, home: d?.home ?? "")
        Page(title: "All three done!", note: "Three out of three! You've told a lamp post.") {
            Card(tilt: -0.5) {
                VStack(alignment: .leading, spacing: 14) {
                    Text(String(format: "%.1f km", d?.walked ?? 0)).font(.loud(40)).padding(.top, 8)
                    Bar(value: (d?.walked ?? 0) / 10, tint: Ink.green, height: 16)
                    Text(
                        owed > 0
                            ? "The walk to the front door is another 0.8. That still leaves \(String(format: "%.1f", owed)) to find."
                            : "With the walk home, that's all ten. Your legs would like a word."
                    ).font(.text(18)).fixedSize(horizontal: false, vertical: true)
                    Text(
                        "It is \(d?.time ?? ""). Bath is in \(d?.minutesLeft ?? 0) minutes. The train and the walk home take about \(Railway.ride(from: d?.home ?? "", to: d?.arrival ?? "") + 30)."
                    ).font(.text(17, bold: true)).fixedSize(horizontal: false, vertical: true)
                }
            }
            Card(tilt: 0.5, hole: false) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("The way back").font(.biro(20)).foregroundStyle(Ink.biro)
                    Text("\(b.line). \(b.from) to \(b.to).").font(.text(18, bold: true)).fixedSize(
                        horizontal: false, vertical: true)
                    Text(b.note).font(.text(16))
                }
            }
        } foot: {
            if owed > 0 { Button("One more lap: 1 km, 13 minutes") { g.lap(1) }.buttonStyle(BigButton(fill: Ink.green)) }
            Button("Take everybody home") { g.headHome() }.buttonStyle(BigButton())
        }
    }
}

struct Results: View {
    @EnvironmentObject var g: Director
    var body: some View {
        if let r = g.result {
            ZStack(alignment: .top) {
                Color(hex: 0xf3c9a5).ignoresSafeArea()
                Set3D { Stage(.home, look: g.me.look, episode: r.episode, mood: r.passed ? .proud : .asleep, tired: 0.7) }.frame(
                    height: 330
                ).ignoresSafeArea(edges: .top)
                ScrollView {
                    VStack(spacing: 14) {
                        Color.clear.frame(height: 214)
                        Card(hole: false) {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack(alignment: .top) {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(r.medal.title).font(.loud(28)).fixedSize(horizontal: false, vertical: true)
                                        Text("\(r.total) out of 100").font(.text(19, bold: true)).foregroundStyle(Ink.red)
                                    }
                                    Spacer()
                                    Rosette(medal: r.medal, size: 62)
                                }
                                Text(r.line).font(.biro(22)).foregroundStyle(Ink.biro).fixedSize(
                                    horizontal: false, vertical: true)
                                ForEach(r.parts) { p in
                                    VStack(alignment: .leading, spacing: 3) {
                                        HStack {
                                            Text(p.name).font(.text(16, bold: true))
                                            Spacer()
                                            Text("\(p.got) of \(p.of)").font(.text(16, bold: true))
                                        }
                                        Bar(value: Double(p.got) / Double(p.of), tint: Ink.green, height: 9)
                                        Text(p.say).font(.text(14)).foregroundStyle(Ink.grey)
                                    }
                                }
                                Text(String(format: "Trains and buses: %.0f km. They don't count.", r.ridden)).font(.text(14))
                                    .foregroundStyle(Ink.grey)
                            }
                        }
                        Laughed()
                        ForEach(g.badges) { b in
                            Card(tilt: 0.8, hole: false) {
                                HStack(spacing: 14) {
                                    Image(systemName: b.symbol).font(.system(size: 28)).foregroundStyle(Ink.red).frame(width: 40)
                                    VStack(alignment: .leading) {
                                        Text(b.title).font(.loud(17))
                                        Text(b.how).font(.text(14)).foregroundStyle(Ink.grey)
                                    }
                                }
                            }
                        }
                        Button(r.passed && r.episode < Story.episodes.count ? "Next day out" : "Days out") {
                            g.go(r.passed && r.episode < Story.episodes.count ? .brief(r.episode + 1) : .episodes)
                        }.buttonStyle(BigButton()).padding(.horizontal, 4)
                        Button(r.passed ? "Go again for a better medal" : "Try that day again") { g.go(.brief(r.episode)) }
                            .buttonStyle(BigButton(fill: Ink.paper, ink: Ink.ink)).padding(.horizontal, 4)
                    }.padding(.horizontal, 16).padding(.bottom, 30)
                }.scrollIndicators(.hidden)
            }
        } else {
            Episodes()
        }
    }
}
