import SceneKit
import SwiftUI

/// The playground: one thumb walks, and one big button helps.
struct GreenScreen: View {
    @EnvironmentObject var g: Director
    @ObservedObject var p: GreenPlay
    var body: some View {
        ZStack {
            if let s = p.scene {
                Green3D(scene: s) { p.seen = true }.ignoresSafeArea()
                if g.sheet == nil && p.seen {
                    VStack(spacing: 0) {
                        Color.clear.frame(height: 200).allowsHitTesting(false)
                        Stick(world: s)
                    }
                    WalkKeys(
                        world: s,
                        go: {
                            guard p.label != nil else { return }
                            s.help()
                            p.label = nil
                        }
                    ) { g.sheet = .pause }
                    hud(s)
                }
            }
            if !p.seen { opening }
        }
    }
    private func hud(_ s: GreenScene) -> some View {
        VStack(spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                Button {
                    g.sheet = .pause
                } label: {
                    Image(systemName: "pause.fill").font(.system(size: 19))
                }.buttonStyle(Round()).accessibilityLabel("Pause")
                Spacer(minLength: 0)
                VStack(spacing: 5) {
                    Text("Teapot Green").font(.loud(17)).lineLimit(1).fixedSize()
                    HStack(spacing: 5) {
                        ForEach(0..<Green.turns.count, id: \.self) { i in
                            Circle().fill(i < p.done ? Ink.green : i == p.done ? Ink.yellow : Ink.ink.opacity(0.14)).frame(
                                width: 12, height: 12
                            ).overlay(Circle().stroke(Ink.ink, lineWidth: i == p.done ? 2 : 0))
                        }
                    }
                }.padding(.horizontal, 14).padding(.vertical, 8).background(RoundedRectangle(cornerRadius: 14).fill(Ink.paper))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Ink.ink, lineWidth: 2.5)).accessibilityElement()
                    .accessibilityLabel("\(p.done) of \(Green.turns.count) done")
                Spacer(minLength: 0)
                SoundButton()
            }
            Text(p.metres > 2 ? "\(p.hint), \(p.metres) m" : p.hint).font(.text(16, bold: true)).padding(.horizontal, 13).padding(
                .vertical, 5
            ).background(Capsule().fill(Ink.yellow)).overlay(Capsule().stroke(Ink.ink, lineWidth: 2))
            if let b = g.bubble {
                VStack(alignment: .leading, spacing: 0) {
                    Text(b.who).font(.text(13, bold: true)).foregroundStyle(b.who == "Dad" ? Ink.green : Ink.red)
                    Text(b.text).font(.biro(21)).fixedSize(horizontal: false, vertical: true)
                }.padding(.horizontal, 15).padding(.vertical, 9).frame(maxWidth: 300, alignment: .leading).background(
                    RoundedRectangle(cornerRadius: 14).fill(Ink.paper.opacity(0.96))
                ).transition(.scale(scale: 0.9).combined(with: .opacity))
            }
            Spacer()
            if let l = p.label {
                Button {
                    s.help()
                    p.label = nil
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "hand.raised.fill").font(.system(size: 26))
                        Text(l).font(.text(23, bold: true)).multilineTextAlignment(.leading)
                    }.frame(maxWidth: .infinity, minHeight: 48)
                }.buttonStyle(BigButton(fill: Ink.green)).transition(.scale(scale: 0.9).combined(with: .opacity))
            } else {
                RunButton(world: s, tiny: true).padding(.trailing, 8).padding(.bottom, 40).frame(
                    maxWidth: .infinity, alignment: .trailing)
            }
        }.padding(.horizontal, 16).padding(.top, 6).padding(.bottom, 18).animation(.spring(duration: 0.3), value: g.bubble)
            .animation(.spring(duration: 0.3), value: p.label)
    }
    private var opening: some View {
        ZStack {
            Ink.sand.ignoresSafeArea()
            VStack(spacing: 14) {
                Image(systemName: "figure.and.child.holdinghands").font(.system(size: 54)).foregroundStyle(Ink.green)
                Text("Teapot Green").font(.loud(25))
                Text("It isn't on any map. You've checked. You've laminated one anyway.").font(.biro(21)).foregroundStyle(
                    Ink.biro
                )
                .multilineTextAlignment(.center)
                Text("She runs ahead. Stay close, and help when the button comes up. The gate's shut.").font(.text(17))
                    .multilineTextAlignment(.center)
            }.padding(34)
        }
    }
}

struct Green3D: UIViewRepresentable {
    let scene: GreenScene, ready: () -> Void
    /// Nothing moves until the first picture is up, as in the small sets.
    final class Keep: NSObject, SCNSceneRendererDelegate {
        var scene: GreenScene?, ready: () -> Void = {}
        private var seen = false
        func renderer(_ r: SCNSceneRenderer, didRenderScene s: SCNScene, atTime time: TimeInterval) {
            guard !seen else { return }
            seen = true
            DispatchQueue.main.async { [weak self] in
                self?.scene?.run()
                self?.ready()
            }
        }
    }
    func makeCoordinator() -> Keep { Keep() }
    func makeUIView(context c: Context) -> SCNView {
        let v = SCNView()
        c.coordinator.scene = scene
        c.coordinator.ready = ready
        v.antialiasingMode = Comfort.shared.ease.level == 0 ? .multisampling4X : .multisampling2X
        v.sharpen()
        v.preferredFramesPerSecond = Comfort.shared.ease.frames
        v.rendersContinuously = true
        v.isUserInteractionEnabled = false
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
