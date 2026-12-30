import SceneKit
import UIKit

/// What the game adds to a street: the goal, the arrows on the pavement, the coffee cart and things worth pointing at.
final class StreetSet {
    private let root: SCNNode
    private var beacon: SCNNode?, arrows: [SCNNode] = [], sights: [(node: SCNNode, at: Spot, kind: Int)] = [], frame: Float = 0
    private(set) var cart: Spot?
    private var cartNode: SCNNode?, stall: SCNNode?
    var shop = false  // a corner shop at the end of the way
    private var board: (node: SCNNode, at: Spot, past: Spot)?, met = false

    init(_ root: SCNNode) { self.root = root }

    func clear() {
        beacon?.removeFromParentNode()
        cartNode?.removeFromParentNode()
        stall?.removeFromParentNode()
        stall = nil
        steam = []
        pot?.removeFromParentNode()
        pot = nil
        board?.node.removeFromParentNode()
        (board, met) = (nil, false)
        sights.forEach { $0.node.removeFromParentNode() }
        arrows.forEach { $0.removeFromParentNode() }
        (beacon, cartNode, cart, sights, arrows) = (nil, nil, nil, [], [])
    }

    func dress(_ trail: Trail, from at: Spot, walls: Walls) {
        let glow = Props.beacon(0xffc931)
        glow.simdPosition = [Float(trail.goal.x), 0.12, Float(trail.goal.z)]
        root.addChildNode(glow)
        beacon = glow
        arrows = (0..<7).map { _ in Props.arrow() }
        arrows.forEach(root.addChildNode)
        let way = trail.ahead(at, points: 200)
        guard way.count > 20 else { return }
        let (p, face) = beside(way, 0.42, 3.4, 1.5, walls)
        let n = Props.cart()
        put(n, p)
        n.simdEulerAngles.y = face
        (cart, cartNode) = (p, n)
        if shop {
            let (q, turn) = beside(way, 0.985, 3.6, 1.6, walls)
            let s = Props.shop()
            put(s, q)
            s.simdEulerAngles.y = turn
            stall = s
        }
        for (i, q) in [0.14, 0.27, 0.55, 0.68, 0.80, 0.90].enumerated() {
            let (g, turn) = beside(way, q, i % 2 == 0 ? 3.2 : -3.2, 0.6, walls)
            let kind = (i + abs(Int(trail.goal.z))) % 4
            let node = Props.sight(kind)
            put(node, g)
            node.simdEulerAngles.y = turn
            sights.append((node, g, kind))
        }
    }

    private var pot: SCNNode?, steam: [SCNNode] = []
    /// The top of the giant teapot, over the trees beyond the goal, with flags on strings all the way to it.
    func crown(_ goal: Spot, from at: Spot) {
        let n = SCNNode()
        let red = 0xd9483b
        let cream = 0xf7ead0
        n.add(
            Shape.ball([4.6, 4.2, 4.6], red, [0, 5.6, 0]), Shape.drum(2.5, 0.35, cream, [0, 9.5, 0]),
            Shape.ball([2.3, 1.0, 2.3], red, [0, 9.7, 0]), Shape.ball([0.6, 0.6, 0.6], 0xffc931, [0, 11.0, 0]),
            Shape.rod([3.4, 5.4, 0], [5.4, 9.2, 0], 0.62, red), Shape.rod([-4.0, 7.4, 0], [-6.2, 6.6, 0], 0.36, cream),
            Shape.rod([-6.2, 6.6, 0], [-5.9, 4.2, 0], 0.36, cream), Shape.rod([-5.9, 4.2, 0], [-4.0, 3.6, 0], 0.36, cream))
        let d = max(1, goal.far(at))
        let (x, z) = ((goal.x - at.x) / d, (goal.z - at.z) / d)
        n.simdPosition = [Float(goal.x + x * 34), 0, Float(goal.z + z * 34)]
        n.simdEulerAngles.y = Float(atan2(-x, -z))
        let puff = SCNMaterial()
        puff.lightingModel = .constant
        puff.diffuse.contents = UIColor.white
        puff.writesToDepthBuffer = false
        steam = (0..<9).map { _ in
            let g = SCNSphere(radius: 0.8)
            g.segmentCount = 12
            g.firstMaterial = puff
            let s = SCNNode(geometry: g)
            s.castsShadow = false
            n.addChildNode(s)
            return s
        }
        let flags = [0xd9483b, 0xffc931, 0x9cc9e8, 0xf0a7bd, 0x9fd6b8, cream]
        for k in 0..<4 {  // strings of flags across the way
            let far = Float(6 + k * 11)
            for side in [Float(-3.6), 3.6] {
                n.addChildNode(Shape.rod([side, 0, 26 + far], [side, 3.7, 26 + far], 0.05, cream))
            }
            for i in 0..<9 {
                let u = Float(i) / 8
                let y = 3.62 - sinf(u * .pi) * 0.42
                n.addChildNode(
                    Shape.box([0.42, 0.44, 0.02], flags[(i + k) % 6], [-3.4 + 6.8 * u, y - 0.2, 26 + far], round: 0.01))
            }
        }
        n.castsShadow = false
        root.addChildNode(n)
        pot = n
    }

    /// A place at the side of the way, and the turn that faces it.
    private func beside(_ way: [Spot], _ part: Double, _ side: Double, _ room: Double, _ walls: Walls) -> (Spot, Float) {
        let k = min(way.count - 2, Int(Double(way.count) * part))
        let a = way[k]
        let b = way[k + 1]
        let l = max(0.1, a.far(b))
        let p = walls.slide(Spot(a.x - (b.z - a.z) / l * side, a.z + (b.x - a.x) / l * side), radius: room).0
        return (p, Float(atan2(a.x - p.x, a.z - p.z)))
    }

    private func put(_ n: SCNNode, _ p: Spot) {
        n.simdPosition = [Float(p.x), 0.12, Float(p.z)]
        root.addChildNode(n)
    }

    func tick(_ dt: Float) {
        frame += dt * 60
        beacon?.simdEulerAngles.y += dt
        for (i, s) in steam.enumerated() {  // up out of the spout, getting bigger and thinner
            let u = (frame * 0.0042 + Float(i) / Float(steam.count)).truncatingRemainder(dividingBy: 1)
            s.simdPosition = [5.6 + u * 1.6 + sinf(u * 7 + Float(i)) * 0.25, 9.5 + u * 6.5, 0]
            s.simdScale = SIMD3(repeating: 0.5 + u * 1.5)
            s.opacity = CGFloat(min(1, u * 5) * (1 - u)) * 0.75
        }
        for (i, s) in sights.enumerated() { s.node.simdPosition.y = 0.12 + abs(sinf(frame * 0.05 + Float(i))) * 0.03 }
    }

    /// Things fade when they have been seen. This shows them very slightly faded, so that iOS has that ready as well.
    func ghost(_ on: Bool) { sights.forEach { $0.node.opacity = on ? 0.98 : 1 } }

    /// Steps over a hole in the pavement, about three quarters of the way along: on a straight piece, clear of the walls and the cars.
    func build(_ trail: Trail, from at: Spot, walls: Walls, pavement: (Spot) -> Bool) {
        let way = trail.ahead(at, points: 200)
        guard way.count > 14 else { return }
        let mid = Int(Double(way.count) * 0.74)
        let order = (5..<(way.count - 4)).sorted { abs($0 - mid) < abs($1 - mid) }
        for room in [1.35, 0.7] {
            for k in order {
                let (a, b, c) = (way[k - 1], way[k], way[k + 2])
                let turn = atan2(b.x - a.x, b.z - a.z) - atan2(c.x - b.x, c.z - b.z)
                guard cos(turn) > 0.92, pavement(a), pavement(b), pavement(way[k + 1]), pavement(c),
                    !walls.slide(b, radius: room).1
                else { continue }
                let n = Props.works()
                put(n, b)
                n.simdEulerAngles.y = Float(atan2(c.x - b.x, c.z - b.z))
                board = (n, b, c)
                return
            }
        }
    }

    /// True once, when Dad comes up to the builders' steps.
    func atWorks(_ at: Spot) -> Bool {
        guard let b = board, !met, b.at.far(at) < 3 else { return false }
        met = true
        return true
    }
    /// The far side of the steps, once they have been met.
    func over() -> Spot? { met ? board?.past : nil }

    /// Takes away a sight that has been seen, and says what kind it was.
    func spotted(_ at: Spot) -> Int? {
        guard let i = sights.firstIndex(where: { $0.at.far(at) < 3.4 }) else { return nil }
        let sight = sights.remove(at: i)
        let n = sight.node
        let up = SCNAction.moveBy(x: 0, y: 1.6, z: 0, duration: 0.6)
        n.runAction(.sequence([.group([up, .fadeOut(duration: 0.6)]), .removeFromParentNode()]))
        return sight.kind
    }

    /// Lays the arrows along the next few metres of the way.
    func point(_ way: [Spot]) {
        for (i, a) in arrows.enumerated() {
            a.isHidden = i == 0 || i + 1 >= way.count
            guard !a.isHidden else { continue }
            let p = way[i]
            let q = way[i + 1]
            a.simdPosition = [Float(p.x), 0.17, Float(p.z)]
            a.simdEulerAngles.y = Float(atan2(q.x - p.x, q.z - p.z))
            a.opacity = CGFloat(0.95 - Float(i) * 0.11)
        }
    }
    var ahead: Int { arrows.count + 1 }
}
