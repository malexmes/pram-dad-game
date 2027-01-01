import SceneKit
import SwiftUI

struct Set3D: UIViewRepresentable {  // a small set with Dad in it
    var cue = 0
    let make: () -> Stage
    /// Holds the set, and a small sign that shows until its first picture is ready.
    final class Keep: NSObject, SCNSceneRendererDelegate {
        var s: Stage?
        weak var sign: UILabel?
        private var began = false, seen = false
        /// iOS is making the first picture. That can take a while, and whoever touches the set has to wait for it.
        private(set) var busy = false
        func renderer(_ r: SCNSceneRenderer, updateAtTime time: TimeInterval) {
            guard !began else { return }
            began = true
            DispatchQueue.main.async { [weak self] in self?.busy = true }
        }
        func renderer(_ r: SCNSceneRenderer, didRenderScene scene: SCNScene, atTime time: TimeInterval) {
            guard !seen else { return }
            seen = true
            DispatchQueue.main.async { [weak self] in
                self?.busy = false
                self?.sign?.removeFromSuperview()
                self?.s?.run()
            }
        }
    }
    func makeCoordinator() -> Keep { Keep() }
    func makeUIView(context c: Context) -> SCNView {
        let v = SCNView()
        let s = make()
        c.coordinator.s = s
        v.scene = s.scene
        v.pointOfView = s.camera
        Comfort.shared.check(0)
        v.antialiasingMode = Comfort.shared.ease.level == 0 ? .multisampling4X : .multisampling2X
        v.sharpen()
        v.preferredFramesPerSecond = Comfort.shared.ease.frames
        v.rendersContinuously = true
        v.isPlaying = true
        v.isUserInteractionEnabled = false
        v.isAccessibilityElement = false
        v.delegate = c.coordinator
        let sign = UILabel()
        sign.text = "One moment. She was wearing two shoes."
        sign.textColor = UIColor(Ink.biro)
        sign.font = UIFont(name: "PatrickHand-Regular", size: 21) ?? .systemFont(ofSize: 19)
        sign.textAlignment = .center
        sign.frame = v.bounds
        sign.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        v.addSubview(sign)
        c.coordinator.sign = sign
        return v
    }
    func updateUIView(_ v: SCNView, context: Context) { context.coordinator.s?.cue(cue) }
    static func dismantleUIView(_ v: SCNView, coordinator c: Keep) {
        c.s?.stop()
        v.letGoLater(c)
    }
}

struct City3D: UIViewRepresentable {
    let world: World
    /// Counts the pictures that are drawn. Called on SceneKit's own thread, and nothing else touches its numbers.
    final class Count: NSObject, SCNSceneRendererDelegate {
        private var n = 0, since = 0.0
        func renderer(_ r: SCNSceneRenderer, didRenderScene s: SCNScene, atTime time: TimeInterval) {
            n += 1
            let gone = time - since
            guard gone >= 2 else { return }
            let rate = Double(n) / gone
            (n, since) = (0, time)
            // after a pause or a loading page the first count means nothing
            if gone < 4 { DispatchQueue.main.async { Comfort.shared.drew(rate) } }
        }
    }
    func makeCoordinator() -> Count { Count() }
    func makeUIView(context: Context) -> SCNView {
        let v = SCNView()
        v.antialiasingMode = .multisampling2X
        v.sharpen()
        v.preferredFramesPerSecond = Comfort.shared.ease.frames
        v.rendersContinuously = true
        v.isUserInteractionEnabled = false
        v.delegate = context.coordinator
        return v
    }
    func updateUIView(_ v: SCNView, context: Context) {
        if v.scene !== world.scene {
            v.scene = world.scene
            v.pointOfView = world.chase.node
            v.isPlaying = true
            world.view = v
            v.sharpen()
        }
    }
    static func dismantleUIView(_ v: SCNView, coordinator: Count) { v.letGoLater() }
}

extension SCNView {
    /// Draws no more dots than the phone can manage comfortably. Said twice, because joining a window puts the number back.
    func sharpen() {
        let set = { [weak self] in
            guard let self else { return }
            self.contentScaleFactor = min(self.window?.screen.scale ?? UIScreen.main.scale, Comfort.shared.ease.sharp)
        }
        set()
        DispatchQueue.main.async(execute: set)
    }
    /// Keeps the last picture until the next screen is up, so that there is no blank moment between the two.
    func letGoLater(_ c: Set3D.Keep? = nil, tries: Int = 40) {
        rendersContinuously = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
            if tries > 0, c?.busy == true { return self.letGoLater(c, tries: tries - 1) }
            self.scene = nil
            c?.s = nil
        }
    }
}
