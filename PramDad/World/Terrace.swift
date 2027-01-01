import SceneKit

/// A row of London houses for the back of a scene, built the same way as the houses on the map, so that they look like neighbours.
enum Terrace {
    private static var kept: SCNGeometry?

    static func row() -> SCNNode {
        if let g = kept { return SCNNode(geometry: g) }
        var m = MeshData(v: [], groups: [[], [], [], []])
        for i in 0..<11 { house(i, into: &m) }
        let trim = Trim(m.v, m.groups, at: [40, 7], full: true)
        m.v += trim.v
        m.groups[0] += trim.i
        kept = m.geometry([Surface.street(), Surface.front(.homes), Surface.front(.offices), Surface.front(.shops)])
        return SCNNode(geometry: kept)
    }

    /// The big red station: the towers and roofs are simple solids, with real brick and windows hung on the front of them.
    static func station() -> SCNNode {
        let n = ActScene.solid((Bits.all["towers"] ?? []).filter { $0.b.z > 0.11 || $0.b.x < 1.5 || $0.kind != .box })
        var m = MeshData(v: [], groups: [[], [], [], []])
        let brick: SIMD3<Float> = [0.36, 0.085, 0.045]
        for (x, wide, top, z, bays, floors) in [
            (Float(0), Float(62), Float(18), Float(-2.94), Float(20), Float(5)), (-16, 9, 29, 2.55, 3, 8),
            (18, 7, 24, 2.05, 2, 7)
        ] {
            sheet(
                1, [[x + wide / 2, 0, z], [x - wide / 2, 0, z], [x - wide / 2, top, z], [x + wide / 2, top, z]], [0, 0, 1], brick,
                bays, floors, into: &m)
        }
        let trim = Trim(m.v, m.groups, at: [0, 0], full: false)
        m.v += trim.v
        m.groups[0] += trim.i
        n.addChildNode(
            SCNNode(
                geometry: m.geometry([Surface.street(), Surface.front(.homes), Surface.front(.offices), Surface.front(.shops)])))
        return n
    }
    private static func sheet(
        _ g: Int, _ p: [SIMD3<Float>], _ n: SIMD3<Float>, _ c: SIMD3<Float>, _ u: Float, _ v: Float, into m: inout MeshData
    ) {
        let b = UInt32(m.v.count / 11)
        for (k, q) in p.enumerated() {
            m.v += [q.x, q.y, q.z, n.x, n.y, n.z, c.x, c.y, c.z, k == 1 || k == 2 ? u : 0, k > 1 ? 1 - v : 1]
        }
        m.groups[g] += [b, b + 1, b + 2, b, b + 2, b + 3]
    }

    private static func house(_ i: Int, into m: inout MeshData) {
        let wide: Float = 6
        let x = Float(i - 5) * wide
        let walls: [SIMD3<Float>] = [
            [0.48, 0.30, 0.17], [0.34, 0.10, 0.06], [0.80, 0.76, 0.66], [0.42, 0.27, 0.16], [0.44, 0.15, 0.09]
        ]
        let shops: [SIMD3<Float>] = [[0.028, 0.110, 0.082], [0.260, 0.030, 0.042], [0.020, 0.062, 0.150]]
        let wall = walls[i * 3 % 5]
        let shop: Float = i % 3 == 1 ? 3.6 : 0
        let top = shop + (i % 2 == 0 ? 10.2 : 6.8) + (shop > 0 ? 0 : 3.4)
        func put(_ g: Int, _ p: [SIMD3<Float>], _ n: SIMD3<Float>, _ c: SIMD3<Float>, _ u: Float, _ v: Float) {
            sheet(g, p, n, c, u, v, into: &m)
        }
        let (r, l, z) = (x + wide / 2, x - wide / 2, Float(2.5))
        let front: SIMD3<Float> = [0, 0, 1]
        if shop > 0 { put(3, [[r, 0, z], [l, 0, z], [l, shop, z], [r, shop, z]], front, shops[i / 3 % 3], 2, 1) }
        put(1, [[r, shop, z], [l, shop, z], [l, top, z], [r, top, z]], front, wall, 2, ((top - shop) / 3.4).rounded())
        put(0, [[l, 0, z], [l, 0, z - 8], [l, top, z - 8], [l, top, z]], [-1, 0, 0], wall, 0, 0)
        put(0, [[r, 0, z - 8], [r, 0, z], [r, top, z], [r, top, z - 8]], [1, 0, 0], wall, 0, 0)
        put(0, [[r, top, z], [l, top, z], [l, top, z - 8], [r, top, z - 8]], [0, 1, 0], [0.20, 0.21, 0.23], 0, 0)
    }
}
