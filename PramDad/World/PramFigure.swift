import SceneKit
import UIKit

/// The pram. Our own design: a dark frame, tan grips, mittens on the handle and somewhere to put the coffee. It changes as she grows.
final class PramFigure {
    static let reach: Float = -0.95  // where Dad stands, so that his hands meet the handle
    let root = SCNNode(), cover = SCNNode(), body = SCNNode()
    private let rocker = SCNNode()  // rocks on its own, so that whoever turns the pram round can't tip it over
    private var wheels: [(SCNNode, Float)] = [], roll: Float = 0, bounce: Float = 0
    let ahead: Bool, cot: Bool
    var tilt: Float = 0
    /// Folds the hood of the carrycot down, so that everybody can see her.
    var open = false {
        didSet {
            hoods.forEach { $0.isHidden = open }
            folded.forEach { $0.isHidden = !open }
        }
    }
    private var hoods: [SCNNode] = [], folded: [SCNNode] = []
    private struct Piece {
        let set: Int, geometry: SCNGeometry, dye: Int, rough: Float, metal: Float, colour: SIMD3<Float>, pivot: SIMD3<Float>,
            radius: Float, fold: SCNGeometry?
    }
    private static var kept: [String: [Piece]] = [:]
    init(look: Look, episode: Int) {
        cot = episode <= 2
        ahead = !cot && (look.ahead || episode >= 6)
        let f = Family.at(look.dad)
        let cloth = Family.lin(Palette.pram(look))
        let rug = Family.lin(f.rug)
        let flip = SCNNode()
        flip.simdEulerAngles.y = .pi
        root.addChildNode(rocker)
        rocker.addChildNode(flip)
        flip.addChildNode(body)
        // from day five the hood is pushed back: she is tall enough to want to see everything
        for p in PramFigure.read(cot ? "cot" : episode >= 6 ? "buggy" : (ahead ? "ahead" : "seat") + (episode == 5 ? "up" : "")) {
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
                if let f = p.fold?.copy() as? SCNGeometry {
                    f.materials = [m]
                    let low = SCNNode(geometry: f)
                    low.isHidden = true
                    body.addChildNode(low)
                    hoods.append(n)
                    folded.append(low)
                }
            } else {
                n.simdPosition = p.pivot
                flip.addChildNode(n)
                wheels.append((n, max(0.05, p.radius)))
            }
        }
        let film = SCNBox(width: 0.48, height: 0.46, length: cot ? 0.84 : 0.62, chamferRadius: 0.16)
        let m = SCNMaterial()
        m.lightingModel = .lambert  // a shiny film goes solid white under a bright sky, and hides her
        m.diffuse.contents = UIColor(0xd4e6ec)
        m.transparency = 0.2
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
            func s(_ sem: SCNGeometrySource.Semantic, _ at: Int, _ from: Data) -> SCNGeometrySource {
                SCNGeometrySource(
                    data: from, semantic: sem, vectorCount: nv, usesFloatComponents: true, componentsPerVector: 3,
                    bytesPerComponent: 4, dataOffset: at, dataStride: 24)
            }
            func shape(_ from: Data) -> SCNGeometry {
                SCNGeometry(
                    sources: [s(.vertex, 0, from), s(.normal, 12, from)],
                    elements: [
                        SCNGeometryElement(data: i, primitiveType: .triangles, primitiveCount: ni / 3, bytesPerIndex: 4)
                    ])
            }
            out.append(
                Piece(
                    set: d.u32(o), geometry: shape(v), dye: d.u32(o + 4), rough: d.f32(o + 8), metal: d.f32(o + 12),
                    colour: [d.f32(o + 16), d.f32(o + 20), d.f32(o + 24)], pivot: [d.f32(o + 28), d.f32(o + 32), d.f32(o + 36)],
                    radius: d.f32(o + 40), fold: name == "cot" ? fold(v, nv).map(shape) : nil))
            o += 52 + nv * 24 + ni * 4
        }
        kept[name] = out
        return out
    }
    /// The same cloth with the hood gathered at the far end. Nothing for the parts that are not hood.
    private static func fold(_ v: Data, _ n: Int) -> Data? {
        var p = (0..<(n * 6)).map { v.f32($0 * 4) }
        let top = (0..<n).map { p[$0 * 6 + 1] }.max() ?? 0
        let wide = (0..<n).map { p[$0 * 6] }.max() ?? 0
        guard top > 1.08, wide < 0.22 else { return nil }
        for k in 0..<n where p[k * 6 + 1] > 0.84 && p[k * 6 + 2] < 0.1 {
            let y = p[k * 6 + 1]
            let z = p[k * 6 + 2]
            let much = min(1, (y - 0.84) / 0.05)
            p[k * 6 + 2] = z + (-0.44 + (z + 0.46) * 0.16 - z) * much
            p[k * 6 + 1] = 0.84 + (y - 0.84) * 0.34
        }
        return p.withUnsafeBytes { Data($0) }
    }
    /// Puts her where her age says she goes: flat in the cot, then sitting up, facing Dad or facing London.
    func put(_ b: BabyFigure, episode: Int) {
        if b.months < 6 {
            b.place = .cot
            b.root.simdEulerAngles = [-.pi / 2 + 0.10, 0, 0]
            b.root.simdPosition = [0, 0.735, -0.28 + b.size * 1.75]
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
        rocker.simdOrientation = simd_quatf(angle: rock + tilt, axis: [1, 0, 0])
    }
}
