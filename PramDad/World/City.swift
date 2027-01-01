import SceneKit
import UIKit

/// The map round Dad: a ring of small tiles, the landmarks near them and the trees. Everything else is let go, so memory stays flat.
final class City {
    /// Every tile there is.
    static let map = Set(Places.read("tiles", [[Int]].self) ?? [])
    var reach = 2, trees = 26  // tiles each way: about 600 metres of London
    private static let tall: Set = ["elizabeth_tower", "st_pauls", "westminster_palace", "tower_bridge", "great_fire_monument"]

    private(set) var walls = Walls()
    static let level: Float = -5.2  // the river, in metres. The ground hides it everywhere else
    private let river = SCNNode()
    private let scene: SCNScene, grove: Grove, materials = Surface.city(), plain = Surface.stonework()
    private let queue = DispatchQueue(label: "tiles", qos: .userInitiated)
    private var tiles: [String: Tile] = [:], asked: Set<String> = [], marks: [String: SCNNode] = [:]

    init(_ scene: SCNScene) {
        self.scene = scene
        grove = Grove(scene.rootNode)
        let sheet = SCNPlane(width: 1700, height: 1700)
        sheet.materials = [Surface.water(UIColor(red: 0.37, green: 0.44, blue: 0.40, alpha: 1))]
        river.geometry = sheet
        river.simdEulerAngles = [-.pi / 2, 0, 0]
        river.castsShadow = false
        scene.rootNode.addChildNode(river)
    }

    func day(evening: Float, wet: Float, rich: Float) { Surface.day(materials, evening: evening, wet: wet, rich: rich) }
    var held: Int { tiles.count }
    var streets: [Street] { tiles.values.flatMap(\.streets) }

    /// Reads what is missing and drops what is far. `then` runs on the main thread when the last tile is in.
    func stream(_ at: Spot, all: Bool = false, then: (() -> Void)? = nil) {
        let ci = Int((at.x / 256).rounded(.down))
        let cj = Int((at.z / 256).rounded(.down))
        drop(ci, cj, all: all)
        river.simdPosition = [(Float(ci) + 0.5) * 256, City.level, (Float(cj) + 0.5) * 256]
        var want: [(Int, Int)] = []
        for i in -reach...reach { for j in -reach...reach { want.append((ci + i, cj + j)) } }
        want.sort { abs($0.0 - ci) + abs($0.1 - cj) < abs($1.0 - ci) + abs($1.1 - cj) }
        let new = want.filter { tiles[key($0.0, $0.1)] == nil && !asked.contains(key($0.0, $0.1)) }
        new.forEach { asked.insert(key($0.0, $0.1)) }
        let (materials, full) = (materials, reach > 1)
        // after another street has gone, its memory needs a moment to be given back. Two streets at once is the most the game ever holds
        let rest = new.count > 9 ? max(0, City.gone + 1.0 - CACurrentMediaTime()) : 0
        queue.asyncAfter(deadline: .now() + rest) { [weak self] in
            for (i, j) in new {
                autoreleasepool {
                    let tile = TileReader.read(i, j, materials: materials, full: full)
                    DispatchQueue.main.async { self?.add(tile, i, j) }
                }
            }
            DispatchQueue.main.async { then?() }
        }
        landmarks(at)
        plant(at)
    }

    /// Runs away from the main thread, then hands back the way to a goal.
    func trail(from at: Spot, to goal: Spot?, then: @escaping (Trail?) -> Void) {
        let walls = walls
        let roads = tiles.values.flatMap(\.streets).flatMap { s in
            zip(s.points, s.points.dropFirst()).map { Road($0.x, $0.y, $1.x, $1.y, width: s.width) }
        }
        queue.async {
            let trail = goal.map { Trail(goal: $0, walls: walls, from: at, roads: roads) }
            DispatchQueue.main.async { then(trail) }
        }
    }

    func bench(near at: Spot) -> Bool {
        let p = SIMD2(Float(at.x), Float(at.z))
        return tiles.values.contains { close($0, at, 12) && $0.benches.contains { simd_distance($0, p) < 5 } }
    }

    /// True over a pond or the river.
    func wet(_ p: Spot) -> Bool {
        let q = SIMD2(Float(p.x), Float(p.z))
        func side(_ a: SIMD2<Float>, _ b: SIMD2<Float>) -> Bool { (b.x - a.x) * (q.y - a.y) - (b.y - a.y) * (q.x - a.x) > 0 }
        for tile in tiles.values where close(tile, p, 40) {
            for k in stride(from: 0, to: tile.water.count - 2, by: 3) {
                let (a, b, c) = (tile.water[k], tile.water[k + 1], tile.water[k + 2])
                if side(a, b) == side(b, c), side(b, c) == side(c, a) { return true }
            }
        }
        return false
    }

    /// On a road, or within so many metres of one. It goes by the tarmac that is drawn, so what looks like a road is one.
    func inRoad(_ p: Spot, near: Float = 0) -> Bool {
        tiles.values.contains { close($0, p, Double(near) + 1) && $0.tarmac.holds(p, near: near) }
    }

    /// Within so many metres of a pond or the river.
    func byWater(_ p: Spot, near: Float) -> Bool {
        tiles.values.contains { close($0, p, Double(near) + 1) && $0.pool.holds(p, near: near) }
    }

    private static var gone = 0.0
    func clear() {
        if !tiles.isEmpty { City.gone = CACurrentMediaTime() }
        tiles.values.forEach(remove)
        tiles = [:]
        marks.values.forEach { $0.removeFromParentNode() }
        marks = [:]
        grove.clear()
        walls = Walls()
    }

    // MARK: inside

    private func key(_ i: Int, _ j: Int) -> String { "\(i),\(j)" }
    private func close(_ t: Tile, _ p: Spot, _ more: Double) -> Bool {
        abs(Double(t.i) * 256 + 128 - p.x) < 128 + more && abs(Double(t.j) * 256 + 128 - p.z) < 128 + more
    }

    private func add(_ tile: Tile?, _ i: Int, _ j: Int) {
        asked.remove(key(i, j))
        guard let tile else { return }
        tiles[key(i, j)] = tile
        scene.rootNode.addChildNode(tile.node)
        wall(tile)
    }

    private func remove(_ tile: Tile) {
        tile.node.removeFromParentNode()
        tile.node.geometry = nil
    }

    private func drop(_ ci: Int, _ cj: Int, all: Bool) {
        let edge = reach + (all ? 0 : 1)
        let far = tiles.filter { abs($0.value.i - ci) > edge || abs($0.value.j - cj) > edge }
        guard !far.isEmpty else { return }
        for (k, t) in far {
            remove(t)
            tiles[k] = nil
        }
        walls = Walls()
        tiles.values.forEach(wall)
    }

    private func wall(_ t: Tile) {
        for i in stride(from: 0, to: t.segs.count - 3, by: 4) {
            walls.add(t.segs[i], t.segs[i + 1], t.segs[i + 2], t.segs[i + 3])
        }
        // where the map ends, so does the walk
        let x = Float(t.i) * 256
        let z = Float(t.j) * 256
        if !City.map.contains([t.i - 1, t.j]) { walls.add(x + 4, z, x + 4, z + 256) }
        if !City.map.contains([t.i + 1, t.j]) { walls.add(x + 252, z, x + 252, z + 256) }
        if !City.map.contains([t.i, t.j - 1]) { walls.add(x, z + 4, x + 256, z + 4) }
        if !City.map.contains([t.i, t.j + 1]) { walls.add(x, z + 252, x + 256, z + 252) }
    }

    private func plant(_ at: Spot) {
        let me = SIMD2(Float(at.x), Float(at.z))
        grove.update(me, tiles.values.filter { close($0, at, 60) }.flatMap(\.trees), most: trees)
    }

    private func landmarks(_ at: Spot) {
        for m in Places.marks {
            let d = m.spot.far(at)
            let tall = City.tall.contains(m.id)
            if let up = marks[m.id] {
                guard d > (tall ? 900 : 560) else { continue }
                up.removeFromParentNode()
                up.childNodes.forEach { $0.geometry = nil }
                marks[m.id] = nil
            } else if d < (tall ? 760 : 420) {
                let holder = SCNNode()
                let plain = plain
                marks[m.id] = holder
                holder.simdPosition = [Float(m.spot.x), 0, Float(m.spot.z)]
                scene.rootNode.addChildNode(holder)
                queue.async {
                    let model = TileReader.model(m.id, plain)
                    DispatchQueue.main.async { if let model, holder.parent != nil { holder.addChildNode(model) } }
                }
            }
        }
    }
}
