import SwiftUI

struct Rosette: View {
    let medal: Medal
    var size: CGFloat = 60
    var body: some View {
        let c: Color =
            [
                .gold: Color(hex: 0xf0b429), .silver: Color(hex: 0xb9c3cc), .bronze: Color(hex: 0xc98a4b), .none: Ink.pink
            ][medal] ?? Ink.pink
        ZStack {
            ForEach([-16.0, 16], id: \.self) { a in
                RoundedRectangle(cornerRadius: 3).fill(Ink.red).frame(width: size * 0.24, height: size * 0.62).rotationEffect(
                    .degrees(a), anchor: .top
                ).offset(x: a / 32 * size * 0.3, y: size * 0.5)
            }
            ForEach(0..<12, id: \.self) { i in
                Circle().fill(c).frame(width: size * 0.3).offset(y: -size * 0.38).rotationEffect(.degrees(Double(i) * 30))
            }
            Circle().fill(c).frame(width: size * 0.8)
            Circle().fill(Ink.paper).frame(width: size * 0.58)
            Image(systemName: "stroller.fill").font(.system(size: size * 0.26)).foregroundStyle(Ink.ink)
        }.frame(width: size * 1.1, height: size * 1.45).accessibilityLabel(medal.title)
    }
}

struct Episodes: View {
    @EnvironmentObject var g: Director
    var body: some View {
        Page(
            title: "Days out", note: "Seven days out. One gets bigger. One gets better. Both need a nap.", back: { g.go(.title) }
        ) {
            ForEach(Story.episodes) { e in
                let open = g.me.open(e.id)
                let best = g.me.best[e.id]
                Button {
                    if open { g.go(.brief(e.id)) }
                } label: {
                    Card(tilt: e.id % 2 == 0 ? 0.6 : -0.6, hole: false) {
                        HStack(spacing: 14) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 14).fill(
                                    [
                                        Ink.yellow, Ink.sky, Color(hex: 0xf2a65a), Ink.pink, Color(hex: 0x9cc58b),
                                        Color(hex: 0xc3b1dd), Color(hex: 0x8fc4c4)
                                    ][(e.id - 1) % 7])
                                BabyFace(
                                    mood: open
                                        ? [.asleep, .amazed, .happy, .proud, .happy, .sad, .happy][(e.id - 1) % 7] : .asleep,
                                    look: g.me.look, older: e.months >= 10
                                ).padding(7).scaleEffect(0.76 + Double(min(6, e.id)) * 0.045)
                            }.frame(width: 82, height: 82)
                            VStack(alignment: .leading, spacing: 3) {
                                Text(e.age).font(.biro(17)).foregroundStyle(Ink.biro)
                                Text(e.title).font(.loud(18)).fixedSize(horizontal: false, vertical: true)
                                Text(open ? e.blurb : "Opens when episode \(e.id - 1) is done.").font(.text(14)).foregroundStyle(
                                    Ink.grey
                                ).fixedSize(horizontal: false, vertical: true)
                            }.multilineTextAlignment(.leading)
                            Spacer(minLength: 0)
                            if let b = best, b.passed {
                                Rosette(medal: b.medal, size: 38)
                            } else if !open {
                                Image(systemName: "lock.fill").foregroundStyle(Ink.grey)
                            }
                        }
                    }
                }.buttonStyle(.plain).opacity(open ? 1 : 0.62)
            }
        } foot: {
            EmptyView()
        }
    }
}

struct Brief: View {
    @EnvironmentObject var g: Director
    let e: Episode
    var body: some View {
        Page(title: e.title, note: e.age, back: { g.go(.episodes) }) {
            Card(tilt: -0.7) {
                VStack(alignment: .leading, spacing: 13) {
                    Text(e.blurb).font(.text(20, bold: true)).fixedSize(horizontal: false, vertical: true).padding(.top, 10)
                    row("face.smiling", "The baby", e.change)
                    row("stroller.fill", "The pram", e.pram)
                    row("tshirt.fill", "Dad", e.outfit)
                    Rectangle().fill(Ink.ink.opacity(0.15)).frame(height: 2)
                    ForEach(Array(e.stops.enumerated()), id: \.offset) { i, s in
                        HStack(alignment: .firstTextBaseline, spacing: 10) {
                            Text("\(i + 1)").font(.loud(17)).foregroundStyle(Ink.red).frame(width: 20)
                            VStack(alignment: .leading) {
                                Text(s.name.prefix(1).uppercased() + s.name.dropFirst()).font(.text(18, bold: true))
                                Text(s.job).font(.biro(18)).foregroundStyle(Ink.biro).fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    Text("10 km on foot. Home by \(String(format: "%02d:%02d", e.bath / 60, e.bath % 60)) for dinner and bath.")
                        .font(.text(17, bold: true)).fixedSize(horizontal: false, vertical: true)
                }.overlay(alignment: .bottomTrailing) { CoffeeRing().offset(x: 14, y: 18) }
            }
            if g.me.help(e.id) > 0 {
                Text("Gran's made the sandwiches. There are enough for a football team.").font(.biro(20)).foregroundStyle(
                    Ink.biro)
            }
        } foot: {
            Button("Pack the bag") { g.begin(e.id) }.buttonStyle(BigButton())
        }
    }
    private func row(_ s: String, _ a: String, _ b: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: s).font(.system(size: 18, weight: .bold)).foregroundStyle(Ink.green).frame(width: 26)
            VStack(alignment: .leading, spacing: 0) {
                Text(a).font(.text(14, bold: true)).foregroundStyle(Ink.grey)
                Text(b).font(.text(17)).fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

struct Bag: View {
    @EnvironmentObject var g: Director
    @State private var picked: [Item] = []
    var slots: Int { g.day?.story.slots ?? 6 }
    var body: some View {
        Page(
            title: "Pack the bag", note: "There's room for \(slots). You packed less for a fortnight in Spain.",
            back: { g.go(.episodes) }
        ) {
            HStack(spacing: 12) {
                Image(systemName: g.day?.weather.symbol ?? "cloud.fill").font(.system(size: 30)).foregroundStyle(Ink.green)
                VStack(alignment: .leading) {
                    Text(g.day?.weather.title ?? "").font(.text(18, bold: true))
                    Text("Today's forecast. Said with real confidence.").font(.biro(17)).foregroundStyle(Ink.biro)
                }
                Spacer()
            }.padding(14).background(RoundedRectangle(cornerRadius: 14).fill(Ink.paper))
            if let old = g.me.bag, picked.isEmpty {
                Button {
                    Sound.shared.play(.pop, 0.5)
                    Buzz.tap()
                    picked = Array(old.prefix(slots))
                } label: {
                    Label("Same bag as last time", systemImage: "arrow.counterclockwise")
                }.buttonStyle(BigButton(fill: Ink.sand, ink: Ink.ink))
            }
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())], spacing: 12) {
                ForEach(Item.allCases) { i in
                    let on = picked.contains(i)
                    Button {
                        Buzz.tap()
                        if on {
                            picked.removeAll { $0 == i }
                        } else if picked.count < slots {
                            picked.append(i)
                            Sound.shared.play(.pop, 0.5)
                        } else {
                            Buzz.bad()
                        }
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Image(systemName: i.symbol).font(.system(size: 23)).foregroundStyle(on ? Ink.paper : Ink.green)
                                Spacer()
                                if on {
                                    Image(systemName: "checkmark").font(.system(size: 15, weight: .black)).foregroundStyle(
                                        Ink.yellow)
                                }
                            }
                            Text(i.title).font(.text(18, bold: true))
                            Text(i.why).font(.text(13)).opacity(0.8).fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: 0)
                        }.multilineTextAlignment(.leading).foregroundStyle(on ? Ink.paper : Ink.ink).padding(13).frame(
                            maxWidth: .infinity, minHeight: 116, alignment: .topLeading
                        ).background(RoundedRectangle(cornerRadius: 14).fill(on ? Ink.green : Ink.paper)).overlay(
                            RoundedRectangle(cornerRadius: 14).stroke(Ink.ink, lineWidth: on ? 3 : 1.5))
                    }.buttonStyle(.plain).accessibilityAddTraits(on ? .isSelected : [])
                }
            }
        } foot: {
            Button(picked.count == slots ? "We're ready! Nobody breathe" : "\(picked.count) of \(slots) in the bag") {
                g.pack(picked)
            }
            .buttonStyle(BigButton()).disabled(picked.count < slots).opacity(picked.count < slots ? 0.5 : 1)
        }
    }
}
