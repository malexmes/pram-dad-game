import SceneKit
import UIKit

/// The pram. Our own design: a dark frame, tan grips, mittens on the handle and somewhere to put the coffee. It changes as she grows.
final class PramFigure {
    static let reach: Float = -0.985  // where Dad stands, so that his hands meet the handle
    let root = SCNNode(), cover = SCNNode(), body = SCNNode()
    private var wheels: [(SCNNode, Float)] = [], roll: Float = 0, bounce: Float = 0
    let ahead: Bool, cot: Bool
    var tilt: Float = 0
    private struct Piece {
        let set: Int, geometry: SCNGeometry, dye: Int, rough: Float, metal: Float, colour: SIMD3<Float>, pivot: SIMD3<Float>,
            radius: Float
    }
    private static var kept: [String: [Piece]] = [:]
    init(look: Look, episode: Int) {
        cot = episode <= 2
        ahead = !cot && look.ahead
        let f = Family.at(look.dad)
        let cloth = Family.lin(Palette.pram(look))
        let rug = Family.lin(f.rug)
        let flip = SCNNode()
        flip.simdEulerAngles.y = .pi
        root.addChildNode(flip)
        flip.addChildNode(body)
        for p in PramFigure.read(cot ? "cot" : episode == 6 ? "buggy" : ahead ? "ahead" : "seat") {
            guard let g = p.geometry.copy() as? SCNGeometry else { continue }
            let m = SCNMaterial()
            let c = p.dye == 1 ? cloth : p.dye == 2 ? rug : p.colour
            m.lightingModel = .physicallyBased
            m.diffuse.contents = PramFigure.colour(c)
            m.roughness.contents = NSNumber(value: p.rough)
            m.metalness.contents = NSNumber(value: p.metal)
            m.isDoubleSided = true
            g.materials = [m]
            let n = SCNNode(geometry: g)
            if p.set < 2 {
                body.addChildNode(n)
            } else {
                n.simdPosition = p.pivot
                flip.addChildNode(n)
                wheels.append((n, max(0.05, p.radius)))
            }
        }
        let film = SCNBox(width: 0.48, height: 0.46, length: cot ? 0.84 : 0.62, chamferRadius: 0.16)
        let m = SCNMaterial()
        m.lightingModel = .physicallyBased
        m.diffuse.contents = UIColor.white
        m.transparency = 0.16
        m.roughness.contents = NSNumber(value: 0.08)
        m.metalness.contents = NSNumber(value: 0)
        m.writesToDepthBuffer = false
        film.firstMaterial = m
        cover.geometry = film
        cover.simdPosition = [0, cot ? 0.94 : 0.86, cot ? -0.03 : 0]
        cover.castsShadow = false
        cover.isHidden = true
        body.addChildNode(cover)
    }
    private static func colour(_ c: SIMD3<Float>) -> UIColor {
        UIColor(
            cgColor: CGColor(
                colorSpace: CGColorSpace(name: CGColorSpace.linearSRGB)!,
                components: [CGFloat(c.x), CGFloat(c.y), CGFloat(c.z), 1])!)
    }
    private static func read(_ name: String) -> [Piece] {
        if let k = kept[name] { return k }
        guard let d = Packed.open(name, "prm") else { return [] }
        var o = 8
        var out: [Piece] = []
        for _ in 0..<d.u32(4) {
            guard o + 52 <= d.count else { break }
            let nv = d.u32(o + 44)
            let ni = d.u32(o + 48)
            let v = d.subdata(in: (o + 52)..<(o + 52 + nv * 24))
            let i = d.subdata(in: (o + 52 + nv * 24)..<(o + 52 + nv * 24 + ni * 4))
            func s(_ sem: SCNGeometrySource.Semantic, _ at: Int) -> SCNGeometrySource {
                SCNGeometrySource(
                    data: v, semantic: sem, vectorCount: nv, usesFloatComponents: true, componentsPerVector: 3,
                    bytesPerComponent: 4, dataOffset: at, dataStride: 24)
            }
            out.append(
                Piece(
                    set: d.u32(o),
                    geometry: SCNGeometry(
                        sources: [s(.vertex, 0), s(.normal, 12)],
                        elements: [
                            SCNGeometryElement(data: i, primitiveType: .triangles, primitiveCount: ni / 3, bytesPerIndex: 4)
                        ]), dye: d.u32(o + 4), rough: d.f32(o + 8), metal: d.f32(o + 12),
                    colour: [d.f32(o + 16), d.f32(o + 20), d.f32(o + 24)], pivot: [d.f32(o + 28), d.f32(o + 32), d.f32(o + 36)],
                    radius: d.f32(o + 40)))
            o += 52 + nv * 24 + ni * 4
        }
        kept[name] = out
        return out
    }
    /// Puts her where her age says she goes: flat in the cot, then sitting up, facing Dad or facing London.
    func put(_ b: BabyFigure, episode: Int) {
        if b.months < 6 {
            b.place = .cot
            b.root.simdEulerAngles = [-.pi / 2 + 0.10, 0, 0]
            b.root.simdPosition = [0, 0.735, -0.33 + b.size * 1.75]
        } else {
            b.place = .seat
            let q = simd_quatf(angle: ahead ? .pi : 0, axis: [0, 1, 0]) * simd_quatf(angle: -0.22, axis: [1, 0, 0])
            b.root.simdOrientation = q
            b.root.simdPosition = [0, 0.516 - 0.45 * b.size, ahead ? -0.07 : 0.07]
        }
        body.addChildNode(b.root)
    }
    func knock() { bounce = 1 }
    func tick(_ dt: Float, speed: Float, rock: Float = 0) {
        roll += speed * dt
        for w in wheels { w.0.simdEulerAngles.x = -roll / w.1 }
        bounce = max(0, bounce - dt * 2.4)
        body.simdPosition.y = sinf(bounce * 14) * bounce * 0.035 + (speed > 0.2 ? sinf(roll * 9) * 0.0025 : 0)
        root.simdEulerAngles.x = rock + tilt
    }
}
