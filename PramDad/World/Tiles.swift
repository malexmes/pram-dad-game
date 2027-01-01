import SceneKit
import UIKit

/// Reads the packed map and models. Each file is a length, then raw deflate.
enum Packed {
    static func open(_ name: String, _ ext: String) -> Data? {
        guard let u = Bundle.main.url(forResource: name, withExtension: ext), let d = try? Data(contentsOf: u), d.count > 4 else {
            return nil
        }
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
    var v: [Float] = []  // 11 floats a corner
    var groups: [[UInt32]] = []
    /// For small things, which may be melted together later.
    func geometry(_ materials: [SCNMaterial]) -> SCNGeometry? {
        let n = v.count / 11
        guard n > 0 else { return nil }
        let d = v.withUnsafeBufferPointer { Data(buffer: $0) }
        func s(_ sem: SCNGeometrySource.Semantic, _ c: Int, _ o: Int) -> SCNGeometrySource {
            SCNGeometrySource(
                data: d, semantic: sem, vectorCount: n, usesFloatComponents: true, componentsPerVector: c, bytesPerComponent: 4,
                dataOffset: o, dataStride: 44)
        }
        var el: [SCNGeometryElement] = []
        var m: [SCNMaterial] = []
        for (i, g) in groups.enumerated() where !g.isEmpty {
            el.append(
                SCNGeometryElement(
                    data: g.withUnsafeBufferPointer { Data(buffer: $0) }, primitiveType: .triangles, primitiveCount: g.count / 3,
                    bytesPerIndex: 4))
            m.append(materials[i])
        }
        let g = SCNGeometry(sources: [s(.vertex, 3, 0), s(.normal, 3, 12), s(.color, 3, 24), s(.texcoord, 2, 36)], elements: el)
        g.materials = m
        return g
    }
}
/// Colours are written the way a painter sees them; the renderer wants them linear.
let linear: [Float] = (0..<256).map {
    let c = Float($0) / 255
    return c <= 0.04045 ? c / 12.92 : powf((c + 0.055) / 1.055, 2.4)
}

/// A small model as raw corners, so that it can be stamped into a tile many times.
struct Stamp {
    var v: [Float] = [], i: [UInt32] = [], height: Float = 1
    static func load(_ id: String) -> Stamp? {
        guard let d = Packed.open(id, "pdm") else { return nil }
        let n = d.u32(4)
        let m = d.u32(8)
        let u = d.f32(12)
        var s = Stamp()
        s.v.reserveCapacity(n * 11)
        d.withUnsafeBytes { b in
            for k in 0..<n {
                let o = 16 + k * 12
                for q in 0..<3 {
                    let p = Float(b.loadUnaligned(fromByteOffset: o + q * 2, as: Int16.self)) * u
                    s.v.append(p)
                    if q == 1 { s.height = max(s.height, p) }
                }
                for q in 0..<3 { s.v.append(Float(b.loadUnaligned(fromByteOffset: o + 6 + q, as: Int8.self)) / 127) }
                for q in 0..<3 { s.v.append(linear[Int(b[o + 9 + q])]) }
                s.v.append(0)
                s.v.append(0)
            }
            for k in 0..<m { s.i.append(b.loadUnaligned(fromByteOffset: 16 + n * 12 + k * 4, as: UInt32.self)) }
        }
        return s
    }
}

final class Tile {
    let i: Int, j: Int
    var node = SCNNode(), segs: [Float] = [], streets: [Street] = [], benches: [SIMD2<Float>] = [], water: [SIMD2<Float>] = [],
        trees: [Tree] = [], tarmac = Tarmac(), pool = Tarmac()
    init(_ i: Int, _ j: Int) {
        self.i = i
        self.j = j
    }
}

enum TileReader {
    static let size: Float = 256
    static let stamps: [[Stamp]] = [
        [], ["street_lamp"].compactMap(Stamp.load), ["park_bench"].compactMap(Stamp.load), [], [],  // kiosks, post boxes and bus stops belong to somebody, so they are left out
        [], ["litter_bin"].compactMap(Stamp.load), ["belisha_beacon"].compactMap(Stamp.load), ["bollard"].compactMap(Stamp.load),
        ["traffic_light"].compactMap(Stamp.load)
    ]
    /// Runs away from the main thread. Nothing here touches the scene that is on screen.
    static func read(_ i: Int, _ j: Int, materials: [SCNMaterial], full: Bool) -> Tile? {
        guard let d = Packed.open("t_\(i)_\(j)", "pdt") else { return nil }
        let t = Tile(i, j)
        let n = d.u32(4)
        let gn = (0..<5).map { d.u32(8 + $0 * 4) }
        let ns = d.u32(28)
        let np = d.u32(32)
        let ne = d.u32(36)
        let ox = Float(i) * size + size / 2
        let oz = Float(j) * size + size / 2
        var m = MeshData()
        m.v.reserveCapacity((n + np * 140) * 11)
        m.groups =
            gn.map {
                var a = [UInt32]()
                a.reserveCapacity($0)
                return a
            } + [[], [], []]
        d.withUnsafeBytes { b in
            for k in 0..<n {
                let o = 48 + k * 16
                for q in 0..<3 { m.v.append(Float(b.loadUnaligned(fromByteOffset: o + q * 2, as: Int16.self)) / 100) }
                for q in 0..<3 { m.v.append(Float(b.loadUnaligned(fromByteOffset: o + 6 + q, as: Int8.self)) / 127) }
                for q in 0..<3 { m.v.append(linear[Int(b[o + 9 + q])]) }
                m.v.append(Float(b.loadUnaligned(fromByteOffset: o + 12, as: Int16.self)))
                m.v.append(1 - Float(b.loadUnaligned(fromByteOffset: o + 14, as: Int16.self)))
            }
            var o = 48 + n * 16
            for (g, c) in gn.enumerated() {
                for k in 0..<c { m.groups[g].append(b.loadUnaligned(fromByteOffset: o + k * 4, as: UInt32.self)) }
                o += c * 4
            }
            for k in m.groups[4] where Int(k) < n { t.water.append([m.v[Int(k) * 11] + ox, m.v[Int(k) * 11 + 2] + oz]) }
            for k in stride(from: 0, to: t.water.count - 2, by: 3) { t.pool.add(t.water[k], t.water[k + 1], t.water[k + 2]) }
            // the river is one sheet under the whole city (City.river). The map's own pieces of it have gaps
            var still: [UInt32] = []
            for k in stride(from: 0, to: m.groups[4].count - 2, by: 3) where m.v[Int(m.groups[4][k]) * 11 + 1] > City.level + 1 {
                still += m.groups[4][k...(k + 2)]
            }
            m.groups[4] = still
            t.tarmac = tarmac(m, n, ox, oz)
            t.segs.reserveCapacity(ns * 4 + np * 4)
            for k in 0..<(ns * 4) {
                t.segs.append(Float(b.loadUnaligned(fromByteOffset: o + k * 2, as: Int16.self)) / 100 + (k % 2 == 0 ? ox : oz))
            }
            o += ns * 8
            for _ in 0..<np {
                let kind = Int(b[o])
                let x = Float(b.loadUnaligned(fromByteOffset: o + 1, as: Int16.self)) / 100
                let z = Float(b.loadUnaligned(fromByteOffset: o + 3, as: Int16.self)) / 100
                let yaw = Float(b[o + 5]) / 255 * 2 * .pi
                let r = Float(b[o + 6]) / 255
                o += 7
                if kind == 0 {
                    let a = Tree(
                        spot: [x + ox, z + oz], kind: Int(r * 97) % 10 < 5 ? 0 : Int(r * 97) % 10 < 8 ? 1 : 2,
                        size: 0.72 + r * 0.38, turn: r * 6)
                    t.trees.append(a)
                    a.card(into: &m, x, z, 5)
                    t.segs += [a.spot.x - 0.3, a.spot.y, a.spot.x + 0.3, a.spot.y]
                    continue
                }
                guard kind < stamps.count, !stamps[kind].isEmpty else { continue }
                let s = stamps[kind][Int(r * 97) % stamps[kind].count]
                let k: Float = 1
                let turn = -(yaw + .pi / 2)
                let c = cosf(turn)
                let q = sinf(turn)
                let base = UInt32(m.v.count / 11)
                if kind == 2 { t.benches.append([x + ox, z + oz]) }
                var w = 0
                s.v.withUnsafeBufferPointer { p in
                    while w < p.count {
                        let px = p[w] * k
                        let pz = p[w + 2] * k
                        let nx = p[w + 3]
                        let nz = p[w + 5]
                        m.v.append(px * c + pz * q + x)
                        m.v.append(p[w + 1] * k + 0.12)
                        m.v.append(-px * q + pz * c + z)
                        m.v.append(nx * c + nz * q)
                        m.v.append(p[w + 4])
                        m.v.append(-nx * q + nz * c)
                        for a in 6..<11 { m.v.append(p[w + a]) }
                        w += 11
                    }
                }
                for a in s.i { m.groups[0].append(a + base) }
                do {
                    let h: Float = kind == 2 ? 0.45 : 0.18
                    let wx = x + ox
                    let wz = z + oz
                    t.segs += [wx - h, wz, wx + h, wz]
                }
            }
            for _ in 0..<ne {
                let a = b.loadUnaligned(fromByteOffset: o, as: Int32.self)
                let e = b.loadUnaligned(fromByteOffset: o + 4, as: Int32.self)
                let one = b.loadUnaligned(fromByteOffset: o + 8, as: UInt16.self)
                let c = Int(b.loadUnaligned(fromByteOffset: o + 10, as: UInt16.self))
                let w = b.loadUnaligned(fromByteOffset: o + 12, as: Float.self)
                o += 16
                var p: [SIMD2<Float>] = []
                for k in 0..<c {
                    p.append([
                        b.loadUnaligned(fromByteOffset: o + k * 8, as: Float.self),
                        b.loadUnaligned(fromByteOffset: o + k * 8 + 4, as: Float.self)
                    ])
                }
                o += c * 8
                t.streets.append(Street(a: a, b: e, one: one != 0, width: w, points: p))
            }
        }
        let trim = Trim(m.v, m.groups, at: [ox, oz], full: full)
        m.v += trim.v
        m.groups[0] += trim.i
        t.node.position = SCNVector3(ox, 0, oz)
        t.node.geometry = Packer.geometry(m, materials)
        t.node.castsShadow = true
        return t
    }
    /// The lowest layer of flat ground. The pavement, the parks and the paint all lie higher.
    private static func tarmac(_ m: MeshData, _ n: Int, _ ox: Float, _ oz: Float) -> Tarmac {
        var t = Tarmac()
        let g = m.groups[0]
        for k in stride(from: 0, to: g.count - 2, by: 3) {
            let c = (Int(g[k]), Int(g[k + 1]), Int(g[k + 2]))
            guard max(c.0, c.1, c.2) < n else { continue }
            func flat(_ i: Int) -> Bool { abs(m.v[i * 11 + 1]) < 0.005 && m.v[i * 11 + 4] > 0.8 }
            func at(_ i: Int) -> SIMD2<Float> { [m.v[i * 11] + ox, m.v[i * 11 + 2] + oz] }
            if flat(c.0) && flat(c.1) && flat(c.2) { t.add(at(c.0), at(c.1), at(c.2)) }
        }
        return t
    }
    static func model(_ id: String, _ material: SCNMaterial) -> SCNNode? {
        guard let s = Stamp.load(id) else { return nil }
        let n = SCNNode()
        n.geometry = MeshData(v: s.v, groups: [s.i]).geometry([material])
        return n
    }
}
