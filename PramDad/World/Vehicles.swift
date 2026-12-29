import SceneKit

/// Ordinary traffic. Every shape is our own and copies no make, no model and no operator's colours.
enum Vehicles {
    private static let paints = [0x35506b, 0xd8d5cc, 0x2f3338, 0x6d2f33, 0x5f7268, 0x9a9fa3, 0x7d6a52]
    private static var kept: [Int: SCNNode] = [:]

    static func car() -> SCNNode {
        let c = paints.randomElement() ?? 0x2f3338
        if let k = kept[c] { return k.clone() }
        let n = build(c)
        kept[c] = n
        return n.clone()
    }

    private static func build(_ colour: Int) -> SCNNode {
        let n = SCNNode()
        let body = Shape.paint(colour, rough: 0.28, metal: 0.25)
        let glass = Shape.paint(0x161c20, rough: 0.08)
        let side: [(CGFloat, CGFloat)] = [
            (-2.08, 0.34), (2.04, 0.34), (2.12, 0.56), (2.02, 0.80), (1.10, 0.98), (-1.75, 1.02), (-2.12, 0.92), (-2.16, 0.52)
        ]
        let cabin: [(CGFloat, CGFloat)] = [(-1.80, 0.98), (1.12, 0.96), (0.42, 1.44), (-1.10, 1.47), (-1.62, 1.30)]
        let roof: [(CGFloat, CGFloat)] = [(0.42, 1.43), (0.36, 1.49), (-1.10, 1.52), (-1.58, 1.34), (-1.10, 1.45)]
        n.add(
            Shape.slab(side, width: 1.74, body), Shape.slab(cabin, width: 1.52, glass),
            Shape.slab(roof, width: 1.44, body, soft: 0.02))
        for z in [Float(-1.30), 1.30] { for x in [Float(-0.80), 0.80] { wheel(n, x, z, 0.32) } }
        for x in [Float(-0.62), 0.62] {
            n.add(
                Shape.box([0.34, 0.12, 0.06], 0xf4f2ea, [x, 0.72, 2.07], round: 0.03, rough: 0.1),
                Shape.box([0.30, 0.13, 0.06], 0x8a1f1c, [x, 0.80, -2.13], round: 0.03, rough: 0.2))
        }
        return finish(n)
    }

    /// Two floors and lots of windows, in a green that belongs to nobody.
    static func bus() -> SCNNode {
        if let k = kept[-1] { return k.clone() }
        let n = SCNNode()
        let green = Shape.paint(0x2f5a50, rough: 0.35)
        let cream = Shape.paint(0xe9e0c8, rough: 0.4)
        let glass = Shape.paint(0x161c20, rough: 0.08)
        n.add(
            Shape.box([2.5, 3.9, 9.4], green, [0, 2.25, 0], round: 0.22),
            Shape.box([2.54, 0.22, 9.3], cream, [0, 2.30, 0], round: 0.05),
            Shape.box([2.54, 0.86, 8.7], glass, [0, 1.62, 0], round: 0.06),
            Shape.box([2.54, 0.86, 8.9], glass, [0, 3.20, 0], round: 0.06),
            Shape.box([2.2, 1.0, 9.46], glass, [0, 1.70, 0], round: 0.06),
            Shape.box([2.2, 0.86, 9.46], glass, [0, 3.20, 0], round: 0.06))
        for z in stride(from: Float(-3.6), through: 3.6, by: 1.2) {
            n.add(
                Shape.box([2.56, 0.88, 0.08], green, [0, 1.62, z], round: 0),
                Shape.box([2.56, 0.88, 0.08], green, [0, 3.20, z], round: 0))
        }
        for z in [Float(-2.7), 2.9] { for x in [Float(-1.12), 1.12] { wheel(n, x, z, 0.47) } }
        let done = finish(n)
        kept[-1] = done
        return done.clone()
    }

    private static func wheel(_ n: SCNNode, _ x: Float, _ z: Float, _ r: CGFloat) {
        n.add(
            Shape.drum(r, 0.22, 0x17191b, [x, Float(r), z], [0, 0, .pi / 2], rough: 0.9),
            Shape.drum(r * 0.6, 0.24, 0xb4b8ba, [x, Float(r), z], [0, 0, .pi / 2], rough: 0.35))
    }

    private static func finish(_ n: SCNNode) -> SCNNode {
        let f = n.flattenedClone()
        f.castsShadow = true
        return f
    }
}
