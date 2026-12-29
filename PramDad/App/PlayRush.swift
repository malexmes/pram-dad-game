import SwiftUI

/// The three little games that belong to All at Once.
extension Play {
    // MARK: the work call

    struct Burst {
        let from: Double, to: Double, loud: Bool, text: String
    }
    /// Noise and questions take turns, with a breath between them.
    static func line(easy: Bool, call: Int) -> [Burst] {
        let c = Rush.calls[call % Rush.calls.count]
        var all: [Burst] = []
        var t = 2.0
        var (n, q) = (0, 0)
        for loud in [true, false, true, true, false, true, false] {
            let long = loud ? 1.15 : 1.0
            all.append(
                Burst(
                    from: t, to: t + long, loud: loud,
                    text: loud ? c.noises[n % c.noises.count] : c.questions[q % c.questions.count]))
            if loud { n += 1 } else { q += 1 }
            t += long + (easy ? 0.75 : 0.55)
        }
        return all
    }
    var burst: Burst? { Play.line(easy: easy, call: which).first { t >= $0.from && t < $0.to } }
    func call(_ dt: Double) {
        guard let b = burst else { return }
        if auto { held = b.loud }
        heard += dt
        if held == b.loud { good += dt }
        // the baby is heard on the call only once a burst, however long the thumb is late
        let k = Int(b.from * 10)
        if held != b.loud && t - b.from > 0.45 && step != k {
            step = k
            glow = 1
            Buzz.tap()
            flash = b.loud ? Rush.overheard[(which + k) % Rush.overheard.count] : Rush.muted[(which + k) % Rush.muted.count]
        }
    }

    // MARK: four plates

    func spinPlates(_ dt: Double) {
        let hurry = 1 + 0.5 * t / length
        for i in level.indices {
            level[i] += dt * [0.20, 0.26, 0.17, 0.22][i] * (easy ? 0.68 : 1) * hurry
            if level[i] >= 1 {
                level[i] = 0.35
                wrong += 1
                glow = 1
                flash =
                    ["Cover next!", "Fresh dummy from the bag.", "She sent a heart. Lovely.", "\"One more thing, again.\""][i]
                Buzz.bad()
            }
        }
        if auto, let i = level.indices.max(by: { level[$0] < level[$1] }), level[i] > 0.72 { spin(i) }
    }
    func spin(_ i: Int) {
        guard !over, level[i] > 0.18 else { return }
        level[i] = 0
        tries += 1
        Sound.shared.play(.pop, 0.6)
        Buzz.tap()
    }

    // MARK: the shopping

    func pickNext() {
        guard let r = rush else { return end() }
        if let g = r.shelf.first(where: { q in
            !picked.contains(q) && (r.list.contains(q) || (q.treat && !picked.contains { $0.treat }))
        }) {
            pick(g)
        } else {
            end()
        }
    }
    func pick(_ g: Goods) {
        guard !over else { return }
        if let i = picked.firstIndex(of: g) {
            picked.remove(at: i)
            Sound.shared.play(.tap)
            return
        }
        picked.append(g)
        Sound.shared.play(.pop)
        Buzz.tap()
        flash = g.name + (g.treat ? ". For you. She insisted." : picked.count == 2 ? ". The baby is helping." : ".")
        if picked.count == 4 { end() }
    }
}

struct MuteBoard: View {
    @ObservedObject var p: Play
    let look: Look, older: Bool
    var body: some View {
        let b = p.burst
        ZStack {
            Color(hex: p.held ? 0x5c6672 : 0xcfe6e4)
            VStack(spacing: 8) {
                HStack(spacing: 12) {
                    BabyFace(mood: b?.loud == true ? .crying : .calm, look: look, older: older).frame(width: 74)
                    Text(b?.text ?? "...").font(b?.loud == true ? .loud(24) : .biro(24)).foregroundStyle(
                        b == nil ? Ink.grey : b?.loud == true ? Ink.red : Ink.green
                    ).lineLimit(2).minimumScaleFactor(0.6).padding(.horizontal, 14).frame(maxWidth: .infinity, minHeight: 66)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Ink.paper))
                }
                Canvas { c, s in strip(c, s) }.frame(height: 54).background(RoundedRectangle(cornerRadius: 10).fill(Ink.paper))
                    .accessibilityHidden(true)
                Label(p.held ? "Muted" : "Hold to mute", systemImage: p.held ? "mic.slash.fill" : "mic.fill").font(
                    .text(22, bold: true)
                ).foregroundStyle(.white).frame(maxWidth: .infinity, minHeight: 66).background(
                    RoundedRectangle(cornerRadius: 16).fill(p.held ? Ink.red : Ink.green))
            }.padding(12)
        }.contentShape(Rectangle()).gesture(
            DragGesture(minimumDistance: 0).onChanged { _ in p.held = true }.onEnded { _ in p.held = false })
    }
    /// What is coming down the line. Red is noise, green is somebody asking.
    private func strip(_ c: GraphicsContext, _ s: CGSize) {
        let now = s.width * 0.16
        let scale = s.width / 5
        for b in Play.line(easy: p.easy, call: p.which) {
            let x = now + (b.from - p.t) * scale
            let w = (b.to - b.from) * scale
            guard x + w > 0, x < s.width else { continue }
            let tint = b.loud ? Ink.red : Ink.green
            for k in 0..<Int(w / 7) {
                let h = b.loud ? 14 + 26 * abs(sin(Double(k) * 1.9 + b.from)) : 11 + 5 * sin(Double(k) * 0.9)
                let bar = CGRect(x: x + Double(k) * 7, y: (s.height - h) / 2, width: 4, height: h)
                c.fill(Path(roundedRect: bar, cornerRadius: 2), with: .color(tint))
            }
        }
        c.fill(Path(CGRect(x: now - 1.5, y: 0, width: 3, height: s.height)), with: .color(Ink.ink))
    }
}

struct PlatesBoard: View {
    @ObservedObject var p: Play
    var body: some View {
        VStack(spacing: 8) {
            ForEach(0..<2, id: \.self) { row in
                HStack(spacing: 8) { ForEach(0..<2, id: \.self) { col in plate(row * 2 + col) } }
            }
        }
    }
    private func plate(_ i: Int) -> some View {
        let v = p.level[i]
        let q = Rush.plates[i]
        let hot = v > 0.68
        return Button {
            p.spin(i)
        } label: {
            ZStack(alignment: .bottom) {
                Color(hex: [0xcfe0ec, 0xf3d9d4, 0xf6dfe6, 0xdde3d0][i])
                GeometryReader { g in
                    VStack(spacing: 0) {
                        Spacer(minLength: 0)
                        (hot ? Ink.red.opacity(0.75) : Ink.yellow).frame(height: g.size.height * min(1, v))
                    }
                }
                VStack(spacing: 3) {
                    Image(systemName: q.symbol).font(.system(size: 30)).rotationEffect(.degrees(hot ? sin(p.t * 30) * 9 : 0))
                    Text(q.name).font(.text(19, bold: true))
                    Text(hot ? q.late : "Fine").font(.biro(17))
                }.foregroundStyle(Ink.ink).frame(maxWidth: .infinity, maxHeight: .infinity)
            }.clipShape(RoundedRectangle(cornerRadius: 14)).overlay(
                RoundedRectangle(cornerRadius: 14).stroke(Ink.ink, lineWidth: hot ? 4 : 2))
        }.buttonStyle(.plain).accessibilityLabel("\(q.name), \(hot ? q.late : "fine")")
    }
}

struct BasketBoard: View {
    @ObservedObject var p: Play
    var body: some View {
        let shelf = p.rush?.shelf ?? []
        ZStack {
            Color(hex: 0xe9dcc4)
            VStack(spacing: 6) {
                if p.easy, let r = p.rush {
                    Text(r.list.map(\.name).joined(separator: ", ") + ", something nice").font(.biro(17)).foregroundStyle(
                        Ink.biro
                    )
                    .lineLimit(1).minimumScaleFactor(0.6)
                }
                ForEach(0..<3, id: \.self) { row in
                    HStack(spacing: 6) {
                        ForEach(shelf.dropFirst(row * 3).prefix(3)) { g in item(g) }
                    }
                }
            }.padding(8)
        }
    }
    private func item(_ g: Goods) -> some View {
        let on = p.picked.contains(g)
        return Button {
            p.pick(g)
        } label: {
            VStack(spacing: 4) {
                Image(systemName: g.symbol).font(.system(size: 25)).frame(height: 30)
                Text(g.name).font(.text(15, bold: true)).lineLimit(1).minimumScaleFactor(0.7)
            }.foregroundStyle(Ink.ink).frame(maxWidth: .infinity, maxHeight: .infinity).background(
                RoundedRectangle(cornerRadius: 11).fill(on ? Ink.yellow : Ink.paper)
            ).overlay(RoundedRectangle(cornerRadius: 11).stroke(Ink.ink, lineWidth: on ? 3.5 : 1.5))
        }.buttonStyle(.plain).accessibilityAddTraits(on ? .isSelected : [])
    }
}
