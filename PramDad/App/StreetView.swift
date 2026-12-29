import SwiftUI

struct Stick: View { // put a thumb down anywhere in the lower half
    let world: World; @State private var from: CGPoint? = nil; @State private var now = CGPoint.zero
    var body: some View {
        ZStack { Color.clear.contentShape(Rectangle()); if let f = from { Circle().fill(Ink.paper.opacity(0.35)).overlay(Circle().stroke(Ink.paper, lineWidth: 3)).frame(width: 122, height: 122).position(f); Circle().fill(Ink.yellow).overlay(Circle().stroke(Ink.ink, lineWidth: 3)).frame(width: 58, height: 58).position(x: f.x + now.x, y: f.y + now.y) } }
            .gesture(DragGesture(minimumDistance: 0).onChanged { v in let f = from ?? v.startLocation; from = f; var d = CGPoint(x: v.location.x - f.x, y: v.location.y - f.y); let l = hypot(d.x, d.y); if l > 56 { d.x *= 56 / l; d.y *= 56 / l }; now = d; world.stick = CGPoint(x: d.x / 56, y: d.y / 56) }.onEnded { _ in from = nil; world.stick = .zero })
            .accessibilityElement().accessibilityLabel("Push the pram").accessibilityHint("Touch and drag to walk")
    }
}

struct StreetView: View {
    @EnvironmentObject var g: Director
    var body: some View {
        ZStack {
            if let w = g.world { City3D(world: w).ignoresSafeArea(); if g.sheet == nil && !g.loading { VStack(spacing: 0) { Color.clear.frame(height: 200).allowsHitTesting(false); Stick(world: w) }; hud } }
            if g.loading { Loading() }
        }
    }
    private var hud: some View {
        VStack(spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Button { g.sheet = .pause } label: { Image(systemName: "pause.fill").font(.system(size: 19)) }.buttonStyle(Round()).accessibilityLabel("Pause"); Spacer(minLength: 0)
                if let d = g.day { VStack(spacing: 5) { HStack(spacing: 6) { Text(d.time).font(.loud(21)).monospacedDigit(); Text(d.minutesLeft >= 0 ? "bath in \(d.minutesLeft / 60)h \(String(format: "%02d", d.minutesLeft % 60))" : "\(-d.minutesLeft) min late").font(.text(15, bold: true)).foregroundStyle(d.minutesLeft < 60 ? Ink.red : Ink.grey) }; HStack(spacing: 7) { Bar(value: d.walked / 10, tint: Ink.green, height: 9).frame(width: 84); Text(String(format: "%.1f / 10 km", d.walked)).font(.text(14, bold: true)).monospacedDigit() } }.padding(.horizontal, 14).padding(.vertical, 8).background(RoundedRectangle(cornerRadius: 14).fill(Ink.paper)).overlay(RoundedRectangle(cornerRadius: 14).stroke(Ink.ink, lineWidth: 2.5)).accessibilityElement(children: .combine); Spacer(minLength: 0); Color.clear.frame(width: 52, height: 1) } else { Text("\(g.me.found.count) of \(Places.marks.count) found").font(.text(17, bold: true)).padding(12).background(RoundedRectangle(cornerRadius: 12).fill(Ink.paper)) }
            }
            if let d = g.day, case .street(let n) = g.screen { Text("\(d.story.stops[n].name.prefix(1).uppercased() + d.story.stops[n].name.dropFirst()), \(Int(g.left / 10) * 10) m").font(.text(16, bold: true)).padding(.horizontal, 13).padding(.vertical, 5).background(Capsule().fill(Ink.yellow)).overlay(Capsule().stroke(Ink.ink, lineWidth: 2)) }
            if let b = g.bubble { VStack(alignment: .leading, spacing: 0) { Text(b.who).font(.text(13, bold: true)).foregroundStyle(b.who == "Dad" ? Ink.green : Ink.red); Text(b.text).font(.biro(21)).fixedSize(horizontal: false, vertical: true) }.padding(.horizontal, 15).padding(.vertical, 9).frame(maxWidth: 300, alignment: .leading).background(RoundedRectangle(cornerRadius: 14).fill(Ink.paper.opacity(0.96))).transition(.scale(scale: 0.9).combined(with: .opacity)) }
            Spacer()
            if let d = g.day { HStack(alignment: .bottom) { HStack(spacing: 6) { Image(systemName: "cup.and.saucer.fill").font(.system(size: 15)); Bar(value: d.energy / 100, tint: d.energy < 30 ? Ink.red : Color(hex: 0x9b6a3f), height: 9).frame(width: 66) }.padding(10).background(Capsule().fill(Ink.paper)).accessibilityElement().accessibilityLabel("Dad's energy \(Int(d.energy)) percent"); Spacer(); Button { g.openCare() } label: { ZStack { Circle().fill(d.crying ? Ink.red : d.fuss > 55 ? Ink.pink : Ink.paper); Circle().trim(from: 0, to: 1 - d.fuss / 100).stroke(d.fuss > 60 ? Ink.red : Ink.green, style: StrokeStyle(lineWidth: 7, lineCap: .round)).rotationEffect(.degrees(-90)).padding(3.5); BabyFace(mood: d.mood, look: g.me.look).padding(14) }.frame(width: 96, height: 96) }.buttonStyle(.plain).accessibilityLabel("Look after the baby") } }
        }.padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 14).animation(.spring(duration: 0.3), value: g.bubble)
    }
}
struct Loading: View { @State private var on = false; var body: some View { ZStack { Ink.sand.ignoresSafeArea(); VStack(spacing: 18) { Image(systemName: "map.fill").font(.system(size: 54)).foregroundStyle(Ink.green).rotation3DEffect(.degrees(on ? 24 : -24), axis: (0, 1, 0)).animation(.easeInOut(duration: 0.8).repeatForever(), value: on); Text("Unfolding London").font(.loud(23)); Text("It never folds back the same way.").font(.biro(20)).foregroundStyle(Ink.biro) } }.onAppear { on = true } } }

/// Whatever is on top of the game: trouble, a choice, a little game or what came of it.
struct SheetView: View {
    @EnvironmentObject var g: Director
    var body: some View {
        if let s = g.sheet { ZStack(alignment: .bottom) {
            if case .hint(let q) = s { hint(q) } else { Color.black.opacity(0.10).ignoresSafeArea().contentShape(Rectangle()).onTapGesture {}; Card(hole: false) { content(s) }.padding(.horizontal, 12).padding(.bottom, 8) }
        }.animation(nil, value: g.beatKey) }
    }
    private func hint(_ q: Spanner) -> some View { VStack { Spacer(); HStack(spacing: 14) { BabyFace(mood: q.id == "poo" ? .proud : .amazed, look: g.me.look).frame(width: 78); Text(q.hint).font(.biro(27)).fixedSize(horizontal: false, vertical: true); Spacer(minLength: 0) }.padding(16).background(RoundedRectangle(cornerRadius: 18).fill(Ink.yellow)).overlay(RoundedRectangle(cornerRadius: 18).stroke(Ink.ink, lineWidth: 3)).padding(.horizontal, 16).padding(.bottom, 60) } }
    @ViewBuilder private func content(_ s: Sheet) -> some View {
        switch s {
        case .hint: EmptyView()
        case .spanner(let q): VStack(alignment: .leading, spacing: 12) { Text(q.title).font(.loud(q.id == "poo" ? 29 : 24)).foregroundStyle(Ink.red); Text(g.text(q)).font(.text(19)).fixedSize(horizontal: false, vertical: true); ForEach(q.choices) { c in let ok = g.day?.has(c.needs) ?? true; Button { g.choose(q, c) } label: { HStack { VStack(alignment: .leading, spacing: 1) { Text(c.label).font(.text(19, bold: true)); if !ok, let i = c.needs { Text("Not packed: \(i.title.lowercased())").font(.text(14)) } }; Spacer(); Text("\(c.minutes) min").font(.text(15)).opacity(0.7) }.multilineTextAlignment(.leading).padding(.horizontal, 15).frame(maxWidth: .infinity, minHeight: 56).background(RoundedRectangle(cornerRadius: 13).fill(ok ? Ink.sand : Ink.ink.opacity(0.06))).overlay(RoundedRectangle(cornerRadius: 13).stroke(Ink.ink, lineWidth: ok ? 2.5 : 1)) }.buttonStyle(.plain).disabled(!ok).opacity(ok ? 1 : 0.5) } }
        case .outcome(let t, let l, let good): VStack(alignment: .leading, spacing: 14) { HStack(alignment: .top, spacing: 14) { BabyFace(mood: good ? .happy : .calm, look: g.me.look).frame(width: 74); VStack(alignment: .leading, spacing: 4) { Text(t).font(.loud(20)).fixedSize(horizontal: false, vertical: true); Text(l).font(.text(19)).fixedSize(horizontal: false, vertical: true) } }; Button("Onwards") { g.dismiss() }.buttonStyle(BigButton()) }
        case .play(let t): MiniGame(t, look: g.me.look, auto: g.bot != nil) { g.scored(t, $0) }.id("\(t.title)\(t.easy)")
        case .again(let t, let q): VStack(alignment: .leading, spacing: 14) { Text("That could have gone better").font(.loud(21)).fixedSize(horizontal: false, vertical: true); Text("Deep breath. The second go is always easier. It is the same with children.").font(.text(18)).fixedSize(horizontal: false, vertical: true); Button("One more go") { var e = t; e.easy = true; g.tap(); g.sheet = .play(e) }.buttonStyle(BigButton()); Button("Own it and move on") { t.done(q) }.buttonStyle(BigButton(fill: Ink.sand, ink: Ink.ink)) }
        case .care: CareSheet()
        case .cafe(let name): VStack(alignment: .leading, spacing: 11) { Text(name).font(.loud(26)).foregroundStyle(Ink.red); Text("An invented cart. Step-free, stools for two, no changing table. Good for a feed.").font(.text(16)).foregroundStyle(Ink.grey).fixedSize(horizontal: false, vertical: true); ForEach(Words.orders.indices, id: \.self) { i in let o = Words.orders[i]; Button { g.order(i) } label: { HStack { Image(systemName: "cup.and.saucer.fill").foregroundStyle(Ink.green); Text(o.name).font(.text(18, bold: true)); Spacer(); Text("\(o.minutes) min").font(.text(15)).opacity(0.7) }.padding(.horizontal, 15).frame(maxWidth: .infinity, minHeight: 54).background(RoundedRectangle(cornerRadius: 13).fill(Ink.sand)).overlay(RoundedRectangle(cornerRadius: 13).stroke(Ink.ink, lineWidth: 2.5)) }.buttonStyle(.plain) }; Button("Not now. Said nobody") { g.tap(); g.sheet = nil }.font(.text(17, bold: true)).foregroundStyle(Ink.grey).frame(maxWidth: .infinity, minHeight: 44) }
        case .pause: VStack(spacing: 14) { Text("Paused").font(.loud(26)); Text("The baby cannot be paused. The game can.").font(.biro(20)).foregroundStyle(Ink.biro); Button("Carry on") { g.tap(); g.sheet = nil }.buttonStyle(BigButton()).padding(.top, 4); Button("Save and go to the front page") { g.leave() }.buttonStyle(BigButton(fill: Ink.sand, ink: Ink.ink)) }.frame(maxWidth: .infinity)
        case .job(let n): VStack(alignment: .leading, spacing: 14) { if let p = g.day?.story.stops[n] { Text("You made it").font(.biro(21)).foregroundStyle(Ink.biro); Text(p.name.prefix(1).uppercased() + p.name.dropFirst()).font(.loud(26)).fixedSize(horizontal: false, vertical: true); Text(p.job).font(.text(20)).fixedSize(horizontal: false, vertical: true); Button("Let's do it") { g.job(n) }.buttonStyle(BigButton()) } }
        }
    }
}
extension Director { var beatKey: Int { 0 } }

struct CareSheet: View {
    @EnvironmentObject var g: Director
    var body: some View {
        if let d = g.day { VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 14) { BabyFace(mood: d.mood, look: g.me.look).frame(width: 76); VStack(alignment: .leading, spacing: 3) { Text(d.crying ? "What is it, \(g.me.look.babyName)?" : g.me.look.babyName).font(.loud(22)).minimumScaleFactor(0.7); Text(d.asleep ? "Asleep. Back away slowly." : g.clue(d.worst)).font(.biro(20)).foregroundStyle(Ink.biro).fixedSize(horizontal: false, vertical: true) } }
            if !d.crying || g.me.settings.gentle { LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible())], spacing: 9) { ForEach(Need.allCases) { n in let v = d.needs[n]!; HStack(spacing: 7) { Image(systemName: n.symbol).font(.system(size: 14)).frame(width: 20); VStack(alignment: .leading, spacing: 2) { Text(n.title).font(.text(14, bold: true)); Bar(value: v / 100, tint: v < 30 ? Ink.red : v < 55 ? Color(hex: 0xe9a13b) : Ink.green, height: 8) } }.accessibilityElement(children: .ignore).accessibilityLabel("\(n.title) \(Int(v)) percent") } } } else { Text("Too loud to think. Go by the clue.").font(.text(17, bold: true)).foregroundStyle(Ink.red) }
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible())], spacing: 10) { ForEach(Care.allCases) { c in let no = d.can(c); Button { g.care(c) } label: { VStack(spacing: 1) { Text(c.title).font(.text(18, bold: true)); if let t = stock(c, d) { Text(t).font(.text(13)).opacity(0.75) } }.frame(maxWidth: .infinity, minHeight: 54).background(RoundedRectangle(cornerRadius: 13).fill(Ink.sand)).overlay(RoundedRectangle(cornerRadius: 13).stroke(Ink.ink, lineWidth: 2.5)) }.buttonStyle(.plain).disabled(no != nil).opacity(no == nil ? 1 : 0.4) }; Button { g.tap(); g.sheet = nil } label: { Text("Keep walking").font(.text(18, bold: true)).foregroundStyle(.white).frame(maxWidth: .infinity, minHeight: 54).background(RoundedRectangle(cornerRadius: 13).fill(Ink.red)) }.buttonStyle(.plain) }
            Text(g.world?.nearBench == true ? "There is a seat here. Perfect." : "No seat nearby. It works, but slower.").font(.text(14)).foregroundStyle(Ink.grey)
        } }
    }
    private func stock(_ c: Care, _ d: Day) -> String? { switch c { case .feed: "\(d.bag[.milk, default: 0]) milk, \(d.bag[.snack, default: 0]) snacks"; case .change: "\(d.bag[.nappies, default: 0]) nappies"; default: nil } }
}
