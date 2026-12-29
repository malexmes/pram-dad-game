import SceneKit
import UIKit

/// Reads the packed map and models. Each file is a length, then raw deflate.
enum Packed {
    static func open(_ name: String, _ ext: String) -> Data? {
        guard let u = Bundle.main.url(forResource: name, withExtension: ext), let d = try? Data(contentsOf: u), d.count > 4 else { return nil }
        return try? (d.subdata(in: 4..<d.count) as NSData).decompressed(using: .zlib) as Data
    }
}
extension Data {
    func u32(_ o: Int) -> Int { Int(withUnsafeBytes { $0.loadUnaligned(fromByteOffset: o, as: UInt32.self) }) }
    func f32(_ o: Int) -> Float { withUnsafeBytes { $0.loadUnaligned(fromByteOffset: o, as: Float.self) } }
}

struct Street { let a: Int32, b: Int32, one: Bool, width: Float, points: [SIMD2<Float>] }

/// Positions, normals, colours and texture coordinates, side by side in one block of memory.
struct MeshData {
    var v: [Float] = []           // 11 floats a corner
    var groups: [[UInt32]] = []
    static let stride = 44
    func geometry(_ materials: [SCNMaterial]) -> SCNGeometry? {
        let n = v.count / 11; guard n > 0 else { return nil }
        let d = v.withUnsafeBufferPointer { Data(buffer: $0) }
        func s(_ sem: SCNGeometrySource.Semantic, _ c: Int, _ o: Int) -> SCNGeometrySource { SCNGeometrySource(data: d, semantic: sem, vectorCount: n, usesFloatComponents: true, componentsPerVector: c, bytesPerComponent: 4, dataOffset: o, dataStride: MeshData.stride) }
        var el: [SCNGeometryElement] = [], m: [SCNMaterial] = []
        for (i, g) in groups.enumerated() where !g.isEmpty { el.append(SCNGeometryElement(data: g.withUnsafeBufferPointer { Data(buffer: $0) }, primitiveType: .triangles, primitiveCount: g.count / 3, bytesPerIndex: 4)); m.append(materials[i]) }
        let g = SCNGeometry(sources: [s(.vertex, 3, 0), s(.normal, 3, 12), s(.color, 3, 24), s(.texcoord, 2, 36)], elements: el); g.materials = m; return g
    }
}
/// Colours are written the way a painter sees them; the renderer wants them linear.
let linear: [Float] = (0..<256).map { let c = Float($0) / 255; return c <= 0.04045 ? c / 12.92 : powf((c + 0.055) / 1.055, 2.4) }

/// A small model as raw corners, so that it can be stamped into a tile many times.
struct Stamp {
    var v: [Float] = [], i: [UInt32] = [], height: Float = 1
    static func load(_ id: String) -> Stamp? {
        guard let d = Packed.open(id, "pdm") else { return nil }
        let n = d.u32(4), m = d.u32(8), u = d.f32(12); var s = Stamp(); s.v.reserveCapacity(n * 11)
        d.withUnsafeBytes { b in
            for k in 0..<n { let o = 16 + k * 12
                for q in 0..<3 { let p = Float(b.loadUnaligned(fromByteOffset: o + q * 2, as: Int16.self)) * u; s.v.append(p); if q == 1 { s.height = max(s.height, p) } }
                for q in 0..<3 { s.v.append(Float(b.loadUnaligned(fromByteOffset: o + 6 + q, as: Int8.self)) / 127) }
                for q in 0..<3 { s.v.append(linear[Int(b[o + 9 + q])]) }
                s.v.append(0); s.v.append(0) }
            for k in 0..<m { s.i.append(b.loadUnaligned(fromByteOffset: 16 + n * 12 + k * 4, as: UInt32.self)) }
        }
        return s
    }
    /// A round, friendly tree: a trunk and three soft clouds of leaves.
    static func tree(_ kind: Int) -> Stamp {
        var s = Stamp(); let greens: [[Int]] = [[0x5f, 0x9e, 0x45], [0x7a, 0xb3, 0x4b], [0x4f, 0x8f, 0x55], [0xc9, 0xa0, 0x3e]], g = greens[kind % 4]
        func ball(_ c: SIMD3<Float>, _ r: SIMD3<Float>, _ col: [Int]) { let base = UInt32(s.v.count / 11), rings = 5, seg = 8
            for a in 0...rings { let t = Float(a) / Float(rings) * .pi; for b in 0..<seg { let p = Float(b) / Float(seg) * 2 * .pi, n = SIMD3<Float>(sinf(t) * cosf(p), cosf(t), sinf(t) * sinf(p)), q = c + n * r, k = 0.74 + 0.3 * (n.y * 0.5 + 0.5); s.v += [q.x, q.y, q.z, n.x, n.y, n.z] + col.map { linear[$0] * k } + [0, 0] } }
            for a in 0..<UInt32(rings) { for b in 0..<UInt32(seg) { let c0 = base + a * UInt32(seg) + b, c1 = base + a * UInt32(seg) + (b + 1) % UInt32(seg), d0 = c0 + UInt32(seg), d1 = c1 + UInt32(seg); s.i += [c0, c1, d0, c1, d1, d0] } } }
        let b = UInt32(0); for k in 0..<6 { let p = Float(k) / 6 * 2 * .pi, x = cosf(p), z = sinf(p); for (y, r) in [(Float(0), Float(0.26)), (Float(3.4), Float(0.17))] { s.v += [x * r, y, z * r, x, 0, z, linear[0x7b], linear[0x5c], linear[0x44], 0, 0] } }
        for k in 0..<UInt32(6) { let a0 = b + k * 2, a1 = b + (k + 1) % 6 * 2; s.i += [a0, a0 + 1, a1, a1, a0 + 1, a1 + 1] }
        ball([0, 5.0, 0], [2.5, 2.1, 2.5], g); ball([1.2, 6.3, 0.5], [1.8, 1.6, 1.7], g); ball([-0.9, 6.6, -0.7], [1.7, 1.7, 1.8], g); s.height = 8; return s
    }
}

final class Tile {
    let i: Int, j: Int; var node = SCNNode(), segs: [Float] = [], streets: [Street] = [], benches: [SIMD2<Float>] = []
    init(_ i: Int, _ j: Int) { self.i = i; self.j = j }
}

enum TileReader {
    static let size: Float = 256
    static let stamps: [[Stamp]] = [
        (0..<4).map { Stamp.tree($0) }, ["street_lamp"].compactMap(Stamp.load), ["park_bench"].compactMap(Stamp.load), ["k6"].compactMap(Stamp.load), ["pillar_box"].compactMap(Stamp.load),
        ["bus_stop"].compactMap(Stamp.load), ["litter_bin"].compactMap(Stamp.load), ["belisha_beacon"].compactMap(Stamp.load), ["bollard"].compactMap(Stamp.load), ["traffic_light"].compactMap(Stamp.load),
    ]
    /// Runs away from the main thread. Nothing here touches the scene that is on screen.
    static func read(_ i: Int, _ j: Int, materials: [SCNMaterial]) -> Tile? {
        guard let d = Packed.open("t_\(i)_\(j)", "pdt") else { return nil }
        let t = Tile(i, j), n = d.u32(4), gn = (0..<5).map { d.u32(8 + $0 * 4) }, ns = d.u32(28), np = d.u32(32), ne = d.u32(36), ox = Float(i) * size + size / 2, oz = Float(j) * size + size / 2; var m = MeshData(); m.v.reserveCapacity((n + np * 140) * 11); m.groups = gn.map { var a = [UInt32](); a.reserveCapacity($0); return a }
        d.withUnsafeBytes { b in
            for k in 0..<n { let o = 48 + k * 16
                for q in 0..<3 { m.v.append(Float(b.loadUnaligned(fromByteOffset: o + q * 2, as: Int16.self)) / 100) }
                for q in 0..<3 { m.v.append(Float(b.loadUnaligned(fromByteOffset: o + 6 + q, as: Int8.self)) / 127) }
                for q in 0..<3 { m.v.append(linear[Int(b[o + 9 + q])]) }
                m.v.append(Float(b.loadUnaligned(fromByteOffset: o + 12, as: Int16.self))); m.v.append(1 - Float(b.loadUnaligned(fromByteOffset: o + 14, as: Int16.self))) }
            var o = 48 + n * 16
            for (g, c) in gn.enumerated() { for k in 0..<c { m.groups[g].append(b.loadUnaligned(fromByteOffset: o + k * 4, as: UInt32.self)) }; o += c * 4 }
            t.segs.reserveCapacity(ns * 4 + np * 4); for k in 0..<(ns * 4) { t.segs.append(Float(b.loadUnaligned(fromByteOffset: o + k * 2, as: Int16.self)) / 100 + (k % 2 == 0 ? ox : oz)) }; o += ns * 8
            for _ in 0..<np { let kind = Int(b[o]), x = Float(b.loadUnaligned(fromByteOffset: o + 1, as: Int16.self)) / 100, z = Float(b.loadUnaligned(fromByteOffset: o + 3, as: Int16.self)) / 100, yaw = Float(b[o + 5]) / 255 * 2 * .pi, r = Float(b[o + 6]) / 255; o += 7
                guard kind < stamps.count, !stamps[kind].isEmpty else { continue }; let s = stamps[kind][Int(r * 97) % stamps[kind].count], k: Float = kind == 0 ? 0.75 + r * 0.6 : 1, turn = kind == 0 ? r * 6 : -(yaw + .pi / 2), c = cosf(turn), q = sinf(turn), base = UInt32(m.v.count / 11)
                if kind == 2 { t.benches.append([x + ox, z + oz]) }
                var w = 0; s.v.withUnsafeBufferPointer { p in while w < p.count { let px = p[w] * k, pz = p[w + 2] * k, nx = p[w + 3], nz = p[w + 5]
                    m.v.append(px * c + pz * q + x); m.v.append(p[w + 1] * k + 0.12); m.v.append(-px * q + pz * c + z); m.v.append(nx * c + nz * q); m.v.append(p[w + 4]); m.v.append(-nx * q + nz * c); for a in 6..<11 { m.v.append(p[w + a]) }; w += 11 } }
                for a in s.i { m.groups[0].append(a + base) }
                if kind != 1 || true { let h: Float = kind == 2 ? 0.45 : 0.18, wx = x + ox, wz = z + oz; t.segs += [wx - h, wz, wx + h, wz] } }
            for _ in 0..<ne { let a = b.loadUnaligned(fromByteOffset: o, as: Int32.self), e = b.loadUnaligned(fromByteOffset: o + 4, as: Int32.self), one = b.loadUnaligned(fromByteOffset: o + 8, as: UInt16.self), c = Int(b.loadUnaligned(fromByteOffset: o + 10, as: UInt16.self)), w = b.loadUnaligned(fromByteOffset: o + 12, as: Float.self); o += 16
                var p: [SIMD2<Float>] = []; for k in 0..<c { p.append([b.loadUnaligned(fromByteOffset: o + k * 8, as: Float.self), b.loadUnaligned(fromByteOffset: o + k * 8 + 4, as: Float.self)]) }; o += c * 8; t.streets.append(Street(a: a, b: e, one: one != 0, width: w, points: p)) }
        }
        t.node.position = SCNVector3(ox, 0, oz); t.node.geometry = m.geometry(materials); t.node.castsShadow = true; return t
    }
    static func model(_ id: String, _ material: SCNMaterial) -> SCNNode? { guard let s = Stamp.load(id) else { return nil }; let n = SCNNode(); n.geometry = MeshData(v: s.v, groups: [s.i]).geometry([material]); return n }
}

/// The few surfaces the whole city is made of.
enum Surface {
    static func plain(double: Bool = true) -> SCNMaterial { let m = SCNMaterial(); m.lightingModel = .lambert; m.diffuse.contents = UIColor.white; m.isDoubleSided = double; return m }
    static func textured(_ img: UIImage) -> SCNMaterial { let m = plain(double: false); m.diffuse.contents = img; m.diffuse.wrapS = .repeat; m.diffuse.wrapT = .repeat; m.diffuse.mipFilter = .linear; m.diffuse.maxAnisotropy = 4; m.isDoubleSided = true; return m }
    static func city() -> [SCNMaterial] { let w = plain(); w.lightingModel = .blinn; w.specular.contents = UIColor(white: 0.5, alpha: 1); w.shininess = 0.6; return [plain(), textured(window()), textured(glass()), textured(shop()), w] }

    private static func draw(_ s: CGFloat, _ f: (CGContext, CGFloat) -> Void) -> UIImage { let k = UIGraphicsImageRendererFormat(); k.scale = 1; k.opaque = true; return UIGraphicsImageRenderer(size: CGSize(width: s, height: s), format: k).image { c in UIColor.white.setFill(); c.fill(CGRect(x: 0, y: 0, width: s, height: s)); f(c.cgContext, s) } }
    /// One bay and one floor of a London terrace: a tall sash window in a pale surround.
    static func window() -> UIImage { draw(128) { g, s in
        g.setFillColor(UIColor(white: 0.9, alpha: 1).cgColor); g.fill(CGRect(x: 0, y: s - 5, width: s, height: 5))
        g.setFillColor(UIColor(red: 1, green: 0.99, blue: 0.96, alpha: 1).cgColor); g.fill(CGRect(x: 36, y: 22, width: 56, height: 80)); g.setFillColor(UIColor(white: 0.8, alpha: 1).cgColor); g.fill(CGRect(x: 32, y: 102, width: 64, height: 6))
        for (y, h) in [(CGFloat(28), CGFloat(34)), (65, 34)] { g.setFillColor(UIColor(red: 0.30, green: 0.40, blue: 0.50, alpha: 1).cgColor); g.fill(CGRect(x: 41, y: y, width: 46, height: h)); g.setFillColor(UIColor(red: 0.52, green: 0.64, blue: 0.72, alpha: 1).cgColor); g.move(to: CGPoint(x: 41, y: y + h)); g.addLine(to: CGPoint(x: 41, y: y + h * 0.4)); g.addLine(to: CGPoint(x: 66, y: y)); g.addLine(to: CGPoint(x: 80, y: y)); g.closePath(); g.fillPath() }
        g.setFillColor(UIColor(white: 0.97, alpha: 1).cgColor); g.fill(CGRect(x: 62.5, y: 28, width: 3, height: 71)) } }
    static func glass() -> UIImage { draw(128) { g, s in
        g.setFillColor(UIColor(red: 0.62, green: 0.76, blue: 0.84, alpha: 1).cgColor); g.fill(CGRect(x: 0, y: 0, width: s, height: s)); g.setFillColor(UIColor(red: 0.74, green: 0.86, blue: 0.91, alpha: 1).cgColor); g.move(to: CGPoint(x: 0, y: s)); g.addLine(to: CGPoint(x: 0, y: 40)); g.addLine(to: CGPoint(x: 70, y: 0)); g.addLine(to: CGPoint(x: s, y: 0)); g.closePath(); g.fillPath()
        g.setFillColor(UIColor(white: 0.93, alpha: 1).cgColor); g.fill(CGRect(x: 0, y: 0, width: 5, height: s)); g.fill(CGRect(x: 62, y: 0, width: 4, height: s)); g.fill(CGRect(x: 0, y: s - 20, width: s, height: 20)) } }
    static func shop() -> UIImage { draw(128) { g, s in
        g.setFillColor(UIColor(red: 0.98, green: 0.95, blue: 0.86, alpha: 1).cgColor); g.fill(CGRect(x: 10, y: 14, width: 108, height: 14)); g.setFillColor(UIColor(white: 0.62, alpha: 1).cgColor); g.fill(CGRect(x: 24, y: 19, width: 60, height: 4))
        g.setFillColor(UIColor(red: 1, green: 0.90, blue: 0.68, alpha: 1).cgColor); g.fill(CGRect(x: 10, y: 38, width: 66, height: 66)); g.setFillColor(UIColor(red: 0.86, green: 0.66, blue: 0.45, alpha: 1).cgColor); for x in stride(from: CGFloat(16), to: 70, by: 14) { g.fill(CGRect(x: x, y: 84 - (x.truncatingRemainder(dividingBy: 4)) * 6, width: 9, height: 20)) }
        g.setFillColor(UIColor(red: 0.72, green: 0.82, blue: 0.86, alpha: 1).cgColor); g.fill(CGRect(x: 86, y: 38, width: 30, height: 84)); g.setFillColor(UIColor(white: 0.98, alpha: 1).cgColor); g.fill(CGRect(x: 41, y: 38, width: 3, height: 66)) } }
}
