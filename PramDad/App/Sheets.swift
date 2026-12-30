import SwiftUI

/// Whatever is on top of the game: trouble, a choice, a little game or what came of it.
struct SheetView: View {
    @EnvironmentObject var g: Director
    var body: some View {
        if let s = g.sheet {
            ZStack(alignment: .bottom) {
                if case .hint(let q) = s {
                    hint(q)
                } else {
                    Color.black.opacity(0.10).ignoresSafeArea().contentShape(Rectangle()).onTapGesture {}
                    Card(hole: false) { content(s) }.padding(.horizontal, 12).padding(.bottom, 8)
                }
            }
        }
    }
    private func hint(_ q: Spanner) -> some View {
        VStack {
            Spacer()
            HStack(spacing: 14) {
                BabyFace(mood: q.id == "poo" ? .proud : .amazed, look: g.me.look, older: g.older).frame(width: 78)
                Text(q.hint).font(.biro(27)).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }.padding(16).background(RoundedRectangle(cornerRadius: 18).fill(Ink.yellow)).overlay(
                RoundedRectangle(cornerRadius: 18).stroke(Ink.ink, lineWidth: 3)
            ).padding(.horizontal, 16).padding(.bottom, 60)
        }
    }
    @ViewBuilder private func content(_ s: Sheet) -> some View {
        switch s {
        case .hint: EmptyView()
        case .spanner(let q):
            VStack(alignment: .leading, spacing: 12) {
                Text(q.title).font(.loud(q.id == "poo" ? 29 : 24)).foregroundStyle(Ink.red)
                Text(g.text(q)).font(.text(19)).fixedSize(horizontal: false, vertical: true)
                ForEach(q.choices) { c in
                    let ok = g.day?.has(c.needs) ?? true
                    Button {
                        g.choose(q, c)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 1) {
                                Text(c.label).font(.text(19, bold: true))
                                if !ok, let i = c.needs { Text("Not packed: \(i.title.lowercased())").font(.text(14)) }
                            }
                            Spacer()
                            Text("\(c.minutes) min").font(.text(15)).opacity(0.7)
                        }.multilineTextAlignment(.leading).padding(.horizontal, 15).frame(maxWidth: .infinity, minHeight: 56)
                            .background(RoundedRectangle(cornerRadius: 13).fill(ok ? Ink.sand : Ink.ink.opacity(0.06))).overlay(
                                RoundedRectangle(cornerRadius: 13).stroke(Ink.ink, lineWidth: ok ? 2.5 : 1))
                    }.buttonStyle(.plain).disabled(!ok).opacity(ok ? 1 : 0.5)
                }
            }
        case .outcome(let t, let l, let good):
            VStack(alignment: .leading, spacing: 14) {
                HStack(alignment: .top, spacing: 14) {
                    BabyFace(mood: good ? .happy : .calm, look: g.me.look, older: g.older).frame(width: 74)
                    VStack(alignment: .leading, spacing: 4) {
                        Text(t).font(.loud(20)).fixedSize(horizontal: false, vertical: true)
                        Text(l).font(.text(19)).fixedSize(horizontal: false, vertical: true)
                    }
                }
                Button("Onwards") { g.dismiss() }.buttonStyle(BigButton())
            }
        case .play(let t):
            MiniGame(t, look: g.me.look, older: g.older, auto: g.bot != nil) { g.scored(t, $0) }.id("\(t.title)\(t.easy)")
        case .again(let t, let q):
            VStack(alignment: .leading, spacing: 14) {
                Text("So close! We'll call that the rehearsal").font(.loud(21)).fixedSize(horizontal: false, vertical: true)
                Text("The second go is always easier. Ask any parent of two. Actually, don't.").font(.text(18)).fixedSize(
                    horizontal: false, vertical: true)
                Button("One more go") {
                    var e = t
                    e.easy = true
                    g.tap()
                    g.sheet = .play(e)
                }.buttonStyle(BigButton())
                Button("That'll do nicely") { t.done(q) }.buttonStyle(BigButton(fill: Ink.sand, ink: Ink.ink))
            }
        case .encore(let more, let enough):
            VStack(alignment: .leading, spacing: 14) {
                Text("So close! We'll call that the rehearsal").font(.loud(21)).fixedSize(horizontal: false, vertical: true)
                Text("The second go is always easier. Ask any parent of two. Actually, don't.").font(.text(18)).fixedSize(
                    horizontal: false, vertical: true)
                Button("One more go") {
                    g.tap()
                    more()
                }.buttonStyle(BigButton())
                Button("That'll do nicely") { enough() }.buttonStyle(BigButton(fill: Ink.sand, ink: Ink.ink))
            }
        case .care: CareSheet()
        case .moment(let m): RushSheet(m: m)
        case .rushed: RushEnd()
        case .cafe:
            VStack(alignment: .leading, spacing: 11) {
                Text("The coffee cart").font(.loud(26)).foregroundStyle(Ink.red)
                Text("An invented cart. Step-free, stools for two, no changing table. Good for a feed.").font(.text(16))
                    .foregroundStyle(Ink.grey).fixedSize(horizontal: false, vertical: true)
                ForEach(Words.orders.indices, id: \.self) { i in
                    let o = Words.orders[i]
                    Button {
                        g.order(i)
                    } label: {
                        HStack {
                            Image(systemName: "cup.and.saucer.fill").foregroundStyle(Ink.green)
                            Text(o.name).font(.text(18, bold: true))
                            Spacer()
                            Text("\(o.minutes) min").font(.text(15)).opacity(0.7)
                        }.padding(.horizontal, 15).frame(maxWidth: .infinity, minHeight: 54).background(
                            RoundedRectangle(cornerRadius: 13).fill(Ink.sand)
                        ).overlay(RoundedRectangle(cornerRadius: 13).stroke(Ink.ink, lineWidth: 2.5))
                    }.buttonStyle(.plain)
                }
                Button("Not just now") {
                    g.tap()
                    g.sheet = nil
                }.font(.text(17, bold: true)).foregroundStyle(Ink.grey).frame(maxWidth: .infinity, minHeight: 44)
            }
        case .pause:
            VStack(spacing: 14) {
                Text("Paused").font(.loud(26))
                Text("You can pause the game. If only they'd put this button on her.").font(.biro(20)).foregroundStyle(Ink.biro)
                Button("Carry on") {
                    g.tap()
                    g.sheet = nil
                }.buttonStyle(BigButton()).padding(.top, 4)
                Button("Save and go to the front page") { g.leave() }.buttonStyle(BigButton(fill: Ink.sand, ink: Ink.ink))
            }.frame(maxWidth: .infinity)
        case .job(let n):
            VStack(alignment: .leading, spacing: 14) {
                if let p = g.day?.story.stops[n] {
                    Text("You made it!").font(.biro(21)).foregroundStyle(Ink.biro)
                    Text(p.name.prefix(1).uppercased() + p.name.dropFirst()).font(.loud(26)).fixedSize(
                        horizontal: false, vertical: true)
                    Text(p.job).font(.text(20)).fixedSize(horizontal: false, vertical: true)
                    Button("Let's do it") { g.job(n) }.buttonStyle(BigButton())
                }
            }
        case .errand(let s):
            VStack(alignment: .leading, spacing: 14) {
                Text("Side mission").font(.biro(21)).foregroundStyle(Ink.biro)
                Text(s.name.prefix(1).uppercased() + s.name.dropFirst()).font(.loud(26)).fixedSize(
                    horizontal: false, vertical: true)
                Text(s.job).font(.text(20)).fixedSize(horizontal: false, vertical: true)
                Button("Let's do it") { g.play(s) }.buttonStyle(BigButton())
            }
        }
    }
}

struct CareSheet: View {
    @EnvironmentObject var g: Director
    var body: some View {
        if let d = g.day {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 14) {
                    BabyFace(mood: d.mood, look: g.me.look, older: g.older).frame(width: 76)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(d.crying ? "What's it, \(g.me.look.babyName)?" : g.me.look.babyName).font(.loud(22))
                            .minimumScaleFactor(0.7)
                        Text(d.asleep ? "Asleep! Stay close, and breathe like a librarian." : g.clue(d.worst)).font(.biro(20))
                            .foregroundStyle(
                                Ink.biro
                            )
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                if !d.crying || g.me.settings.gentle {
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible())], spacing: 9) {
                        ForEach(Need.allCases) { n in
                            let v = d.needs[n, default: 50]
                            HStack(spacing: 7) {
                                Image(systemName: n.symbol).font(.system(size: 14)).frame(width: 20)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(n.title).font(.text(14, bold: true))
                                    Bar(
                                        value: v / 100, tint: v < 30 ? Ink.red : v < 55 ? Color(hex: 0xe9a13b) : Ink.green,
                                        height: 8)
                                }
                            }.accessibilityElement(children: .ignore).accessibilityLabel("\(n.title) \(Int(v)) percent")
                        }
                    }
                } else {
                    Text("You can't hear yourself think. Luckily, there's a clue.").font(.text(17, bold: true)).foregroundStyle(
                        Ink.red)
                }
                LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible())], spacing: 10) {
                    ForEach(Care.allCases) { c in
                        let no = d.can(c)
                        Button {
                            g.care(c)
                        } label: {
                            VStack(spacing: 1) {
                                Text(c.title).font(.text(18, bold: true))
                                if let t = stock(c, d) { Text(t).font(.text(13)).opacity(0.75) }
                            }.frame(maxWidth: .infinity, minHeight: 54).background(
                                RoundedRectangle(cornerRadius: 13).fill(Ink.sand)
                            ).overlay(RoundedRectangle(cornerRadius: 13).stroke(Ink.ink, lineWidth: 2.5))
                        }.buttonStyle(.plain).disabled(no != nil).opacity(no == nil ? 1 : 0.4)
                    }
                    if d.episode >= 5, let w = g.world, w.onFeet || !d.asleep && !d.crying && d.fuss < 70 {
                        Button {
                            g.swap()
                        } label: {
                            Text(w.onFeet ? "Into the pram" : "Let her walk").font(.text(18, bold: true)).frame(
                                maxWidth: .infinity, minHeight: 54
                            ).background(RoundedRectangle(cornerRadius: 13).fill(Ink.yellow)).overlay(
                                RoundedRectangle(cornerRadius: 13).stroke(Ink.ink, lineWidth: 2.5))
                        }.buttonStyle(.plain)
                    }
                    Button {
                        g.tap()
                        g.sheet = nil
                    } label: {
                        Text("Keep walking").font(.text(18, bold: true)).foregroundStyle(.white).frame(
                            maxWidth: .infinity, minHeight: 54
                        ).background(RoundedRectangle(cornerRadius: 13).fill(Ink.red))
                    }.buttonStyle(.plain)
                }
                Text(
                    g.world?.nearBench == true
                        ? "There's a seat here! You may never get up again." : "No seat nearby, so pull in and pop the brake on."
                )
                .font(.text(14)).foregroundStyle(Ink.grey)
            }
        }
    }
    private func stock(_ c: Care, _ d: Day) -> String? {
        switch c {
        case .feed: "\(d.bag[.milk, default: 0]) milk, \(d.bag[.snack, default: 0]) snacks"
        case .change: "\(d.bag[.nappies, default: 0]) nappies"
        default: nil
        }
    }
}
