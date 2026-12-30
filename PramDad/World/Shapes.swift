import SceneKit
import UIKit

extension UIColor {
    convenience init(_ h: Int) {
        self.init(red: CGFloat(h >> 16 & 255) / 255, green: CGFloat(h >> 8 & 255) / 255, blue: CGFloat(h & 255) / 255, alpha: 1)
    }
}

extension SCNNode {
    @discardableResult func add(_ n: SCNNode...) -> SCNNode {
        n.forEach(addChildNode)
        return self
    }
}

/// Simple solids for rooms, carts and cars, in one kind of lit material.
enum Shape {
    private static var store: [String: SCNMaterial] = [:]

    static func paint(_ colour: Int, rough: Double = 0.75, metal: Double = 0) -> SCNMaterial {
        let key = "\(colour)-\(rough)-\(metal)"
        if let m = store[key] { return m }
        let m = Surface.plain()
        m.diffuse.contents = UIColor(colour)
        m.roughness.contents = NSNumber(value: rough)
        m.metalness.contents = NSNumber(value: metal)
        store[key] = m
        return m
    }

    static func box(_ s: SIMD3<Float>, _ c: Int, _ p: SIMD3<Float> = .zero, round: CGFloat = 0.02, rough: Double = 0.75)
        -> SCNNode
    {
        box(s, paint(c, rough: rough), p, round: round)
    }
    static func box(_ s: SIMD3<Float>, _ m: SCNMaterial, _ p: SIMD3<Float> = .zero, round: CGFloat = 0.02) -> SCNNode {
        let g = SCNBox(width: CGFloat(s.x), height: CGFloat(s.y), length: CGFloat(s.z), chamferRadius: round)
        g.chamferSegmentCount = 3
        return node(g, m, p)
    }
    static func ball(_ r: SIMD3<Float>, _ c: Int, _ p: SIMD3<Float> = .zero, rough: Double = 0.75) -> SCNNode {
        let g = SCNSphere(radius: 1)
        g.segmentCount = 18
        let n = node(g, paint(c, rough: rough), p)
        n.simdScale = r
        return n
    }
    static func rod(_ a: SIMD3<Float>, _ b: SIMD3<Float>, _ r: Float, _ c: Int, rough: Double = 0.4, metal: Double = 0) -> SCNNode
    {
        let d = b - a
        let l = simd_length(d)
        let g = SCNCapsule(capRadius: CGFloat(r), height: CGFloat(l + r * 2))
        g.radialSegmentCount = 12
        let n = node(g, paint(c, rough: rough, metal: metal), (a + b) / 2)
        if l > 0.0001 { n.simdOrientation = simd_quatf(from: [0, 1, 0], to: d / l) }
        return n
    }
    /// A disc on its side: a wheel, a cup, a stool.
    static func drum(_ r: CGFloat, _ h: CGFloat, _ c: Int, _ p: SIMD3<Float>, _ turn: SIMD3<Float> = .zero, rough: Double = 0.7)
        -> SCNNode
    {
        let g = SCNCylinder(radius: r, height: h)
        g.radialSegmentCount = 24
        let n = node(g, paint(c, rough: rough), p)
        n.simdEulerAngles = turn
        return n
    }
    /// Half a square, cut from corner to corner and lying flat, with its long side at the back.
    static func wedge(_ s: SIMD3<Float>, _ c: Int, _ p: SIMD3<Float>) -> SCNNode {
        let q = UIBezierPath()
        q.move(to: CGPoint(x: CGFloat(-s.x / 2), y: CGFloat(s.z / 2)))
        q.addLine(to: CGPoint(x: CGFloat(s.x / 2), y: CGFloat(s.z / 2)))
        q.addLine(to: CGPoint(x: 0, y: CGFloat(-s.z / 2)))
        q.close()
        let n = node(SCNShape(path: q, extrusionDepth: CGFloat(s.y)), paint(c), p)
        n.simdEulerAngles.x = -.pi / 2
        return n
    }
    /// A side view, given some thickness. Along z, with the front at +z.
    static func slab(_ points: [(CGFloat, CGFloat)], width: CGFloat, _ m: SCNMaterial, soft: CGFloat = 0.06) -> SCNNode {
        let p = UIBezierPath()
        for (i, q) in points.enumerated() {
            let at = CGPoint(x: q.0, y: q.1)
            if i == 0 { p.move(to: at) } else { p.addLine(to: at) }
        }
        p.close()
        let g = SCNShape(path: p, extrusionDepth: width)
        g.chamferRadius = soft
        let n = node(g, m, .zero)
        n.simdEulerAngles.y = -.pi / 2
        let r = SCNNode()
        r.addChildNode(n)
        return r
    }
    private static func node(_ g: SCNGeometry, _ m: SCNMaterial, _ p: SIMD3<Float>) -> SCNNode {
        g.firstMaterial = m
        let n = SCNNode(geometry: g)
        n.simdPosition = p
        return n
    }
}
