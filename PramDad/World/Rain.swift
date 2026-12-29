import SceneKit
import UIKit

/// Rain that follows Dad about. It feels personal.
final class Rain {
    private let root: SCNNode
    private var node: SCNNode?

    init(_ root: SCNNode) { self.root = root }

    func set(_ on: Bool) {
        node?.removeFromParentNode()
        node = nil
        guard on else { return }
        let p = SCNParticleSystem()
        p.birthRate = 420
        p.particleLifeSpan = 0.8
        p.emitterShape = SCNBox(width: 14, height: 0.2, length: 14, chamferRadius: 0)
        p.birthLocation = .volume
        p.particleVelocity = 15
        p.emittingDirection = SCNVector3(0.06, -1, 0)
        p.particleSize = 0.006
        p.stretchFactor = 0.03
        p.particleColor = UIColor(white: 0.95, alpha: 0.6)
        p.isLightingEnabled = false
        let n = SCNNode()
        n.addParticleSystem(p)
        root.addChildNode(n)
        node = n
    }

    /// Falls from a couple of metres in front of the camera to well ahead of Dad.
    func follow(_ at: Spot, _ heading: Float) {
        // turned with the view, so that the nearest drop is always four metres off
        node?.simdPosition = [Float(at.x) + sinf(heading) * 11, 9, Float(at.z) + cosf(heading) * 11]
        node?.simdEulerAngles.y = heading
    }
}
