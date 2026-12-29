import SwiftUI
import SceneKit

struct Root: View {
    @EnvironmentObject var g: Director
    var body: some View {
        ZStack {
            switch g.screen {
            case .title: Title(); case .homes: Homes(); case .dress: Dress(); case .episodes: Episodes(); case .brief(let n): Brief(e: Story.episode(n)); case .bag: Bag(); case .board: Board(); case .train(let h): Train(home: h).id(h)
            case .plan(let n): Plan(n: n).id(n); case .stride(let n): Stride(n: n).id(n); case .street, .wander: StreetView(); case .extra: Extra(); case .result: Results(); case .notebook: Notebook(); case .settings: SettingsView(); case .credits: Credits(); case .pick: Pick()
            }
            SheetView()
        }.background(Ink.sand.ignoresSafeArea()).foregroundStyle(Ink.ink).dynamicTypeSize(...DynamicTypeSize.xLarge)
    }
}

struct Set3D: UIViewRepresentable { // a small set with Dad in it
    let make: () -> Stage
    final class Keep { var s: Stage? }
    func makeCoordinator() -> Keep { Keep() }
    func makeUIView(context c: Context) -> SCNView { let v = SCNView(), s = make(); c.coordinator.s = s; v.scene = s.scene; v.pointOfView = s.camera; v.antialiasingMode = .multisampling4X; v.preferredFramesPerSecond = 60; v.rendersContinuously = true; v.isPlaying = true; v.isUserInteractionEnabled = false; v.isAccessibilityElement = false; return v }
    func updateUIView(_ v: SCNView, context: Context) {}
    static func dismantleUIView(_ v: SCNView, coordinator c: Keep) { c.s?.stop(); v.scene = nil; c.s = nil }
}
struct City3D: UIViewRepresentable {
    let world: World
    func makeUIView(context: Context) -> SCNView { let v = SCNView(); v.antialiasingMode = .multisampling2X; v.preferredFramesPerSecond = 60; v.rendersContinuously = true; v.isUserInteractionEnabled = false; return v }
    func updateUIView(_ v: SCNView, context: Context) { if v.scene !== world.scene { v.scene = world.scene; v.pointOfView = world.camera; v.isPlaying = true; world.view = v } }
    static func dismantleUIView(_ v: SCNView, coordinator: ()) { v.scene = nil }
}

/// A page with a title, scrolling paper and a button at the bottom.
struct Page<C: View, F: View>: View {
    let title: String; var note = "", back: (() -> Void)?; @ViewBuilder var content: C; @ViewBuilder var foot: F
    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 12) { if let back { Button(action: back) { Image(systemName: "chevron.left").font(.system(size: 20, weight: .black)) }.buttonStyle(Round()).accessibilityLabel("Back") }; VStack(alignment: .leading, spacing: 2) { Text(title).font(.loud(27)).lineLimit(2).minimumScaleFactor(0.7); if !note.isEmpty { Text(note).font(.biro(18)).foregroundStyle(Ink.biro) } }.padding(.top, 6); Spacer(minLength: 0) }.padding(.horizontal, 18).padding(.vertical, 10)
            ScrollView { VStack(spacing: 14) { content }.padding(.horizontal, 16).padding(.bottom, 22).padding(.top, 4) }.scrollIndicators(.hidden)
            VStack(spacing: 10) { foot }.padding(.horizontal, 20).padding(.bottom, 14).padding(.top, 8)
        }
    }
}

struct Title: View {
    @EnvironmentObject var g: Director
    var body: some View {
        ZStack {
            Ink.yellow.ignoresSafeArea(); Set3D { Stage(.cover, look: g.me.look, episode: 1) }.ignoresSafeArea().accessibilityHidden(true)
            VStack(spacing: 0) {
                VStack(spacing: -14) { ForEach(["PRAM", "DAD"], id: \.self) { w in ZStack { Text(w).foregroundStyle(Ink.ink).offset(x: 4, y: 5); Text(w).foregroundStyle(w == "DAD" ? Ink.red : Ink.paper) }.font(.loud(78)) } }.rotationEffect(.degrees(-3)).padding(.top, 14).accessibilityElement().accessibilityLabel("Pram Dad")
                Text("London is hard enough.\nTry doing it with a baby.").font(.biro(23)).multilineTextAlignment(.center).padding(.top, 8); Spacer()
                VStack(spacing: 14) {
                    if g.me.today != nil { Button("Carry on") { g.resume() }.buttonStyle(BigButton()) }
                    Button(g.me.home == nil ? "Leave the house" : "Days out") { g.go(g.me.home == nil ? .homes : .episodes) }.buttonStyle(BigButton(fill: g.me.today == nil ? Ink.red : Ink.green))
                    HStack(spacing: 12) { Button("Wander London") { g.go(.pick) }.buttonStyle(BigButton(fill: Ink.paper, ink: Ink.ink)); Button { g.go(.notebook) } label: { Image(systemName: "book.closed.fill").font(.system(size: 20)) }.buttonStyle(Round()).accessibilityLabel("Notebook"); Button { g.go(.settings) } label: { Image(systemName: "gearshape.fill").font(.system(size: 20)) }.buttonStyle(Round()).accessibilityLabel("Settings") }
                }.padding(.horizontal, 24).padding(.bottom, 18)
            }
        }.onAppear { Sound.shared.tune("street") }
    }
}

struct Homes: View {
    @EnvironmentObject var g: Director
    var body: some View {
        Page(title: "Where do you live?", note: "All real stops, north to south.", back: { g.go(.title) }) {
            Card { VStack(spacing: 0) { ForEach(Array(Railway.homes.enumerated()), id: \.element.id) { i, s in let on = g.me.home == s.name
                Button { g.me.home = s.name; g.tap(); g.save() } label: { HStack(spacing: 14) { ZStack { Rectangle().fill(Ink.red).frame(width: 6).padding(.top, i == 0 ? 30 : 0).padding(.bottom, i == 8 ? 30 : 0); Circle().fill(on ? Ink.red : Ink.paper).frame(width: 22, height: 22).overlay(Circle().stroke(Ink.ink, lineWidth: 3)) }.frame(width: 26); VStack(alignment: .leading, spacing: 1) { Text(s.name).font(.text(18, bold: true)); Text(s.quip).font(.text(14)).foregroundStyle(Ink.grey).fixedSize(horizontal: false, vertical: true) }.multilineTextAlignment(.leading); Spacer(minLength: 0); if on { Text("home").font(.biro(18)).foregroundStyle(Ink.biro) } }.frame(minHeight: 64).contentShape(Rectangle()) }.buttonStyle(.plain).accessibilityAddTraits(on ? .isSelected : []) } }.padding(.top, 8) }
            Text("Journey times in the game are simulated. Pram Dad is not connected with any railway company.").font(.text(13)).foregroundStyle(Ink.grey).multilineTextAlignment(.center)
        } foot: { Button("This is home") { g.go(.dress) }.buttonStyle(BigButton()).disabled(g.me.home == nil).opacity(g.me.home == nil ? 0.45 : 1) }
    }
}

struct Swatches: View { let label: String, colours: [Int]; @Binding var pick: Int; var body: some View { HStack { Text(label).font(.text(16, bold: true)).frame(width: 92, alignment: .leading); ForEach(colours.indices, id: \.self) { i in Button { pick = i; Buzz.tap() } label: { Circle().fill(Color(hex: colours[i])).frame(width: 36, height: 36).overlay(Circle().stroke(Ink.ink, lineWidth: pick == i ? 4 : 1.5)) }.buttonStyle(.plain).frame(minWidth: 44, minHeight: 44).accessibilityLabel("\(label) \(i + 1)").accessibilityAddTraits(pick == i ? .isSelected : []) } } } }
struct Dress: View {
    @EnvironmentObject var g: Director
    var body: some View {
        Page(title: "Who is going out?", note: "Nobody is ready. That is fine.", back: { g.go(g.me.best.isEmpty ? .homes : .settings) }) {
            Set3D { Stage(.home, look: g.me.look, episode: 1) }.id("\(g.me.look)").frame(height: 290).clipShape(RoundedRectangle(cornerRadius: 18)).overlay(RoundedRectangle(cornerRadius: 18).stroke(Ink.ink, lineWidth: 3)).accessibilityLabel("Dad, the pram and the baby in the hall")
            Card { VStack(alignment: .leading, spacing: 8) {
                HStack { Text("Baby").font(.text(16, bold: true)).frame(width: 92, alignment: .leading); TextField("Name", text: Binding(get: { g.me.look.babyName }, set: { g.me.look.babyName = String($0.prefix(12)) })).font(.biro(24)).foregroundStyle(Ink.biro).autocorrectionDisabled().submitLabel(.done) }
                Swatches(label: "Baby", colours: Palette.skin, pick: $g.me.look.babySkin); Swatches(label: "Baby hat", colours: Palette.hats, pick: $g.me.look.hat); Swatches(label: "Pram", colours: Palette.prams, pick: $g.me.look.pram); Swatches(label: "Dad", colours: Palette.skin, pick: $g.me.look.skin); Swatches(label: "Dad's hair", colours: Palette.hair, pick: $g.me.look.hair)
                HStack { Text("Beard").font(.text(16, bold: true)).frame(width: 92, alignment: .leading); Picker("Beard", selection: $g.me.look.beard) { Text("None").tag(0); Text("Yes").tag(1); Text("Going grey").tag(2) }.pickerStyle(.segmented) }
            }.padding(.top, 10) }
        } foot: { Button("Out we go") { if g.me.look.babyName.trimmingCharacters(in: .whitespaces).isEmpty { g.me.look.babyName = "Bea" }; g.save(); g.go(.episodes) }.buttonStyle(BigButton()) }
    }
}

struct Rosette: View { let medal: Medal; var size: CGFloat = 60; var body: some View { let c: Color = [.gold: Color(hex: 0xf0b429), .silver: Color(hex: 0xb9c3cc), .bronze: Color(hex: 0xc98a4b), .none: Ink.pink][medal]!; ZStack { ForEach([-16.0, 16], id: \.self) { a in RoundedRectangle(cornerRadius: 3).fill(Ink.red).frame(width: size * 0.24, height: size * 0.62).rotationEffect(.degrees(a), anchor: .top).offset(x: a / 32 * size * 0.3, y: size * 0.5) }; ForEach(0..<12, id: \.self) { i in Circle().fill(c).frame(width: size * 0.3).offset(y: -size * 0.38).rotationEffect(.degrees(Double(i) * 30)) }; Circle().fill(c).frame(width: size * 0.8); Circle().fill(Ink.paper).frame(width: size * 0.58); Image(systemName: "stroller.fill").font(.system(size: size * 0.26)).foregroundStyle(Ink.ink) }.frame(width: size * 1.1, height: size * 1.45).accessibilityLabel(medal.title) } }

struct Episodes: View {
    @EnvironmentObject var g: Director
    var body: some View {
        Page(title: "Days out", note: "Six days. One baby. Much bigger each time.", back: { g.go(.title) }) {
            ForEach(Story.episodes) { e in let open = g.me.open(e.id), best = g.me.best[e.id]
                Button { if open { g.go(.brief(e.id)) } } label: { Card(tilt: e.id % 2 == 0 ? 0.6 : -0.6, hole: false) { HStack(spacing: 14) { ZStack { RoundedRectangle(cornerRadius: 14).fill([Ink.yellow, Ink.sky, Color(hex: 0xf2a65a), Ink.pink, Color(hex: 0x9cc58b), Color(hex: 0xc3b1dd)][e.id - 1]); BabyFace(mood: open ? [.asleep, .amazed, .happy, .proud, .happy, .sad][e.id - 1] : .asleep, look: g.me.look).padding(7).scaleEffect(0.76 + Double(e.id) * 0.045) }.frame(width: 82, height: 82)
                    VStack(alignment: .leading, spacing: 3) { Text(e.age).font(.biro(17)).foregroundStyle(Ink.biro); Text(e.title).font(.loud(18)).fixedSize(horizontal: false, vertical: true); Text(open ? e.blurb : "Opens when episode \(e.id - 1) is done.").font(.text(14)).foregroundStyle(Ink.grey).fixedSize(horizontal: false, vertical: true) }.multilineTextAlignment(.leading); Spacer(minLength: 0); if let b = best, b.passed { Rosette(medal: b.medal, size: 38) } else if !open { Image(systemName: "lock.fill").foregroundStyle(Ink.grey) } } } }.buttonStyle(.plain).opacity(open ? 1 : 0.62) }
        } foot: { EmptyView() }
    }
}

struct Brief: View {
    @EnvironmentObject var g: Director; let e: Episode
    var body: some View {
        Page(title: e.title, note: e.age, back: { g.go(.episodes) }) {
            Card(tilt: -0.7) { VStack(alignment: .leading, spacing: 13) {
                Text(e.blurb).font(.text(20, bold: true)).fixedSize(horizontal: false, vertical: true).padding(.top, 10)
                row("face.smiling", "The baby", e.change); row("stroller.fill", "The pram", e.pram); row("tshirt.fill", "Dad", e.outfit)
                Rectangle().fill(Ink.ink.opacity(0.15)).frame(height: 2)
                ForEach(Array(e.stops.enumerated()), id: \.offset) { i, s in HStack(alignment: .firstTextBaseline, spacing: 10) { Text("\(i + 1)").font(.loud(17)).foregroundStyle(Ink.red).frame(width: 20); VStack(alignment: .leading) { Text(s.name.prefix(1).uppercased() + s.name.dropFirst()).font(.text(18, bold: true)); Text(s.job).font(.biro(18)).foregroundStyle(Ink.biro).fixedSize(horizontal: false, vertical: true) } } }
                Text("10 km on foot. Home by \(String(format: "%02d:%02d", e.bath / 60, e.bath % 60)) for dinner and bath.").font(.text(17, bold: true)).fixedSize(horizontal: false, vertical: true)
            }.overlay(alignment: .bottomTrailing) { CoffeeRing().offset(x: 14, y: 18) } }
            if g.me.help(e.id) > 0 { Text("Gran has done the sandwiches. That helps.").font(.biro(20)).foregroundStyle(Ink.biro) }
        } foot: { Button("Pack the bag") { g.begin(e.id) }.buttonStyle(BigButton()) }
    }
    private func row(_ s: String, _ a: String, _ b: String) -> some View { HStack(alignment: .top, spacing: 12) { Image(systemName: s).font(.system(size: 18, weight: .bold)).foregroundStyle(Ink.green).frame(width: 26); VStack(alignment: .leading, spacing: 0) { Text(a).font(.text(14, bold: true)).foregroundStyle(Ink.grey); Text(b).font(.text(17)).fixedSize(horizontal: false, vertical: true) } } }
}

struct Bag: View {
    @EnvironmentObject var g: Director; @State private var picked: [Item] = []
    var slots: Int { g.day?.story.slots ?? 6 }
    var body: some View {
        Page(title: "Pack the bag", note: "Room for \(slots). There are ten things.", back: { g.go(.episodes) }) {
            HStack(spacing: 12) { Image(systemName: g.day?.weather.symbol ?? "cloud.fill").font(.system(size: 30)).foregroundStyle(Ink.green); VStack(alignment: .leading) { Text(g.day?.weather.title ?? "").font(.text(18, bold: true)); Text("The forecast. Take it as a rumour.").font(.biro(17)).foregroundStyle(Ink.biro) }; Spacer() }.padding(14).background(RoundedRectangle(cornerRadius: 14).fill(Ink.paper))
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())], spacing: 12) { ForEach(Item.allCases) { i in let on = picked.contains(i)
                Button { Buzz.tap(); if on { picked.removeAll { $0 == i } } else if picked.count < slots { picked.append(i); Sound.shared.play(.pop, 0.5) } else { Buzz.bad() } } label: { VStack(alignment: .leading, spacing: 4) { HStack { Image(systemName: i.symbol).font(.system(size: 23)).foregroundStyle(on ? Ink.paper : Ink.green); Spacer(); if on { Image(systemName: "checkmark").font(.system(size: 15, weight: .black)).foregroundStyle(Ink.yellow) } }; Text(i.title).font(.text(18, bold: true)); Text(i.why).font(.text(13)).opacity(0.8).fixedSize(horizontal: false, vertical: true); Spacer(minLength: 0) }.multilineTextAlignment(.leading).foregroundStyle(on ? Ink.paper : Ink.ink).padding(13).frame(maxWidth: .infinity, minHeight: 116, alignment: .topLeading).background(RoundedRectangle(cornerRadius: 14).fill(on ? Ink.green : Ink.paper)).overlay(RoundedRectangle(cornerRadius: 14).stroke(Ink.ink, lineWidth: on ? 3 : 1.5)) }.buttonStyle(.plain).accessibilityAddTraits(on ? .isSelected : []) } }
        } foot: { Button(picked.count == slots ? "That will have to do" : "\(picked.count) of \(slots) in the bag") { g.pack(picked) }.buttonStyle(BigButton()).disabled(picked.count < slots).opacity(picked.count < slots ? 0.5 : 1) }
    }
}

struct Board: View {
    @EnvironmentObject var g: Director
    var body: some View {
        let d = g.day, home = g.goingHome, b = WayBack.of(d?.episode ?? 1), from = home ? (b.to == "Blackfriars" ? "London Blackfriars" : b.to) : (d?.home ?? "")
        Page(title: from, note: home ? "Homeward. Nearly." : "Platform found. Eventually.") {
            if home { Card(tilt: 0.5, hole: false) { VStack(alignment: .leading, spacing: 4) { Text(b.line).font(.text(18, bold: true)); Text("\(b.from) to \(b.to)").font(.text(16)); Text(b.note).font(.biro(18)).foregroundStyle(Ink.biro) } } }
            VStack(alignment: .leading, spacing: 16) { HStack { Text(d?.time ?? "").monospacedDigit(); Spacer(); Text("Simulated trains") }.font(.text(16, bold: true)).foregroundStyle(Color(hex: 0xffb547))
                ForEach(Array((d?.departures() ?? []).enumerated()), id: \.offset) { i, t in Button { g.board(t, home: home) } label: { HStack { VStack(alignment: .leading, spacing: 3) { Text(home ? "to \(d?.home ?? "")" : "to \(d?.story.arrival ?? "")").font(.text(18, bold: true)); Text(t.roomy ? "12 carriages. Room for a pram and its opinions." : "8 carriages. Everybody breathes in.").font(.text(15)).fixedSize(horizontal: false, vertical: true); if t.late > 0 { Text("Running \(t.late) min late").font(.text(15, bold: true)).foregroundStyle(Color(hex: 0xff8a7a)) } }.multilineTextAlignment(.leading); Spacer(); Text("\(t.wait) min").font(.loud(20)) }.foregroundStyle(Color(hex: 0xffc56b)).padding(15).background(RoundedRectangle(cornerRadius: 10).fill(.white.opacity(0.08))) }.buttonStyle(.plain) }
            }.padding(16).background(RoundedRectangle(cornerRadius: 14).fill(Color(hex: 0x15191f))).overlay(RoundedRectangle(cornerRadius: 14).stroke(Color(hex: 0x4a525c), lineWidth: 5))
            Card(hole: false) { VStack(alignment: .leading, spacing: 6) { Text("From Dad's plan").font(.biro(20)).foregroundStyle(Ink.biro); Text("Use the lift. Stand back from the edge, brake on. Carriage with the wheelchair space has the most room. Train miles do not count towards the 10 km, however hard it was.").font(.text(16)).fixedSize(horizontal: false, vertical: true) } }
        } foot: { Text("Tap a train").font(.biro(20)).foregroundStyle(Ink.biro) }
    }
}

struct Train: View {
    @EnvironmentObject var g: Director; let home: Bool; @State private var ready = false
    var body: some View {
        ZStack { Set3D { Stage(.train, look: g.me.look, episode: g.day?.episode ?? 1, stains: g.day?.stains ?? [], mood: home ? .asleep : .amazed, tired: home ? 0.8 : 0.3) }.ignoresSafeArea()
            VStack { VStack(spacing: 2) { Text(home ? "Next stop, home" : "Next stop, London").font(.loud(24)); Text(home ? "Asleep on the train. Of course." : "Nose on the window. Hers, too.").font(.biro(19)).foregroundStyle(Ink.biro) }.padding(16).frame(maxWidth: .infinity).background(RoundedRectangle(cornerRadius: 14).fill(Ink.paper)).padding(.horizontal, 18).padding(.top, 8); Spacer(); Button(home ? "Home" : "This is us") { g.alight(home: home) }.buttonStyle(BigButton()).padding(.horizontal, 24).padding(.bottom, 18).opacity(ready ? 1 : 0).disabled(!ready) }
        }.task { try? await Task.sleep(for: .seconds(1.8)); if !home { g.trainTrouble() }; ready = true }
    }
}

/// Dad's map. The streets are real; his pen line is an artist's impression.
struct MapView: View {
    let a: Spot, b: Spot; var way: Way?, progress: Double?, look = Look(), stops: [(Spot, String)] = []
    static let image = Bundle.main.url(forResource: "planning-map", withExtension: "jpg").flatMap { UIImage(contentsOfFile: $0.path) }
    static func bend(_ w: Way) -> Double { [.fastest: 0.03, .stepFree: 0.16, .smooth: -0.24, .facilities: 0.28, .bus: -0.10, .tube: 0.0][w]! }
    static func curve(_ a: Spot, _ b: Spot, _ w: Way, _ t: Double) -> Spot { let k = bend(w), wob = w.walks ? sin(t * 17) * 0.018 + sin(t * 7) * 0.02 : 0, s = 4 * t * (1 - t) * k + wob * sin(t * .pi); return Spot(a.x + (b.x - a.x) * t - (b.z - a.z) * s, a.z + (b.z - a.z) * t + (b.x - a.x) * s) }
    var body: some View {
        Canvas { c, s in
            let span = max(abs(b.x - a.x) * 1.7 / s.width, abs(b.z - a.z) * 1.9 / s.height, 4.2), k = 1 / span; var cx = (a.x + b.x) / 2, cz = (a.z + b.z) / 2; let hw = s.width / 2 * span, hh = s.height / 2 * span; cx = min(4352 - hw, max(-4096 + hw, cx)); cz = min(3328 - hh, max(-1792 + hh, cz))
            func q(_ p: Spot) -> CGPoint { CGPoint(x: (p.x - cx) * k + s.width / 2, y: (p.z - cz) * k + s.height / 2) }
            if let i = MapView.image { let o = q(Spot(-4096, -1792)); c.draw(Image(uiImage: i), in: CGRect(x: o.x, y: o.y, width: i.size.width * i.scale * 4 * k, height: i.size.height * i.scale * 4 * k)) }
            for w in Way.allCases where way == nil || way == w { var p = Path(); for i in 0...60 { let u = q(MapView.curve(a, b, w, Double(i) / 60)); i == 0 ? p.move(to: u) : p.addLine(to: u) }; let on = way == w; c.stroke(p, with: .color(.white.opacity(on ? 0.9 : 0.6)), style: StrokeStyle(lineWidth: on ? 10 : 5, lineCap: .round)); c.stroke(p, with: .color((w == .bus ? Ink.red : w == .tube ? Ink.ink : Ink.biro).opacity(on ? 1 : 0.55)), style: StrokeStyle(lineWidth: on ? 5 : 2.5, lineCap: .round, dash: w.walks ? [] : [9, 8])) }
            for (p, n) in [(a, "You"), (b, "There")] { let u = q(p); Draw.shape(c, Draw.oval(u.x, u.y, 20, 20), n == "You" ? Ink.yellow : Ink.red, 3); let t = c.resolve(Text(n).font(.biro(19)).foregroundColor(Ink.ink)), z = t.measure(in: s); c.fill(Path(roundedRect: CGRect(x: u.x + 11, y: u.y - 27, width: z.width + 10, height: z.height), cornerRadius: 5), with: .color(Ink.paper.opacity(0.92))); c.draw(t, at: CGPoint(x: u.x + 16, y: u.y - 27), anchor: .topLeading) }
            if let progress, let way { let u = q(MapView.curve(a, b, way, progress)), n = q(MapView.curve(a, b, way, min(1, progress + 0.02))); if way.walks { var g = c; g.translateBy(x: u.x, y: u.y - 26 - abs(sin(progress * 90)) * 3); if n.x < u.x { g.scaleBy(x: -1, y: 1) }; Draw.pram(g, 0, 0, Color(hex: Palette.prams[look.pram % 5]), 0.72) } else { Draw.shape(c, Draw.box(u.x, u.y - 16, 46, 34, 7), way == .bus ? Ink.red : Ink.paper, 3); for i in 0..<3 { c.fill(Draw.box(u.x - 13 + CGFloat(i) * 13, u.y - 20, 9, 10, 2), with: .color(Color(hex: 0xbfe0ee))) } } }
        }.accessibilityLabel("A map of the streets between here and the next stop")
    }
}

struct Plan: View {
    @EnvironmentObject var g: Director; let n: Int; @State private var pick: Way?
    var body: some View {
        let list = g.routes(n), stop = g.day?.story.stops[n]
        VStack(spacing: 0) {
            ZStack(alignment: .bottomLeading) { MapView(a: g.place(n - 1), b: g.place(n), way: pick, look: g.me.look); Text("© OpenStreetMap contributors").font(.text(11)).padding(4).background(Ink.paper.opacity(0.85)) }.frame(maxHeight: 285).overlay(alignment: .topLeading) { Text("To \(stop?.name ?? "")").font(.loud(20)).padding(.horizontal, 12).padding(.vertical, 8).background(RoundedRectangle(cornerRadius: 8).fill(Ink.yellow)).overlay(RoundedRectangle(cornerRadius: 8).stroke(Ink.ink, lineWidth: 2.5)).padding(12) }.overlay(alignment: .bottom) { Rectangle().fill(Ink.ink).frame(height: 3) }
            if let d = g.day { HStack(spacing: 14) { Label(d.time, systemImage: "clock.fill"); Label(String(format: "%.1f of 10 km", d.walked), systemImage: "figure.walk"); Spacer(); BabyFace(mood: d.mood, look: g.me.look).frame(width: 40) }.font(.text(17, bold: true)).padding(.horizontal, 18).padding(.vertical, 8) }
            ScrollView { VStack(spacing: 9) { ForEach(list) { r in let on = pick == r.way
                Button { pick = r.way; Buzz.tap() } label: { HStack(spacing: 12) { Image(systemName: r.way.symbol).font(.system(size: 20, weight: .bold)).frame(width: 30).foregroundStyle(on ? Ink.yellow : Ink.green); VStack(alignment: .leading, spacing: 1) { Text(r.way.title).font(.text(18, bold: true)); Text(r.note).font(.text(14)).opacity(0.8).fixedSize(horizontal: false, vertical: true); Text("Step-free: \(r.stepFree)").font(.text(14, bold: true)).foregroundStyle(on ? Ink.yellow : r.stepFree == "yes" ? Ink.green : r.stepFree == "no" ? Ink.red : Ink.grey) }.multilineTextAlignment(.leading); Spacer(minLength: 4); VStack(alignment: .trailing) { Text("\(r.minutes) min").font(.text(18, bold: true)); Text(String(format: "%.1f km walked", r.walked)).font(.text(13)) } }.foregroundStyle(on ? Ink.paper : Ink.ink).padding(.horizontal, 13).padding(.vertical, 9).background(RoundedRectangle(cornerRadius: 12).fill(on ? Ink.green : Ink.paper)).overlay(RoundedRectangle(cornerRadius: 12).stroke(Ink.ink, lineWidth: on ? 3 : 1.2)) }.buttonStyle(.plain) }
                Text("Dad drew these lines himself. Please do not navigate by them.").font(.biro(17)).foregroundStyle(Ink.biro) }.padding(.horizontal, 16).padding(.vertical, 6) }.scrollIndicators(.hidden)
            Button(pick == nil ? "Pick a way" : "Off we go") { if let r = list.first(where: { $0.way == pick }) { g.take(r, n) } }.buttonStyle(BigButton()).disabled(pick == nil).opacity(pick == nil ? 0.5 : 1).padding(.horizontal, 20).padding(.bottom, 14).padding(.top, 6)
        }
    }
}

/// The long walk between places, told quickly: a pen line, a pram and things to point at.
struct Stride: View {
    @EnvironmentObject var g: Director; let n: Int; @State private var t = 0.0; @State private var last: Date?; @State private var told = false; @State private var seen: Set<Int> = []; @State private var done = false
    private let things = ["Bus!", "Good dog", "A nice door"]
    private var spots: some View { GeometryReader { q in ForEach(0..<3, id: \.self) { i in let at: Double = 0.2 + Double(i) * 0.27; if t > at && t < at + 0.24 && !seen.contains(i) { spot(i).position(x: q.size.width * [CGFloat(0.28), 0.70, 0.36][i], y: q.size.height * [CGFloat(0.30), 0.42, 0.62][i]).transition(.scale) } } } }
    private func spot(_ i: Int) -> some View { Button { seen.insert(i); g.day?.sight(); Sound.shared.play(.pop); Buzz.tap() } label: { Label(things[i], systemImage: ["bus.fill", "dog.fill", "door.left.hand.closed"][i]).font(.biro(23)).foregroundStyle(Ink.ink).padding(14).background(Capsule().fill(Ink.yellow)).overlay(Capsule().stroke(Ink.ink, lineWidth: 3)) }.buttonStyle(.plain) }
    private func head(_ r: Route?) -> some View { VStack { Card(hole: false) { VStack(alignment: .leading, spacing: 8) { Text(r?.way.walks ?? true ? "Walking to \(g.day?.story.stops[n].name ?? "")" : "Riding to \(g.day?.story.stops[n].name ?? "")").font(.loud(19)).fixedSize(horizontal: false, vertical: true); Bar(value: t, tint: Ink.red); Text(g.day?.asleep == true ? "Asleep. Do not stop. Do not ever stop." : "Tap what you see. Pointing is most of the job.").font(.biro(18)).foregroundStyle(Ink.biro).fixedSize(horizontal: false, vertical: true) } }.padding(.horizontal, 14); Spacer() } }
    var body: some View {
        let way = g.route?.way ?? .stepFree, r = g.route
        TimelineView(.animation) { c in
            ZStack { MapView(a: g.place(n - 1), b: g.place(n), way: way, progress: t, look: g.me.look).ignoresSafeArea()
                spots
                head(r)
            }.onChange(of: c.date) { _, d in guard g.sheet == nil else { last = d; return }; t = min(1, t + min(0.05, last.map { d.timeIntervalSince($0) } ?? 0) / 7); last = d; if t > 0.5 && !told { told = true; g.strideTrouble() }; if t >= 1 && !done { done = true; g.arrive(n) } }
        }
    }
}

struct Extra: View {
    @EnvironmentObject var g: Director
    var body: some View {
        let d = g.day, owed = max(0, 9.2 - (d?.walked ?? 0)), b = WayBack.of(d?.episode ?? 1)
        Page(title: "All three done", note: "Dad is a little bit proud.") {
            Card(tilt: -0.5) { VStack(alignment: .leading, spacing: 14) { Text(String(format: "%.1f km", d?.walked ?? 0)).font(.loud(40)).padding(.top, 8); Bar(value: (d?.walked ?? 0) / 10, tint: Ink.green, height: 16); Text(owed > 0 ? "The walk to the front door is another 0.8. That still leaves \(String(format: "%.1f", owed)) to find." : "With the walk home, that is the full ten. Legs like a postie.").font(.text(18)).fixedSize(horizontal: false, vertical: true); Text("It is \(d?.time ?? ""). Bath is in \(d?.minutesLeft ?? 0) minutes. The train and the walk home take about \(Railway.ride(from: d?.home ?? "", to: d?.story.arrival ?? "") + 30).").font(.text(17, bold: true)).fixedSize(horizontal: false, vertical: true) } }
            Card(tilt: 0.5, hole: false) { VStack(alignment: .leading, spacing: 4) { Text("The way back").font(.biro(20)).foregroundStyle(Ink.biro); Text("\(b.line). \(b.from) to \(b.to).").font(.text(18, bold: true)).fixedSize(horizontal: false, vertical: true); Text(b.note).font(.text(16)) } }
        } foot: { if owed > 0 { Button("One more lap: 1 km, 13 minutes") { g.lap(1) }.buttonStyle(BigButton(fill: Ink.green)) }; Button("Take everybody home") { g.headHome() }.buttonStyle(BigButton()) }
    }
}

struct Results: View {
    @EnvironmentObject var g: Director
    var body: some View {
        if let r = g.result { ZStack(alignment: .top) {
            Color(hex: 0xf3c9a5).ignoresSafeArea(); Set3D { Stage(.home, look: g.me.look, episode: r.episode, mood: r.passed ? .proud : .asleep, tired: 0.7) }.frame(height: 330).ignoresSafeArea(edges: .top)
            ScrollView { VStack(spacing: 14) { Color.clear.frame(height: 214)
                Card(hole: false) { VStack(alignment: .leading, spacing: 12) { HStack(alignment: .top) { VStack(alignment: .leading, spacing: 2) { Text(r.medal.title).font(.loud(28)).fixedSize(horizontal: false, vertical: true); Text("\(r.total) out of 100").font(.text(19, bold: true)).foregroundStyle(Ink.red) }; Spacer(); Rosette(medal: r.medal, size: 62) }; Text(r.line).font(.biro(22)).foregroundStyle(Ink.biro).fixedSize(horizontal: false, vertical: true)
                    ForEach(r.parts) { p in VStack(alignment: .leading, spacing: 3) { HStack { Text(p.name).font(.text(16, bold: true)); Spacer(); Text("\(p.got) of \(p.of)").font(.text(16, bold: true)) }; Bar(value: Double(p.got) / Double(p.of), tint: Ink.green, height: 9); Text(p.say).font(.text(14)).foregroundStyle(Ink.grey) } }
                    Text(String(format: "Trains, buses and Tubes: %.0f km. They do not count.", r.ridden)).font(.text(14)).foregroundStyle(Ink.grey) } }
                ForEach(g.badges) { b in Card(tilt: 0.8, hole: false) { HStack(spacing: 14) { Image(systemName: b.symbol).font(.system(size: 28)).foregroundStyle(Ink.red).frame(width: 40); VStack(alignment: .leading) { Text(b.title).font(.loud(17)); Text(b.how).font(.text(14)).foregroundStyle(Ink.grey) } } } }
                Button(r.passed && r.episode < 6 ? "Next day out" : "Days out") { g.go(r.passed && r.episode < 6 ? .brief(r.episode + 1) : .episodes) }.buttonStyle(BigButton()).padding(.horizontal, 4); Button(r.passed ? "Go again for a better medal" : "Try that day again") { g.go(.brief(r.episode)) }.buttonStyle(BigButton(fill: Ink.paper, ink: Ink.ink)).padding(.horizontal, 4)
            }.padding(.horizontal, 16).padding(.bottom, 30) }.scrollIndicators(.hidden)
        } } else { Episodes() }
    }
}

struct Notebook: View {
    @EnvironmentObject var g: Director
    var body: some View {
        let p = g.me
        Page(title: "The notebook", note: "Proof that it happened.", back: { g.go(.title) }) {
            Card { LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 14) { stat("\(p.days)", "days out"); stat(String(format: "%.0f", p.walked), "km walked"); stat("\(p.changes)", "nappies"); stat("\(p.coffees)", "coffees"); stat(String(format: "%.0f", p.ridden), "km ridden"); stat("\(p.places.count)", "places") }.padding(.top, 10) }
            Card(tilt: 0.4, hole: false) { VStack(alignment: .leading, spacing: 12) { Text("Badges").font(.loud(19)); ForEach(Badge.allCases) { b in let on = p.badges.contains(b); HStack(spacing: 12) { Image(systemName: b.symbol).font(.system(size: 20)).frame(width: 40, height: 40).background(Circle().fill(on ? Ink.yellow : Ink.ink.opacity(0.08))); VStack(alignment: .leading) { Text(b.title).font(.text(17, bold: true)); Text(b.how).font(.text(14)).foregroundStyle(Ink.grey) }; Spacer(); if on { Image(systemName: "checkmark.seal.fill").foregroundStyle(Ink.green) } }.opacity(on ? 1 : 0.6).accessibilityElement(children: .combine) } } }
            Card(tilt: -0.4, hole: false) { VStack(alignment: .leading, spacing: 8) { Text("London, spotted").font(.loud(19)); Text("\(p.found.count) of \(Places.marks.count) landmarks. Wander to find the rest.").font(.biro(18)).foregroundStyle(Ink.biro); ForEach(Places.marks.indices, id: \.self) { i in let on = p.found.contains(i); HStack { Image(systemName: on ? "checkmark" : "circle.dotted").foregroundStyle(on ? Ink.green : Ink.grey).frame(width: 22); Text(Places.marks[i].name).font(.text(16, bold: on)).foregroundStyle(on ? Ink.ink : Ink.grey) } } } }
        } foot: { EmptyView() }
    }
    private func stat(_ a: String, _ b: String) -> some View { VStack(spacing: 0) { Text(a).font(.loud(27)).foregroundStyle(Ink.red); Text(b).font(.text(14)).foregroundStyle(Ink.grey) } }
}

struct SettingsView: View {
    @EnvironmentObject var g: Director; @State private var sure = false
    var body: some View {
        Page(title: "Settings", back: { g.go(.title) }) {
            Card { VStack(spacing: 14) { Toggle("Sound", isOn: $g.me.settings.sound); Toggle("Music", isOn: $g.me.settings.music); Toggle("Taps and rumbles", isOn: $g.me.settings.haptics); Toggle("Dad's running commentary", isOn: $g.me.settings.captions); Toggle(isOn: $g.me.settings.gentle) { VStack(alignment: .leading) { Text("Gentle mode"); Text("A calmer baby. Same jokes.").font(.text(14)).foregroundStyle(Ink.grey) } } }.font(.text(18, bold: true)).tint(Ink.green).padding(.top, 10) }.onChange(of: g.me.settings) { g.apply(); g.save() }
            Button("Change Dad, baby or pram") { g.go(.dress) }.buttonStyle(BigButton(fill: Ink.paper, ink: Ink.ink)); Button("Move house") { g.go(.homes) }.buttonStyle(BigButton(fill: Ink.paper, ink: Ink.ink)); Button("Credits and licences") { g.go(.credits) }.buttonStyle(BigButton(fill: Ink.paper, ink: Ink.ink))
            Card(hole: false) { Text("Privacy: everything stays on this phone. No account, no adverts, no tracking and no location. Pram Dad never goes online.").font(.text(16)).fixedSize(horizontal: false, vertical: true) }
            Button("Start all over again") { sure = true }.font(.text(16, bold: true)).foregroundStyle(Ink.red).frame(minHeight: 44).confirmationDialog("Every medal, badge and landmark will go.", isPresented: $sure, titleVisibility: .visible) { Button("Start again", role: .destructive) { g.me = Profile(); g.day = nil; g.save(); g.go(.title) } }
        } foot: { EmptyView() }
    }
}

struct Credits: View {
    @EnvironmentObject var g: Director
    private let list: [(String, String)] = [
        ("Made by", "Andrew Jude Rajanathan. Written, drawn, animated and scored in code with Claude Code."),
        ("The map of London", "Streets, buildings, steps, lifts, stations and playgrounds © OpenStreetMap contributors, Open Database Licence 1.0. openstreetmap.org/copyright. The shaped map files are offered under the same licence in the public code."),
        ("Building heights and trees", "Contains public sector information licensed under the Open Government Licence v3.0: Environment Agency and Greater London Authority."),
        ("Changing tables", "Toilet Map, Public Convenience Ltd, CC BY 4.0. Changed: only the area of the game is used. Details can be out of date, so please check before you set off."),
        ("City models and map tools", "Adapted from Boris Bikes, © altantutar and Terminum Labs, MIT licence. The idea of a game about daily London life was inspired by Boris Snatches by kreb."),
        ("Lettering", "Bowlby One, Cabin Condensed and Patrick Hand, SIL Open Font Licence 1.1."),
        ("Not real", "Cafes, train times, strangers and pigeons are made up. Pram Dad is not connected with Transport for London, any railway company or any place shown."),
        ("Not advice", "This is a joke with a map. For real help with a real baby, ask your health visitor, or see the NHS website."),
        ("MIT licence", "Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the \"Software\"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions: The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software. THE SOFTWARE IS PROVIDED \"AS IS\", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE."),
    ]
    var body: some View { Page(title: "Credits", back: { g.go(.settings) }) { ForEach(list, id: \.0) { q in Card(hole: false) { VStack(alignment: .leading, spacing: 5) { Text(q.0).font(.loud(17)); Text(q.1).font(.text(16)).fixedSize(horizontal: false, vertical: true) } } } } foot: { EmptyView() } }
}

struct Pick: View {
    @EnvironmentObject var g: Director
    private var spots: [(String, String)] { var s: [(String, String)] = []; for e in Story.episodes { for p in e.stops where !s.contains(where: { $0.0 == p.id }) { s.append((p.id, p.name)) } }; return s.sorted { $0.1.replacingOccurrences(of: "the ", with: "") < $1.1.replacingOccurrences(of: "the ", with: "") } }
    var body: some View { Page(title: "Wander London", note: "No bath time. No plan. Dad is nervous.", back: { g.go(.title) }) { LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())], spacing: 12) { ForEach(spots, id: \.0) { s in Button { if let p = Places.all.stops[s.0] { g.roam(Spot(p.sx, p.sz), face: Spot(p.x, p.z)) } } label: { VStack(alignment: .leading, spacing: 6) { Image(systemName: "mappin.and.ellipse").font(.system(size: 20)).foregroundStyle(Ink.red); Text(s.1.prefix(1).uppercased() + s.1.dropFirst()).font(.text(18, bold: true)).multilineTextAlignment(.leading) }.padding(14).frame(maxWidth: .infinity, minHeight: 88, alignment: .topLeading).background(RoundedRectangle(cornerRadius: 14).fill(Ink.paper)).overlay(RoundedRectangle(cornerRadius: 14).stroke(Ink.ink, lineWidth: 1.5)) }.buttonStyle(.plain) } } } foot: { EmptyView() } }
}
