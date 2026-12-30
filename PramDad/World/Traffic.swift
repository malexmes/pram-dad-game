import SceneKit

/// Cars and buses, as scenery. They keep left, keep their distance and always stop for a pram.
final class Traffic {
    private struct Car {
        let node: SCNNode, long: Float, top: Float
        var street: Street, s: Float = 0, forward = true, v: Float = 5, fresh = true
        var spot: SIMD2<Float> { SIMD2(node.simdPosition.x, node.simdPosition.z) }
        var way: SIMD2<Float> { SIMD2(sinf(node.simdEulerAngles.y), cosf(node.simdEulerAngles.y)) }
    }
    private let root: SCNNode, city: City
    private var cars: [Car] = [], frame = 0
    private var leant: Float = 0  // seconds that the pram has been up against a car
    var most = 9

    init(_ root: SCNNode, _ city: City) {
        self.root = root
        self.city = city
    }

    func clear() {
        cars.forEach { $0.node.removeFromParentNode() }
        cars = []
    }

    func tick(_ dt: Float, me at: Spot, crossing: Bool, eye: SIMD3<Float>) {
        frame += 1
        let me = SIMD2(Float(at.x), Float(at.z))
        if cars.count < most && frame % 24 == 0 { send(near: me) }
        for i in cars.indices.reversed() where !drive(i, dt, me, crossing) {
            cars[i].node.removeFromParentNode()
            cars.remove(at: i)
        }
        // a car between the camera and Dad steps out of the picture
        for c in cars {
            let p = c.node.simdPosition
            c.node.isHidden = simd_distance(SIMD2(p.x, p.z), SIMD2(eye.x, eye.z)) < c.long / 2 + 1.1
        }
    }

    /// Where the pram goes when cars are about: round them, never through them.
    func round(_ at: Spot, _ go: SIMD2<Float>, _ dt: Float) -> Spot {
        var p = SIMD2(Float(at.x), Float(at.z))
        var touched: Int?
        for (i, c) in cars.enumerated() where GiveWay.room(p, c.spot, c.way, long: c.long) < 0 {
            p = GiveWay.round(p, go, c.spot, c.way, long: c.long)
            touched = i
        }
        guard let i = touched else {
            leant = max(0, leant - dt)
            return at
        }
        leant += dt
        if leant > 9 {  // wedged between a car and a wall. The car goes, so that nobody is ever stuck
            leant = 0
            cars[i].node.removeFromParentNode()
            cars.remove(at: i)
        }
        return Spot(Double(p.x), Double(p.y))
    }

    /// Whether a place is inside a car.
    func holds(_ p: Spot) -> Bool {
        let p = SIMD2(Float(p.x), Float(p.z))
        return cars.contains { GiveWay.room(p, $0.spot, $0.way, long: $0.long) < -0.75 }
    }

    private func send(near me: SIMD2<Float>) {
        let near = city.streets.filter { s in
            guard s.points.count > 1, s.width >= 5.5 else { return false }
            let d = simd_distance(s.points[0], me)
            return d > 45 && d < 150
        }
        guard let street = near.randomElement() else { return }
        let bus = street.width > 6.5 && cars.filter { $0.long > 8 }.count < 2
        let node = bus ? Vehicles.bus() : Vehicles.car()
        root.addChildNode(node)
        cars.append(Car(node: node, long: bus ? 9.4 : 4.3, top: bus ? 6 : 7.5, street: street))
    }

    /// Moves one car on. False when it has left the picture.
    private func drive(_ i: Int, _ dt: Float, _ me: SIMD2<Float>, _ crossing: Bool) -> Bool {
        var c = cars[i]
        let (point, way, total) = place(c)
        let side = SIMD2(way.y, -way.x)
        let q = point + side * (c.street.one ? 0 : min(2.4, c.street.width / 4))
        var want = c.top
        if GiveWay.stops(q, way, long: c.long, for: me, crossing: crossing) { want = 0 }
        for (j, o) in cars.enumerated() where j != i {
            let p = SIMD2(o.node.simdPosition.x, o.node.simdPosition.z)
            if blocked(from: q, way, to: p, room: (c.long + o.long) / 2 + 3, wide: 1.8) { want = 0 }
        }
        // never a wheel nearer to a pram that is already close
        let gap = GiveWay.room(me, q, way, long: c.long)
        if !c.fresh && gap < 0.3 && gap < GiveWay.room(me, c.spot, c.way, long: c.long) {
            cars[i].v = 0
            return true
        }
        c.v += (want - c.v) * min(1, dt * (want < c.v ? 4 : 1))
        c.s += c.v * dt
        turn(&c, to: atan2f(way.x, way.y), dt)
        c.node.simdPosition = [q.x, 0, q.y]
        if c.s >= total && !next(&c) { return false }
        cars[i] = c
        return simd_distance(q, me) < 190
    }

    private func blocked(from q: SIMD2<Float>, _ way: SIMD2<Float>, to p: SIMD2<Float>, room: Float, wide: Float) -> Bool {
        let d = p - q
        let ahead = simd_dot(d, way)
        return ahead > 0 && ahead < room && abs(simd_dot(d, SIMD2(way.y, -way.x))) < wide
    }

    private func place(_ c: Car) -> (SIMD2<Float>, SIMD2<Float>, Float) {
        let p = c.street.points
        var total: Float = 0
        for k in 1..<p.count { total += simd_distance(p[k], p[k - 1]) }
        var s = c.forward ? c.s : total - c.s
        for k in 1..<p.count {
            let l = simd_distance(p[k], p[k - 1])
            if s <= l || k == p.count - 1 {
                let d = (p[k] - p[k - 1]) / max(0.01, l)
                return (p[k - 1] + d * min(l, max(0, s)), c.forward ? d : -d, total)
            }
            s -= l
        }
        return (p[0], [0, 1], total)
    }

    private func turn(_ c: inout Car, to yaw: Float, _ dt: Float) {
        guard !c.fresh else {
            c.fresh = false
            c.node.simdEulerAngles.y = yaw
            return
        }
        var t = (yaw - c.node.simdEulerAngles.y).truncatingRemainder(dividingBy: 2 * .pi)
        if t > .pi { t -= 2 * .pi } else if t < -.pi { t += 2 * .pi }
        c.node.simdEulerAngles.y += t * min(1, dt * 5)
    }

    private func next(_ c: inout Car) -> Bool {
        let end = c.forward ? c.street.b : c.street.a
        let now = c.street
        let on = city.streets.filter { s in
            s.points.count > 1 && (s.a == end || (s.b == end && !s.one)) && !(s.a == now.a && s.b == now.b)
        }
        guard let s = on.randomElement() else { return false }
        c.forward = s.a == end
        c.street = s
        c.s = 0
        return true
    }
}
