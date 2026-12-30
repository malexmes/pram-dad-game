import Foundation

extension Green {
    /// What Dad can't walk through. Nobody walks in front of a swing.
    public static func walls() -> Walls {
        var walls = Walls()
        func ring(_ x: Float, _ z: Float, _ rx: Float, _ rz: Float, _ n: Int) {
            for i in 0..<n {
                let (a, b) = (Float(i) / Float(n) * 2 * .pi, Float(i + 1) / Float(n) * 2 * .pi)
                walls.add(x + sinf(a) * rx, z + cosf(a) * rz, x + sinf(b) * rx, z + cosf(b) * rz)
            }
        }
        ring(0, 0, 16.4, 14.4, 40)
        ring(0, -8.5, 2.45, 2.45, 16)
        ring(-9, -3, 1.05, 1.05, 10)
        ring(8.6, 1.4, 1.65, 1.65, 12)
        ring(5.2, 8.2, 0.65, 0.65, 8)
        ring(-0.4, 3.4, 1.0, 1.0, 10)
        ring(-1.9, 4.3, 0.75, 0.75, 8)
        ring(-4.7, 12.0, 0.6, 0.6, 8)
        for p in Green.grown { ring(Float(p.at.x), Float(p.at.z), 0.25, 0.25, 6) }
        walls.add(-1.6, -7.0, -3.0, -5.6)  // the steps
        walls.add(-2.1, -6.4, -2.9, -5.6)
        // the spout: both sides and the end
        walls.add(1.18, -7.05, 5.18, -4.2)
        walls.add(1.82, -7.95, 5.82, -5.1)
        walls.add(5.18, -4.2, 5.82, -5.1)
        walls.add(2.7, 8.2, 7.6, 8.2)  // the spoon
        for i in 0..<5 { walls.add(-9.4 + Float(i) * 1.05, 5.5, -9.4 + Float(i) * 1.05, 7.3) }  // the toast
        for (a, b, c, d) in [(Float(8.1), Float(-9.05), Float(12.1), Float(-9.05)), (8.1, -6.9, 12.1, -6.9)] {
            walls.add(a, b, c, d)
        }
        walls.add(8.1, -9.05, 8.1, -6.9)
        walls.add(12.1, -9.05, 12.1, -6.9)
        walls.add(-3.8, 12.5, -2.2, 12.5)  // the bench
        return walls
    }
}
