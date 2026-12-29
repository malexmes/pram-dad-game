import SceneKit
import SwiftUI

struct Set3D: UIViewRepresentable {  // a small set with Dad in it
    var cue = 0
    let make: () -> Stage
    final class Keep { var s: Stage? }
    func makeCoordinator() -> Keep { Keep() }
    func makeUIView(context c: Context) -> SCNView {
        let v = SCNView()
        let s = make()
        c.coordinator.s = s
        v.scene = s.scene
        v.pointOfView = s.camera
        v.antialiasingMode = .multisampling4X
        v.preferredFramesPerSecond = 60
        v.rendersContinuously = true
        v.isPlaying = true
        v.isUserInteractionEnabled = false
        v.isAccessibilityElement = false
        return v
    }
    func updateUIView(_ v: SCNView, context: Context) { context.coordinator.s?.cue(cue) }
    static func dismantleUIView(_ v: SCNView, coordinator c: Keep) {
        c.s?.stop()
        v.scene = nil
        c.s = nil
    }
}

struct City3D: UIViewRepresentable {
    let world: World
    func makeUIView(context: Context) -> SCNView {
        let v = SCNView()
        v.antialiasingMode = .multisampling2X
        v.preferredFramesPerSecond = 60
        v.rendersContinuously = true
        v.isUserInteractionEnabled = false
        return v
    }
    func updateUIView(_ v: SCNView, context: Context) {
        if v.scene !== world.scene {
            v.scene = world.scene
            v.pointOfView = world.chase.node
            v.isPlaying = true
            world.view = v
        }
    }
    static func dismantleUIView(_ v: SCNView, coordinator: ()) { v.scene = nil }
}
