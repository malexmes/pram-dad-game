import SceneKit
import UIKit

/// Somebody with a body: faces +z, stands at the origin, and moves between movements without a jump.
final class Person {
    let root = SCNNode(), body: Body
    private let flip = SCNNode(), bones: [SCNNode], shape: SCNNode
    private var now = "", was = "", fade: Float = 1, u: Float = 0, v: Float = 0
    var headSize: Float = 1
    /// Movements that go by the ground covered, so that no foot slides.
    private static let walks: Set = [
        "walk", "run", "tired", "toddle", "dash", "lift", "stroll", "jog", "climb", "hold"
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
        root.addChildNode(flip)
        now = start
        u = Float.random(in: 0..<1)
        pose()
    }
    func repaint(_ stains: [(Int, Int)]) { shape.geometry?.firstMaterial?.diffuse.contents = body.painted(dyes, stains: stains) }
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
        var h = matrix_identity_float4x4
        if headSize != 1 {
            var m = at(a, u, Body.head)
            if let b { m = at(b, v, Body.head) * (1 - k) + m * k }
            let p = m * SIMD4(body.neck, 1)
            let s = headSize
            h = simd_float4x4(
                SIMD4(s, 0, 0, 0), SIMD4(0, s, 0, 0), SIMD4(0, 0, s, 0), SIMD4(p.x * (1 - s), p.y * (1 - s), p.z * (1 - s), 1))
        }
        for i in 0..<Body.bones {
            var m = at(a, u, i)
            if let b { m = at(b, v, i) * (1 - k) + m * k }
            if headSize != 1 && (i == Body.head || i > 25) { m = h * m }
            bones[i].simdTransform = m
        }
    }
}
