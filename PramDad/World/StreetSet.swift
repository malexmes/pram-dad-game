import SceneKit

/// What the game adds to a street: the goal, the arrows on the pavement, the coffee cart and things worth pointing at.
final class StreetSet {
    private let root: SCNNode
    private var beacon: SCNNode?, arrows: [SCNNode] = [], sights: [(node: SCNNode, at: Spot, kind: Int)] = [], frame: Float = 0
    private(set) var cart: Spot?
    private var cartNode: SCNNode?, stall: SCNNode?
    var shop = false  // a corner shop at the end of the way
    var works = false  // builders have put steps across the way
    private var board: (node: SCNNode, at: Spot, past: Spot)?, met = false

    init(_ root: SCNNode) { self.root = root }

    func clear() {
        beacon?.removeFromParentNode()
        cartNode?.removeFromParentNode()
        stall?.removeFromParentNode()
        stall = nil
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
        if works {
            let k = Int(Double(way.count) * 0.74)
            if k > 2, k + 3 < way.count {
                let b = Props.works()
                put(b, way[k])
                b.simdEulerAngles.y = Float(atan2(way[k + 1].x - way[k].x, way[k + 1].z - way[k].z))
                board = (b, way[k], way[k + 2])
            }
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
        for (i, s) in sights.enumerated() { s.node.simdPosition.y = 0.12 + abs(sinf(frame * 0.05 + Float(i))) * 0.03 }
    }

    /// Things fade when they have been seen. This shows them very slightly faded, so that iOS has that ready as well.
    func ghost(_ on: Bool) { sights.forEach { $0.node.opacity = on ? 0.98 : 1 } }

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
