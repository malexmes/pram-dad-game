/// The road as it is drawn. If it looks like tarmac, it is a road, whatever the list of streets says.
public struct Tarmac {
    private var t: [Float] = []  // six to a triangle
    public init() {}
    public var isEmpty: Bool { t.isEmpty }

    public mutating func add(_ a: SIMD2<Float>, _ b: SIMD2<Float>, _ c: SIMD2<Float>) {
        t += [a.x, a.y, b.x, b.y, c.x, c.y]
    }

    /// On the tarmac, or within so many metres of it.
    public func holds(_ p: Spot, near: Float = 0) -> Bool {
        let (x, z) = (Float(p.x), Float(p.z))
        return t.withUnsafeBufferPointer { q in
            var k = 0
            while k + 5 < q.count {
                defer { k += 6 }
                let (ax, az, bx, bz, cx, cz) = (q[k], q[k + 1], q[k + 2], q[k + 3], q[k + 4], q[k + 5])
                if min(ax, bx, cx) > x + near || max(ax, bx, cx) < x - near || min(az, bz, cz) > z + near
                    || max(az, bz, cz) < z - near
                {
                    continue
                }
                let u = (bx - ax) * (z - az) - (bz - az) * (x - ax)
                let v = (cx - bx) * (z - bz) - (cz - bz) * (x - bx)
                let w = (ax - cx) * (z - cz) - (az - cz) * (x - cx)
                if u >= 0 && v >= 0 && w >= 0 || u <= 0 && v <= 0 && w <= 0 { return true }
                if near > 0,
                    Tarmac.edge(x, z, ax, az, bx, bz) < near * near || Tarmac.edge(x, z, bx, bz, cx, cz) < near * near
                        || Tarmac.edge(x, z, cx, cz, ax, az) < near * near
                {
                    return true
                }
            }
            return false
        }
    }

    private static func edge(_ x: Float, _ z: Float, _ ax: Float, _ az: Float, _ bx: Float, _ bz: Float) -> Float {
        let (dx, dz) = (bx - ax, bz - az)
        let l = dx * dx + dz * dz
        let s = l > 0 ? min(1, max(0, ((x - ax) * dx + (z - az) * dz) / l)) : 0
        let (ex, ez) = (x - ax - dx * s, z - az - dz * s)
        return ex * ex + ez * ez
    }
}
