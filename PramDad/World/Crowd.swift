import SceneKit

/// Everybody else on the pavement. They keep out of the road, out of walls and out of Dad's way.
final class Crowd {
    private let root: SCNNode, city: City
    private var people: [Walker] = [], frame = 0

    init(_ root: SCNNode, _ city: City) {
        self.root = root
        self.city = city
    }

    func fill(_ count: Int, round at: Spot) {
        clear()
        for k in 0..<count {
            let w = Walker(k * 13 + 5)
            people.append(w)
            root.addChildNode(w.root)
            place(w, at, 0, near: true)
        }
    }

    /// Sends the people who are furthest away home.
    func thin(_ count: Int, round at: Spot) {
        guard people.count > count else { return }
        let me = SIMD2(Float(at.x), Float(at.z))
        people.sort { simd_distance($0.at, me) < simd_distance($1.at, me) }
        people.dropFirst(count).forEach { $0.root.removeFromParentNode() }
        people = Array(people.prefix(count))
    }

    func clear() {
        people.forEach { $0.root.removeFromParentNode() }
        people = []
    }

    /// The person nearest to Dad stops and turns to him.
    func nearest(to at: Spot) -> Walker? {
        let me = SIMD2(Float(at.x), Float(at.z))
        return people.min { simd_distance($0.at, me) < simd_distance($1.at, me) }
    }

    /// Returns true when Dad has just walked into somebody.
    func tick(_ dt: Float, me at: Spot, heading: Float, speed: Float, eye: SIMD3<Float>) -> Bool {
        frame += 1
        let me = SIMD2(Float(at.x), Float(at.z))
        var bumped = false
        for (i, w) in people.enumerated() {
            let away = w.at - me
            let distance = simd_length(away)
            if distance > 58 {
                if (frame + i) % 8 == 0 { place(w, at, heading) }
                continue
            }
            w.far = distance > 24
            w.stop = max(0, w.stop - dt)
            stroll(w, i, dt)
            if distance < 1.25 && distance > 0.01 {
                w.at += away / distance * (1.25 - distance)
                w.way = atan2f(away.x, away.y)
                if speed > 1.5 {
                    w.stop = 1.2
                    bumped = true
                }
            }
            // nobody stands in front of the camera
            w.root.isHidden = simd_distance(w.at, SIMD2(eye.x, eye.z)) < 1.7
            w.tick(dt)
        }
        return bumped
    }

    /// Somebody just in front, so this is no moment to run.
    func close(ahead at: Spot, _ heading: Float) -> Bool {
        let me = SIMD2(Float(at.x), Float(at.z))
        let f = SIMD2(sinf(heading), cosf(heading))
        return people.contains {
            let d = $0.at - me
            let z = simd_dot(d, f)
            return z > 0 && z < 4 && abs(d.x * f.y - d.y * f.x) < 1.1
        }
    }

    private func stroll(_ w: Walker, _ i: Int, _ dt: Float) {
        guard w.stop <= 0 else { return }
        if (frame + i * 3) % 40 == 0 { w.turn = Float.random(in: -0.5...0.5) }
        w.way += w.turn * dt
        let ahead = SIMD2(sinf(w.way), cosf(w.way))
        let next = w.at + ahead * w.pace * dt
        if (frame + i) % 3 == 0 {
            let wall = city.walls.slide(spot(next + ahead * 0.8), radius: 0.4).1
            if wall || ((frame + i) % 24 == 0 && city.inRoad(spot(next + ahead * 1.2))) { w.way += 1.9 }
        }
        w.at = next
    }

    private func spot(_ p: SIMD2<Float>) -> Spot { Spot(Double(p.x), Double(p.y)) }

    private func place(_ w: Walker, _ at: Spot, _ heading: Float, near: Bool = false) {
        for _ in 0..<14 {
            let a = Float.random(in: near ? 0...6.28 : heading - 1.0...heading + 1.0)
            let r = Float.random(in: near ? 7...46 : 34...52)
            let p = Spot(at.x + Double(sinf(a) * r), at.z + Double(cosf(a) * r))
            guard !city.walls.slide(p, radius: 0.9).1, !city.inRoad(p), !city.wet(p) else { continue }
            w.at = [Float(p.x), Float(p.z)]
            w.way = Float.random(in: 0...6.28)
            w.stop = Int.random(in: 0..<6) == 0 ? 8 : 0
            w.root.simdPosition.y = 0.12
            return
        }
        w.at = [Float(at.x) + 200, Float(at.z)]
    }
}
