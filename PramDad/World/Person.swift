import SceneKit
import UIKit

/// Somebody with a body: faces +z, stands at the origin, and moves between movements without a jump.
final class Person {
    let root = SCNNode(), body: Body
    private let flip = SCNNode(), bones: [SCNNode], shape: SCNNode
    private var now = "", was = "", fade: Float = 1, u: Float = 0, v: Float = 0
    var headSize: Float = 1
    var gaze: Float = 0  // how far round the head is turned
    /// Goes with the head: +y is the top of it and -z is the face. For hats, and for bottles.
    let crown = SCNNode()
    /// Movements that go by the ground covered, so that no foot slides.
    private static let walks: Set = [
        "walk", "run", "tired", "toddle", "dash", "lift", "stroll", "jog", "climb", "hold", "crawl", "carried"
    ]
    private(set) var dyes: [SIMD3<Float>]
    init?(_ id: String, dyes: [SIMD3<Float>], part: Body.Part = .whole, start: String, stains: [(Int, Int)] = []) {
        guard let b = Body.get(id), b.clips[start] != nil else { return nil }
        body = b
        self.dyes = dyes
        bones = (0..<Body.bones).map { _ in SCNNode() }
        shape = b.node(part, bones, b.painted(dyes, stains: stains))
        flip.simdEulerAngles.y = .pi
        bones.forEach(flip.addChildNode)
        flip.addChildNode(shape)
        flip.addChildNode(crown)
        root.addChildNode(flip)
        now = start
        u = Float.random(in: 0..<1)
        pose()
    }
    func repaint(_ stains: [(Int, Int)]) { shape.geometry?.firstMaterial?.diffuse.contents = body.painted(dyes, stains: stains) }
    /// Takes over from somebody else in the middle of a movement, so that a new face does not start it again.
    func follow(_ p: Person) {
        guard body.clips[p.now] != nil else { return }
        (now, u, fade) = (p.now, p.u, 1)
        if p.fade < 1, body.clips[p.was] != nil { (was, v, fade) = (p.was, p.v, p.fade) }
        pose()
    }
    func play(_ name: String) {
        guard name != now, body.clips[name] != nil else { return }
        was = now
        v = u
        now = name
        fade = 0
        if Person.walks.contains(name)
            && Person.walks.contains(was)
        {
            return
        }
        u = 0
    }
    /// `ground` is how far they have gone, for a walk; everything else runs by the clock.
    func tick(_ dt: Float, ground: Float = 0) {
        func on(_ n: String, _ x: Float) -> Float {
            guard let c = body.clips[n] else { return x }
            let y = x + (Person.walks.contains(n) ? ground : dt) / c.length
            return y - floorf(y)
        }
        u = on(now, u)
        if fade < 1 {
            v = on(was, v)
            fade = min(1, fade + dt * 4.5)
        }
        pose()
    }
    private func pose() {
        guard let a = body.clips[now] else { return }
        let b = fade < 1 ? body.clips[was] : nil
        let k = fade * fade * (3 - 2 * fade)
        func at(_ c: Body.Clip, _ x: Float, _ i: Int) -> simd_float4x4 {
            let f = x * Float(c.frames)
            let p = Int(f) % c.frames
            let q = (p + 1) % c.frames
            let t = f - floorf(f)
            return c.m[p * Body.bones + i] * (1 - t) + c.m[q * Body.bones + i] * t
        }
        var m = at(a, u, Body.head)
        if let b { m = at(b, v, Body.head) * (1 - k) + m * k }
        let p = m * SIMD4(body.neck, 1)
        var h = matrix_identity_float4x4
        let turned = headSize != 1 || gaze != 0
        if turned {
            let s = headSize
            let up = simd_normalize(SIMD3(m.columns.1.x, m.columns.1.y, m.columns.1.z))
            h = simd_float4x4(simd_quatf(angle: gaze, axis: up))
            (h.columns.0, h.columns.1, h.columns.2) = (h.columns.0 * s, h.columns.1 * s, h.columns.2 * s)
            let q = h * SIMD4(p.x, p.y, p.z, 0)
            h.columns.3 = SIMD4(p.x - q.x, p.y - q.y, p.z - q.z, 1)
        }
        crown.simdTransform = simd_float4x4(m.columns.0, m.columns.1, m.columns.2, SIMD4(p.x, p.y, p.z, 1))
        for i in 0..<Body.bones {
            var m = at(a, u, i)
            if let b { m = at(b, v, i) * (1 - k) + m * k }
            if turned && (i == Body.head || i > 25) { m = h * m }
            bones[i].simdTransform = m
        }
    }
}
