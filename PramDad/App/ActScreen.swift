import SceneKit
import SwiftUI

/// A stop with a scene of its own. One thumb, and never more than four buttons that matter.
struct ActScreen: View {
    @EnvironmentObject var g: Director
    @ObservedObject var p: ActPlay
    var body: some View {
        ZStack {
            if let s = p.scene {
                Act3D(scene: s, play: p).ignoresSafeArea()
                if p.seen && g.sheet == nil {
                    if p.last { ending(s) } else { stage(s) }
                }
            }
            if !p.seen { Loading(line: p.line, title: p.last ? "Home time" : p.title) }
        }
    }

    // MARK: the last scene of a day
    private func ending(_ s: ActScene) -> some View {
        VStack {
            Spacer()
            Text(p.glass.hint).font(.biro(27)).multilineTextAlignment(.center).padding(.horizontal, 20).padding(.vertical, 14)
                .frame(maxWidth: .infinity).background(RoundedRectangle(cornerRadius: 18).fill(Ink.paper.opacity(0.95)))
                .padding(.horizontal, 18).padding(.bottom, 44)
        }.background(Keys(press: { if $0 == .go { s.skip() } })).contentShape(Rectangle()).onTapGesture { s.skip() }
            .accessibilityElement(children: .combine).accessibilityHint(
                "Tap to go on")
    }

    // MARK: something to do
    private func stage(_ s: ActScene) -> some View {
        let k = p.glass
        return ZStack {
            GeometryReader { box in
                Color.clear.contentShape(Rectangle()).gesture(
                    DragGesture(minimumDistance: 0).onChanged { v in
                        s.hand.down = true
                        s.hand.x = min(1, max(0, Double(v.location.x / max(1, box.size.width)) * 1.16 - 0.08))
                        if k.slide { p.x = s.hand.x }
                    }.onEnded { _ in s.hand.down = false })
            }.ignoresSafeArea()
            if g.sheet == nil { keys(s) }
            if k.lens { Lens(still: k.still, note: k.note) }
            GeometryReader { box in
                ForEach(k.spots.indices, id: \.self) { i in
                    let o = box.frame(in: .global).origin
                    Button {
                        s.tap(i)
                    } label: {
                        let on = k.asking?.contains(i) ?? true
                        Circle().fill(Ink.yellow.opacity(k.asking == nil ? 0.35 : 0.01)).overlay(
                            Circle().stroke(on ? Ink.yellow : .clear, lineWidth: 5)
                        ).frame(width: 66, height: 66)
                    }.buttonStyle(.plain).position(x: k.spots[i].x - o.x, y: k.spots[i].y - o.y).accessibilityLabel(
                        "Piece \(i + 1)")
                }
            }.ignoresSafeArea()
            VStack(spacing: 10) {
                top(k)
                if let b = g.bubble { Speech(b: b) }
                Spacer(minLength: 0)
                if let n = k.note, !k.lens { Text(n).font(.biro(24)).padding(12).background(Capsule().fill(Ink.yellow)) }
                foot(s, k)
            }.padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 18).animation(.spring(duration: 0.3), value: g.bubble)
            if k.white { Color.white.ignoresSafeArea().allowsHitTesting(false) }
        }
    }
    /// Left and right slide, space holds or presses, and numbers choose.
    private func keys(_ s: ActScene) -> some View {
        Keys(
            press: { key in
                let k = p.glass
                switch key {
                case .pause: g.sheet = .pause
                case .go: if !k.slide, k.hold == nil, max(k.buttons.count, k.spots.count) == 1 { s.tap(0) }
                case .number(let i): if i < max(k.buttons.count, k.spots.count) { s.tap(i) }
                default: break
                }
            }, held: { s.hand.down = $0.contains(.go) },
            tick: { k, dt in
                guard p.glass.slide else { return }
                s.hand.x = min(1, max(0, s.hand.x + ((k.contains(.right) ? 1 : 0) - (k.contains(.left) ? 1 : 0)) * dt * 1.1))
                p.x = s.hand.x
            }
        ).accessibilityHidden(true)
    }
    private func top(_ k: ActPlay.Glass) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Button {
                g.sheet = .pause
            } label: {
                Image(systemName: "pause.fill").font(.system(size: 19))
            }.buttonStyle(Round()).accessibilityLabel("Pause")
            VStack(spacing: 7) {
                // while somebody is talking, what they say has the room
                if g.bubble == nil || k.lens || k.meter == nil {
                    Text(k.hint).font(.text(18, bold: true)).multilineTextAlignment(.center).fixedSize(
                        horizontal: false, vertical: true)
                }
                if let m = k.meter { Bar(value: m, tint: Ink.green, height: 10) }
            }.padding(.horizontal, 14).padding(.vertical, 9).frame(maxWidth: .infinity, minHeight: 52).background(
                RoundedRectangle(cornerRadius: 14).fill(Ink.paper)
            ).overlay(RoundedRectangle(cornerRadius: 14).stroke(Ink.ink, lineWidth: 2.5)).allowsHitTesting(false)
            SoundButton()
        }
    }
    @ViewBuilder private func foot(_ s: ActScene, _ k: ActPlay.Glass) -> some View {
        if k.slide {
            GeometryReader { b in
                ZStack(alignment: .leading) {
                    Capsule().fill(Ink.paper.opacity(0.8)).overlay(Capsule().stroke(Ink.ink, lineWidth: 2.5)).frame(height: 30)
                    Image(systemName: "arrow.left.and.right").font(.system(size: 21, weight: .black)).foregroundStyle(.white)
                        .frame(
                            width: 58, height: 58
                        ).background(Circle().fill(Ink.red)).overlay(Circle().stroke(Ink.ink, lineWidth: 2.5)).offset(
                            x: (b.size.width - 58) * p.x)
                }.frame(maxHeight: .infinity)
            }.frame(height: 60).allowsHitTesting(false)
        } else if let h = k.hold {
            Text(h).font(.text(22, bold: true)).foregroundStyle(.white).frame(
                maxWidth: .infinity, minHeight: 60
            )
            .background(RoundedRectangle(cornerRadius: 16).fill(Ink.green)).overlay(
                RoundedRectangle(cornerRadius: 16).stroke(Ink.ink, lineWidth: 2.5)
            ).allowsHitTesting(false)
        } else if k.buttons.count == 1 {
            Button(k.buttons[0]) { s.tap(0) }.buttonStyle(BigButton())
        } else if !k.buttons.isEmpty {
            LazyVGrid(
                columns: [GridItem](
                    repeating: GridItem(.flexible(), spacing: 10), count: k.buttons.count % 2 == 0 && k.buttons.count < 6 ? 2 : 3),
                spacing: 10
            ) {
                ForEach(k.buttons.indices, id: \.self) { i in
                    let used = k.buttons[i].isEmpty
                    Button {
                        s.tap(i)
                    } label: {
                        Text(used ? "No" : k.buttons[i]).font(.text(18, bold: true)).multilineTextAlignment(.center)
                            .minimumScaleFactor(0.8)
                            .padding(.horizontal, 6).frame(maxWidth: .infinity, minHeight: 62).background(
                                RoundedRectangle(cornerRadius: 14).fill(used ? Ink.sand : i == 5 ? Ink.yellow : Ink.paper)
                            ).overlay(RoundedRectangle(cornerRadius: 14).stroke(Ink.ink, lineWidth: 2.5))
                    }.buttonStyle(.plain).disabled(used).opacity(used ? 0.45 : 1)
                }
            }
        }
    }
}

/// Somebody is talking.
struct Speech: View {
    let b: Bubble
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(b.who).font(.text(13, bold: true)).foregroundStyle(b.who == "Dad" ? Ink.green : Ink.red)
            Text(b.text).font(.biro(22)).fixedSize(horizontal: false, vertical: true)
        }.padding(.horizontal, 15).padding(.vertical, 9).frame(maxWidth: 372, alignment: .leading).background(
            RoundedRectangle(cornerRadius: 14).fill(Ink.paper.opacity(0.96))
        ).transition(.scale(scale: 0.9).combined(with: .opacity)).allowsHitTesting(false)
    }
}

/// Looking through a phone, and then at what it took.
private struct Lens: View {
    let still: Bool, note: String?
    var body: some View {
        GeometryReader { b in
            let w = b.size.width - 34
            let h = min(b.size.height * 0.62, w * 1.36)
            let mid = b.size.height * 0.52
            if still {
                ZStack {
                    Rectangle().stroke(Ink.paper, lineWidth: 16).frame(width: w, height: h).shadow(radius: 9)
                    Text(note ?? "").font(.biro(24)).foregroundStyle(Ink.ink).multilineTextAlignment(.center).fixedSize(
                        horizontal: false, vertical: true
                    ).padding(.horizontal, 16).padding(.vertical, 12).frame(width: w + 16).background(Ink.paper).offset(
                        y: h / 2 + 18)
                }.position(x: b.size.width / 2, y: mid)
            } else {
                ForEach(0..<4, id: \.self) { i in corner(i, w, h, b.size.width / 2, mid) }
            }
        }.ignoresSafeArea().allowsHitTesting(false)
    }
    private func corner(_ i: Int, _ w: CGFloat, _ h: CGFloat, _ x: CGFloat, _ y: CGFloat) -> some View {
        let turn = [0.0, 90, 180, 270][i]
        let side: CGFloat = i == 0 || i == 3 ? -1 : 1
        let up: CGFloat = i < 2 ? -1 : 1
        let line = StrokeStyle(lineWidth: 5, lineCap: .round)
        let bracket = Path { q in
            q.move(to: CGPoint(x: 0, y: 34))
            q.addLine(to: .zero)
            q.addLine(to: CGPoint(x: 34, y: 0))
        }
        return bracket.stroke(Color.white, style: line).frame(width: 34, height: 34).rotationEffect(.degrees(turn)).shadow(
            color: .black.opacity(0.4), radius: 2
        ).position(x: x + side * (w / 2 - 17), y: y + up * (h / 2 - 17))
    }
}
private struct Act3D: UIViewRepresentable {
    let scene: ActScene, play: ActPlay
    /// Nothing moves until the first picture is up, as in the other sets.
    final class Keep: NSObject, SCNSceneRendererDelegate {
        var scene: ActScene?
        weak var play: ActPlay?
        private var seen = false
        func renderer(_ r: SCNSceneRenderer, didRenderScene s: SCNScene, atTime time: TimeInterval) {
            guard !seen else { return }
            seen = true
            DispatchQueue.main.async { [weak self] in
                self?.scene?.run()
                self?.play?.seen = true
            }
        }
    }
    func makeCoordinator() -> Keep { Keep() }
    func makeUIView(context c: Context) -> SCNView {
        let v = SCNView()
        c.coordinator.scene = scene
        c.coordinator.play = play
        play.view = v
        Comfort.shared.check(0)
        v.antialiasingMode = Comfort.shared.ease.level == 0 ? .multisampling4X : .multisampling2X
        v.sharpen()
        v.preferredFramesPerSecond = Comfort.shared.ease.frames
        v.rendersContinuously = true
        v.isUserInteractionEnabled = false
        v.isAccessibilityElement = false
        v.delegate = c.coordinator
        v.scene = scene.scene
        v.pointOfView = scene.camera
        v.isPlaying = true
        return v
    }
    func updateUIView(_ v: SCNView, context: Context) {}
    static func dismantleUIView(_ v: SCNView, coordinator c: Keep) {
        c.scene?.stop()
        c.scene = nil
        v.letGoLater()
    }
}
