import SwiftUI

struct Board: View {
    @EnvironmentObject var g: Director
    var body: some View {
        let d = g.day
        let home = g.goingHome
        let b = WayBack.of(d?.episode ?? 1, home: d?.home ?? "")
        let from = home ? b.to : (d?.home ?? "")
        Page(
            title: from, note: home ? "Home we go. You smell of milk and victory." : "Found the platform! Only asked four people."
        ) {
            if home {
                Card(tilt: 0.5, hole: false) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(b.line).font(.text(18, bold: true))
                        Text("\(b.from) to \(b.to)").font(.text(16))
                        Text(b.note).font(.biro(18)).foregroundStyle(Ink.biro)
                    }
                }
            }
            if !home, let d {
                Card(tilt: 0.4, hole: false) {
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Get off at").font(.text(17, bold: true))
                        Picker("Get off at", selection: Binding(get: { d.arrival }, set: { g.day?.arrival = $0 })) {
                            ForEach(Railway.arrivals.filter { $0 != d.home }, id: \.self) { a in
                                Text(a == Railway.arrival(d.story, from: d.home) ? "\(a) (nearest)" : a).tag(a)
                            }
                        }.tint(Ink.biro).fixedSize().padding(.leading, -10)
                    }
                }
            }
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text(d?.time ?? "").monospacedDigit()
                    Spacer()
                    Text("Simulated trains")
                }.font(.text(16, bold: true)).foregroundStyle(Color(hex: 0xffb547))
                ForEach(Array((d?.departures() ?? []).enumerated()), id: \.offset) { i, t in
                    Button {
                        g.board(t, home: home)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(home ? "to \(d?.home ?? "")" : "to \(d?.arrival ?? "")").font(.text(18, bold: true))
                                Text(
                                    t.roomy
                                        ? "12 carriages. Room for a pram and all its luggage."
                                        : "8 carriages. Everybody breathe in, please."
                                ).font(.text(15)).fixedSize(horizontal: false, vertical: true)
                                if t.late > 0 {
                                    Text("Running \(t.late) min late").font(.text(15, bold: true)).foregroundStyle(
                                        Color(hex: 0xff8a7a))
                                }
                            }.multilineTextAlignment(.leading)
                            Spacer()
                            Text("\(t.wait) min").font(.loud(20))
                        }.foregroundStyle(Color(hex: 0xffc56b)).padding(15).background(
                            RoundedRectangle(cornerRadius: 10).fill(.white.opacity(0.08)))
                    }.buttonStyle(.plain)
                }
            }.padding(16).background(RoundedRectangle(cornerRadius: 14).fill(Color(hex: 0x15191f))).overlay(
                RoundedRectangle(cornerRadius: 14).stroke(Color(hex: 0x4a525c), lineWidth: 5))
            Card(hole: false) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("From Dad's plan").font(.biro(20)).foregroundStyle(Ink.biro)
                    Text(
                        "Take the lift, stand well back from the edge and keep the brake on. The carriage with the wheelchair space has the most room. Train miles don't count towards the 10 km."
                    ).font(.text(16)).fixedSize(horizontal: false, vertical: true)
                }
            }
        } foot: {
            Text("Tap a train").font(.biro(20)).foregroundStyle(Ink.biro)
        }
    }
}

struct Train: View {
    @EnvironmentObject var g: Director
    let home: Bool
    @State private var ready = false
    var body: some View {
        ZStack {
            Set3D {
                Stage(
                    .train, look: g.me.look, episode: g.day?.episode ?? 1, stains: g.day?.stains ?? [],
                    mood: home ? .asleep : .amazed, tired: home ? 0.8 : 0.3)
            }.ignoresSafeArea()
            VStack {
                VStack(spacing: 2) {
                    Text(home ? "Next stop, home" : "Next stop, London").font(.loud(24))
                    Text(home ? "She's asleep. So is your arm." : "Two noses on the window. One of them's yours.").font(
                        .biro(19)
                    )
                    .foregroundStyle(Ink.biro)
                }.padding(16).frame(maxWidth: .infinity).background(RoundedRectangle(cornerRadius: 14).fill(Ink.paper)).padding(
                    .horizontal, 18
                ).padding(.top, 8)
                Spacer()
                Button(home ? "Home" : "This is us") { g.alight(home: home) }.buttonStyle(BigButton()).padding(.horizontal, 24)
                    .padding(.bottom, 18).opacity(ready ? 1 : 0).disabled(!ready)
            }
        }.task {
            try? await Task.sleep(for: .seconds(1.8))
            if !home { g.trainTrouble() }
            ready = true
        }
    }
}

/// The train is in. Dad is nearly at the doors. Missing it costs nine minutes and a little pride.
struct Platform: View {
    @EnvironmentObject var g: Director
    let home: Bool
    @State private var t = 0.0
    @State private var push = 0.0
    @State private var held = false
    @State private var cue = 0
    @State private var last: Date?
    private let arrives = 2.6, open = 5.5
    private var gone: Bool { cue % 2 == 1 }
    private var auto: Bool { g.bot != nil && !(g.day?.episode == 2 && g.day?.missed == 0) }
    private var line: String {
        gone
            ? "We'll get the next one."
            : t < arrives
                ? "Here it comes. Stand well back, brake on." : push > 0.6 ? "Nearly there" : "Doors open. Nice and steady."
    }
    var body: some View {
        TimelineView(.animation) { c in
            ZStack {
                Set3D(cue: cue) {
                    Stage(
                        .platform, look: g.me.look, episode: g.day?.episode ?? 1, stains: g.day?.stains ?? [], mood: .amazed,
                        tired: 0.3)
                }.ignoresSafeArea()
                VStack(spacing: 14) {
                    VStack(spacing: 8) {
                        Text(line).font(.loud(22))
                        Text(
                            gone
                                ? "There's another in nine minutes. That's one song, or one sock."
                                : "Brake off, both hands on. Hold to push her aboard."
                        ).font(
                            .biro(19)
                        )
                        .foregroundStyle(Ink.biro)
                        if !gone { Bar(value: t < arrives ? 1 : max(0, 1 - (t - arrives) / open), tint: Ink.red, height: 9) }
                    }.padding(16).frame(maxWidth: .infinity).background(RoundedRectangle(cornerRadius: 14).fill(Ink.paper))
                        .padding(.top, 8)
                    Spacer()
                    if gone {
                        Button("Wait for the next one") { again() }.buttonStyle(BigButton())
                    } else {
                        Bar(value: push, tint: Ink.green, height: 14)
                        Text(held ? "Pushing" : "Hold to push").font(.loud(22)).foregroundStyle(.white).frame(
                            maxWidth: .infinity, minHeight: 72
                        )
                        .background(RoundedRectangle(cornerRadius: 18).fill(t < arrives ? Ink.grey : held ? Ink.green : Ink.red))
                        .gesture(
                            DragGesture(minimumDistance: 0).onChanged { _ in held = true }.onEnded { _ in held = false }
                        ).accessibilityAddTraits(.isButton).accessibilityAction { g.caught(home: home) }
                    }
                }.padding(.horizontal, 20).padding(.bottom, 18)
            }.onChange(of: c.date) { _, d in step(d) }
        }
    }
    private func again() {
        g.tap()
        (t, push, held) = (0, 0, false)
        cue += 1
    }
    private func step(_ d: Date) {
        let dt = min(0.05, last.map { d.timeIntervalSince($0) } ?? 0)
        last = d
        t += dt
        if gone {
            if g.bot != nil && t > 3 { again() }
            return
        }
        guard t > arrives else { return }
        push = held || auto ? push + dt / 2.4 : max(0, push - dt * 0.3)
        if push >= 1 {
            g.caught(home: home)
        } else if t > arrives + open {
            t = 0
            cue += 1
            g.missed()
        }
    }
}
