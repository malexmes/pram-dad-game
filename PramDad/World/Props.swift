import SceneKit
import UIKit

/// Things the game puts in a street.
enum Props {
    /// The coffee cart: timber, a striped roof and somebody pleased to see you. It has no name, on purpose.
    static func cart() -> SCNNode {
        let n = SCNNode()
        let wood = Shape.paint(0x8a5f3c, rough: 0.6)
        let cream = Shape.paint(0xf1e8d6, rough: 0.6)
        n.add(
            Shape.box([1.8, 0.86, 0.86], 0x2f5a50, [0, 0.74, 0], round: 0.03, rough: 0.5),
            Shape.box([1.9, 0.06, 1.0], wood, [0, 1.19, 0]),
            Shape.box([0.62, 0.40, 0.44], Shape.paint(0xc9ced1, rough: 0.2, metal: 0.8), [-0.45, 1.42, -0.1], round: 0.05),
            Shape.box([0.5, 0.36, 0.03], 0x22282b, [0.45, 0.76, 0.445], round: 0.01))
        for x in [Float(0.18), 0.30, 0.42] { n.addChildNode(Shape.drum(0.038, 0.11, 0xf4efe6, [x, 1.275, 0.18])) }
        for x in [Float(-0.72), 0.72] {
            n.add(
                Shape.drum(0.27, 0.07, 0x1d2022, [x, 0.28, 0.46], [.pi / 2, 0, 0]),
                Shape.drum(0.27, 0.07, 0x1d2022, [x, 0.28, -0.46], [.pi / 2, 0, 0]))
        }
        for x in [Float(-0.86), 0.86] { n.addChildNode(Shape.rod([x, 1.2, -0.42], [x, 2.24, -0.42], 0.024, 0x5e4028)) }
        for k in 0..<9 {
            let strip = Shape.box(
                [0.225, 0.03, 1.45], k % 2 == 0 ? Shape.paint(0xa8402f) : cream, [Float(k - 4) * 0.225, 2.24, 0.12], round: 0.01)
            strip.simdEulerAngles.x = 0.10
            n.addChildNode(strip)
        }
        let barista = Walker(23, close: true)
        barista.root.simdPosition = [0.1, 0, -0.95]
        barista.person?.play("hello")
        let r = SCNNode()
        r.add(n.flattenedClone(), barista.root)
        return r
    }

    /// The corner shop: crates of fruit under a green awning. It has no name either.
    static func shop() -> SCNNode {
        let n = SCNNode()
        let wood = Shape.paint(0xa57a4c, rough: 0.8)
        n.add(
            Shape.box([3.0, 2.5, 0.12], 0x3c4a45, [0, 1.25, -0.62], rough: 0.6),
            Shape.box([1.5, 1.1, 0.04], Shape.paint(0xe9d9a8, rough: 0.3), [0.55, 1.62, -0.54]),
            Shape.box([0.8, 2.0, 0.05], 0x7c2f28, [-0.95, 1.0, -0.54], rough: 0.5),
            Shape.ball([0.035, 0.035, 0.035], 0xd8b050, [-0.68, 1.0, -0.49], rough: 0.2))
        for k in 0..<10 {
            let strip = Shape.box(
                [0.31, 0.03, 1.2], Shape.paint(k % 2 == 0 ? 0x2f6b52 : 0xf1e8d6, rough: 0.8),
                [(Float(k) - 4.5) * 0.31, 2.5, -0.06])
            strip.simdEulerAngles.x = 0.24
            n.addChildNode(strip)
        }
        for (i, c) in [0xd9722b, 0xb8302a, 0xe0b52f, 0x6f9a3a].enumerated() {
            let x = Float(i) * 0.46 - 0.05
            let crate = Shape.box([0.42, 0.2, 0.5], wood, [x, 0.62, 0.05])
            crate.simdEulerAngles.x = 0.28
            n.add(crate, Shape.box([0.36, 0.5, 0.3], wood, [x, 0.26, -0.1]))
            for q in 0..<12 {
                let at: SIMD3<Float> = [
                    x - 0.14 + Float(q % 4) * 0.093, 0.77 - Float(q / 4) * 0.045, -0.10 + Float(q / 4) * 0.15
                ]
                n.addChildNode(Shape.ball([0.052, 0.05, 0.052], c, at, rough: 0.5))
            }
        }
        let keeper = Walker(17, close: true)
        keeper.root.simdPosition = [-0.62, 0, 0.12]
        keeper.person?.play("hello")
        let r = SCNNode()
        r.add(n.flattenedClone(), keeper.root)
        return r
    }

    /// Two chevrons' worth of advice, painted on the pavement.
    /// Two wooden steps up and two down, over a hole in the pavement, with a rail on each side. Nobody's name on it.
    static func works() -> SCNNode {
        let n = SCNNode()
        let wood = Shape.paint(0xb98d5a, rough: 0.9)
        for (z, y) in [(Float(-0.95), Float(0.09)), (-0.6, 0.18), (0.6, 0.18), (0.95, 0.09)] {
            n.addChildNode(Shape.box([2.3, y * 2, 0.36], wood, [0, y - 0.02, z], round: 0.012))
            n.addChildNode(
                Shape.box([2.3, 0.012, 0.05], 0xf2cf3a, [0, y * 2 - 0.016, z + (z < 0 ? -0.15 : 0.15)], round: 0.004))
        }
        n.addChildNode(Shape.box([2.3, 0.44, 0.9], wood, [0, 0.2, 0], round: 0.012))
        for x in [Float(-1.3), 1.3] {
            for z in [Float(-1.1), 1.1] { n.addChildNode(Shape.rod([x, 0, z], [x, 1.05, z], 0.03, 0x8b9196, rough: 0.5)) }
            for i in 0..<6 {
                let z = Float(i) * 0.4 - 1.0
                n.addChildNode(Shape.box([0.03, 0.16, 0.4], i % 2 == 0 ? 0xf08a24 : 0xf7f4ec, [x, 0.95, z], round: 0.004))
            }
        }
        return n
    }

    static func arrow() -> SCNNode {
        let p = UIBezierPath()
        p.move(to: CGPoint(x: -0.34, y: -0.18))
        for (x, y) in [(0.0, 0.16), (0.34, -0.18), (0.34, 0.04), (0, 0.38), (-0.34, 0.04)] { p.addLine(to: CGPoint(x: x, y: y)) }
        p.close()
        let s = SCNShape(path: p, extrusionDepth: 0.01)
        let n = SCNNode(geometry: s)
        let r = SCNNode()
        s.firstMaterial = glow(0xffc931, 0.92)
        n.simdEulerAngles.x = .pi / 2
        n.castsShadow = false
        r.addChildNode(n)
        return r
    }

    /// A soft column of light over the place to be.
    static func beacon(_ c: Int) -> SCNNode {
        let r = SCNNode()
        let column = SCNCylinder(radius: 1.2, height: 14)
        let ring = SCNTorus(ringRadius: 1.3, pipeRadius: 0.06)
        column.firstMaterial = glow(c, 0.16)
        ring.firstMaterial = glow(c, 0.9)
        let a = SCNNode(geometry: column)
        let b = SCNNode(geometry: ring)
        a.simdPosition.y = 7
        b.simdPosition.y = 0.06
        a.castsShadow = false
        b.castsShadow = false
        r.add(a, b)
        return r
    }

    private static func glow(_ c: Int, _ alpha: CGFloat) -> SCNMaterial {
        let m = SCNMaterial()
        m.lightingModel = .constant
        m.diffuse.contents = UIColor(c)
        m.transparency = alpha
        m.writesToDepthBuffer = alpha > 0.5
        m.isDoubleSided = true
        return m
    }

    /// Something worth pointing at.
    static func sight(_ k: Int) -> SCNNode {
        let r = SCNNode()
        switch k % 4 {
        case 0:
            for q in 0..<4 {
                guard let bird = TileReader.model("pigeon", Surface.plain()) else { break }
                let a = Float(q) * 1.7
                bird.simdPosition = [cosf(a) * 0.45, 0, sinf(a) * 0.45]
                bird.simdEulerAngles.y = a * 2
                r.addChildNode(bird)
            }
        case 1: if let dog = TileReader.model("corgi", Surface.plain()) { r.addChildNode(dog) }
        case 2:
            for (q, c) in [0xb8402f, 0xe0a83a, 0x4f8f88].enumerated() {
                let a = Float(q) * 2.1
                let at = SIMD3<Float>(cosf(a) * 0.2, 1.75 + Float(q) * 0.12, sinf(a) * 0.2)
                r.add(
                    Shape.ball([0.17, 0.21, 0.17], c, at, rough: 0.2), Shape.rod([0, 0.2, 0], at - [0, 0.2, 0], 0.004, 0xf4f1ea))
            }
            r.addChildNode(Shape.box([0.16, 0.2, 0.16], 0x6a5a48, [0, 0.1, 0]))
        default:
            let friend = Walker(41, close: true)
            friend.person?.play("hello")
            r.addChildNode(friend.root)
        }
        return r
    }
}
