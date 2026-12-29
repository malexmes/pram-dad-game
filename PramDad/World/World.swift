import SceneKit
import UIKit
import Combine

struct Places: Decodable {
    struct Stop: Decodable { let x: Double, z: Double, sx: Double, sz: Double, walk: Double }
    struct Halt: Decodable { let name: String, x: Double, z: Double, stepFree: String }
    let stops: [String: Stop], stations: [Halt], playgrounds: [[Double]], steps: [[Double]], lifts: [[Double]]
    struct Loo: Decodable { let x: Double, z: Double, change: String, access: String, checked: String }
    struct Loos: Decodable { let toilets: [Loo] }
    struct Mark: Decodable { let id: String, name: String, at: [Double]; var spot: Spot { Spot((at[1] + 0.1281) * cos(51.508 * .pi / 180) * 111320, -(at[0] - 51.508) * 111260) } }
    static func read<T: Decodable>(_ n: String, _ t: T.Type) -> T? { Bundle.main.url(forResource: n, withExtension: "json").flatMap { try? Data(contentsOf: $0) }.flatMap { try? JSONDecoder().decode(t, from: $0) } }
    static let all: Places = read("places-osm", Places.self) ?? Places(stops: [:], stations: [], playgrounds: [], steps: [], lifts: [])
    static let changing: [Spot] = (read("toilets-ccby", Loos.self)?.toilets ?? []).filter { $0.change == "yes" }.map { Spot($0.x, $0.z) }
    static let marks: [Mark] = read("landmarks", [Mark].self) ?? []
    static func table(from p: Spot) -> Spot? { changing.min { $0.far(p) < $1.far(p) } }
    /// Steps on the map near the straight line between two places. Facts, not guesses.
    static func steps(_ a: Spot, _ b: Spot) -> Int { let dx = b.x - a.x, dz = b.z - a.z, l = max(1, dx * dx + dz * dz); return all.steps.filter { s in let t = min(1, max(0, ((s[0] - a.x) * dx + (s[1] - a.z) * dz) / l)); return Spot(a.x + dx * t, a.z + dz * t).far(Spot(s[0], s[1])) < 25 }.reduce(0) { $0 + max(3, Int($1[4])) } }
    static func station(_ p: Spot) -> Halt? { all.stations.min { Spot($0.x, $0.z).far(p) < Spot($1.x, $1.z).far(p) } }
}

/// What the street tells the game.
enum StreetEvent { case trouble, arrived, cafe(String), sight(Int), bump, person, mark(Places.Mark), ready }

/// The open city. It holds a ring of small tiles round Dad and lets go of the rest, so memory stays flat however far he walks.
final class World: NSObject {
    let scene = SCNScene(), camera = SCNNode(), sun = SCNNode(), sky = SCNNode(); weak var view: SCNView?
    private(set) var dad: DadFigure, baby: BabyFigure, pram: PramFigure; let rig = SCNNode()
    private let materials = Surface.city(), model = Surface.plain(), queue = DispatchQueue(label: "tiles", qos: .userInitiated)
    private var tiles: [String: Tile] = [:], asked: Set<String> = [], walls = Walls(), marks: [String: SCNNode] = [:], people: [Walker] = [], cars: [Car] = [], arrows: [SCNNode] = [], sights: [(SCNNode, Spot)] = [], cart: (SCNNode, Spot, String)?, beacon: SCNNode?, rain: SCNParticleSystem?
    private(set) var trail: Trail?, at = Spot(0, 0), heading: Float = 0, speed: Float = 0
    var stick = CGPoint.zero, look: Float = 0, paused = false, hint = true, onEvent: ((StreetEvent) -> Void)?, metres = 0.0, seconds = 0.0, total = 250.0, arrived = false, troubled = false, visited = false, bumpWait: Float = 0, personWait: Float = 0, seenMarks: Set<String> = [], ready = false, close = false, wind: Float = 0, slow: Float = 1
    private var camAt = SIMD3<Float>(0, 4, 8), camLook = SIMD3<Float>(0, 1, 0), link: CADisplayLink?, clock: CFTimeInterval = 0, frame = 0
    static let reach = 2                       // tiles each way: about 600 metres of London
    private(set) var frames = 0, slowFrames = 0

    init(look l: Look, episode: Int, stains: [String]) {
        dad = DadFigure(look: l, kit: episode - 1, stains: stains); baby = BabyFigure(look: l, months: Story.episode(episode).months); pram = PramFigure(look: l, episode: episode); super.init()
        rig.add(dad.root, pram.root); dad.root.simdPosition = [0, 0, -0.92]; pram.put(baby, episode: episode); scene.rootNode.addChildNode(rig)
        let c = SCNCamera(); c.fieldOfView = 52; c.zNear = 0.2; c.zFar = 1500; c.wantsHDR = false; camera.camera = c; scene.rootNode.addChildNode(camera)
        let s = SCNLight(); s.type = .directional; s.intensity = 900; s.color = UIColor(red: 1, green: 0.95, blue: 0.84, alpha: 1); s.castsShadow = true; s.shadowMapSize = CGSize(width: 1536, height: 1536); s.shadowSampleCount = 4; s.shadowRadius = 3; s.shadowColor = UIColor(red: 0.12, green: 0.14, blue: 0.28, alpha: 0.42); s.orthographicScale = 34; s.zNear = 1; s.zFar = 220; s.automaticallyAdjustsShadowProjection = false; s.shadowMode = .forward; sun.light = s; sun.simdEulerAngles = [-0.86, 0.75, 0]; scene.rootNode.addChildNode(sun)
        let a = SCNLight(); a.type = .ambient; a.intensity = 520; a.color = UIColor(red: 0.80, green: 0.88, blue: 1, alpha: 1); let an = SCNNode(); an.light = a; scene.rootNode.addChildNode(an)
        weather(.sun)
    }
    /// The sky is a painted gradient. Distant streets fade into its lowest colour.
    func weather(_ w: Weather) {
        let (top, low): (Int, Int) = switch w { case .sun: (0x4fa3dc, 0xf7e6c8); case .cloud: (0x9fb9cb, 0xe6e4dc); case .rain: (0x7d93a6, 0xc6cdd0); case .wind: (0x6fb0d8, 0xe9e6da); case .cold: (0x9fc0e0, 0xf4e8ea) }
        let img = UIGraphicsImageRenderer(size: CGSize(width: 8, height: 512)).image { c in let g = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: [UIColor(top).cgColor, UIColor(low).cgColor, UIColor(low).cgColor] as CFArray, locations: [0, 0.52, 1])!; c.cgContext.drawLinearGradient(g, start: .zero, end: CGPoint(x: 0, y: 512), options: []) }
        scene.background.contents = img; scene.fogColor = UIColor(low); scene.fogStartDistance = 180; scene.fogEndDistance = 640; scene.fogDensityExponent = 1.3
        sun.light?.intensity = [.sun: 980, .cloud: 640, .rain: 480, .wind: 820, .cold: 860][w]!; sun.light?.shadowColor = UIColor(red: 0.12, green: 0.14, blue: 0.28, alpha: w == .rain ? 0.2 : w == .cloud ? 0.28 : 0.42); wind = w == .wind ? 1 : 0
        if let r = rain { camera.removeParticleSystem(r); rain = nil }
        if w == .rain { let p = SCNParticleSystem(); p.birthRate = 420; p.particleLifeSpan = 0.8; p.emitterShape = SCNBox(width: 14, height: 0.2, length: 14, chamferRadius: 0); p.birthLocation = .volume; p.particleVelocity = 15; p.emittingDirection = SCNVector3(0.06, -1, 0); p.particleSize = 0.012; p.stretchFactor = 0.03; p.particleColor = UIColor(white: 0.95, alpha: 0.75); p.isLightingEnabled = false; let n = SCNNode(); n.name = "rain"; n.simdPosition = [0, 6, 0]; scene.rootNode.childNode(withName: "rain", recursively: false)?.removeFromParentNode(); n.addParticleSystem(p); scene.rootNode.addChildNode(n); rain = p; pram.cover.isHidden = false } else { scene.rootNode.childNode(withName: "rain", recursively: false)?.removeFromParentNode(); pram.cover.isHidden = true }
    }

    // MARK: starting a street
    /// Goes to a place and builds what is round it. `goal` is nil when the player is free to wander.
    func go(to start: Spot, goal: Spot?, face: Spot? = nil) {
        at = start; arrived = false; troubled = false; visited = false; metres = 0; seconds = 0; speed = 0; ready = false; trail = nil; sights.forEach { $0.0.removeFromParentNode() }; sights = []; cart?.0.removeFromParentNode(); cart = nil; beacon?.removeFromParentNode(); beacon = nil
        people.forEach { $0.root.removeFromParentNode() }; people = []; cars.forEach { $0.node.removeFromParentNode() }; cars = []; let f = face ?? goal ?? Spot(start.x, start.z + 10); heading = Float(atan2(f.x - start.x, f.z - start.z)); place(); snap(); stream(all: true) { [weak self] in
            guard let self else { return }; let w = self.walls
            self.queue.async { let t = goal.map { Trail(goal: $0, walls: w) }; DispatchQueue.main.async { self.open(t) } } }
    }
    private func open(_ t: Trail?) {
        trail = t; ready = true; if let t { let b = Props.beacon(0xffc931); b.simdPosition = [Float(t.goal.x), 0.12, Float(t.goal.z)]; scene.rootNode.addChildNode(b); beacon = b; total = t.left(at) ?? 250; if let a = t.ahead(at, points: 3).last { heading = Float(atan2(a.x - at.x, a.z - at.z)) }
            let way = t.ahead(at, points: 200); if way.count > 20 { let k = Int(Double(way.count) * 0.42), a = way[k], b = way[min(way.count - 1, k + 2)], l = max(0.1, a.far(b)), side = Spot(a.x - (b.z - a.z) / l * 3.4, a.z + (b.x - a.x) / l * 3.4), p = walls.slide(side, radius: 1.5).0, name = Words.cafes[abs(Int(t.goal.x)) % Words.cafes.count], n = Props.cart(name); n.simdPosition = [Float(p.x), 0.12, Float(p.z)]; n.simdEulerAngles.y = Float(atan2(a.x - p.x, a.z - p.z)); scene.rootNode.addChildNode(n); cart = (n, p, name)
                for (i, q) in [0.14, 0.27, 0.55, 0.68, 0.80, 0.90].enumerated() { let j = min(way.count - 2, Int(Double(way.count) * q)), c = way[j], d = way[j + 1], m = max(0.1, c.far(d)), s = i % 2 == 0 ? 3.2 : -3.2, g = walls.slide(Spot(c.x - (d.z - c.z) / m * s, c.z + (d.x - c.x) / m * s), radius: 0.6).0, v = Props.sight(i + abs(Int(t.goal.z))); v.simdPosition = [Float(g.x), 0.12, Float(g.z)]; v.simdEulerAngles.y = Float(i); scene.rootNode.addChildNode(v); sights.append((v, g)) } } }
        for k in 0..<22 { people.append(Walker(k * 13 + 5)); scene.rootNode.addChildNode(people[k].root); respawn(people[k], near: true) }
        if arrows.isEmpty { for _ in 0..<7 { let a = Props.arrow(); arrows.append(a); scene.rootNode.addChildNode(a) } }; snap(); onEvent?(.ready)
    }
    private func place() { rig.simdPosition = [Float(at.x), 0.12, Float(at.z)]; rig.simdEulerAngles.y = heading }

    // MARK: streaming
    private func stream(all: Bool = false, then: (() -> Void)? = nil) {
        let ci = Int((at.x / 256).rounded(.down)), cj = Int((at.z / 256).rounded(.down)); var want: [(Int, Int)] = []
        for i in -World.reach...World.reach { for j in -World.reach...World.reach { want.append((ci + i, cj + j)) } }; want.sort { abs($0.0 - ci) + abs($0.1 - cj) < abs($1.0 - ci) + abs($1.1 - cj) }
        let keep = Set(want.map { "\($0.0),\($0.1)" }); var changed = false
        for (k, t) in tiles where !keep.contains(k) && (all || abs(t.i - ci) > World.reach + 1 || abs(t.j - cj) > World.reach + 1) { t.node.removeFromParentNode(); t.node.geometry = nil; tiles[k] = nil; changed = true }
        if changed { rewall() }
        let new = want.filter { tiles["\($0.0),\($0.1)"] == nil && !asked.contains("\($0.0),\($0.1)") }; new.forEach { asked.insert("\($0.0),\($0.1)") }; let mats = materials
        queue.async { for (i, j) in new { autoreleasepool { let t = TileReader.read(i, j, materials: mats); DispatchQueue.main.async { let k = "\(i),\(j)"; self.asked.remove(k); if let t { self.tiles[k] = t; self.scene.rootNode.addChildNode(t.node); self.add(t) } } } }; DispatchQueue.main.async { then?() } }
        for m in Places.marks { let d = m.spot.far(at), tall = ["shard", "bt_tower", "london_eye", "elizabeth_tower", "st_pauls", "city_towers", "gherkin", "walkie_talkie", "cheesegrater", "westminster_palace", "tower_bridge"].contains(m.id)
            if d < (tall ? 760 : 420), marks[m.id] == nil { let h = SCNNode(); marks[m.id] = h; h.simdPosition = [Float(m.spot.x), 0, Float(m.spot.z)]; scene.rootNode.addChildNode(h); let mat = model; queue.async { let n = TileReader.model(m.id, mat); DispatchQueue.main.async { if let n, h.parent != nil { h.addChildNode(n) } } } } else if d > (tall ? 900 : 560), let n = marks[m.id] { n.removeFromParentNode(); n.childNodes.forEach { $0.geometry = nil }; marks[m.id] = nil } }
    }
    private func add(_ t: Tile) { var i = 0; while i < t.segs.count { walls.add(t.segs[i], t.segs[i + 1], t.segs[i + 2], t.segs[i + 3]); i += 4 } }
    private func rewall() { walls = Walls(); tiles.values.forEach(add) }
    var nearBench: Bool { let p = SIMD2<Float>(Float(at.x), Float(at.z)); return tiles.values.contains { abs(Double($0.i) * 256 + 128 - at.x) < 140 && abs(Double($0.j) * 256 + 128 - at.z) < 140 && $0.benches.contains { simd_distance($0, p) < 5 } } || (cart.map { $0.1.far(at) < 6 } ?? false) || (trail.map { $0.goal.far(at) < 8 } ?? false) }
    var tilesHeld: Int { tiles.count }
    func letGo() { stop(); tiles.values.forEach { $0.node.removeFromParentNode(); $0.node.geometry = nil }; tiles = [:]; marks.values.forEach { $0.removeFromParentNode() }; marks = [:]; walls = Walls(); trail = nil; view?.scene = nil }

    // MARK: every frame
    func run() { guard link == nil else { return }; clock = 0; let l = CADisplayLink(target: self, selector: #selector(step)); l.preferredFrameRateRange = CAFrameRateRange(minimum: 30, maximum: 60, preferred: 60); l.add(to: .main, forMode: .common); link = l }
    func stop() { link?.invalidate(); link = nil }
    @objc private func step(_ l: CADisplayLink) { let dt = clock == 0 ? 1 / 60 : l.timestamp - clock; clock = l.timestamp; frames += 1; if dt > 0.036 { slowFrames += 1 }; SCNTransaction.begin(); SCNTransaction.disableActions = true; tick(Float(min(0.05, dt))); SCNTransaction.commit() }

    func tick(_ dt: Float) {
        frame += 1; let free = ready && !paused; var want = Float(min(1, hypot(stick.x, stick.y))); if want < 0.12 || !free { want = 0 }
        if want > 0 { let base = atan2f(camLook.x - camAt.x, camLook.z - camAt.z), a = base - atan2f(Float(stick.x), Float(-stick.y)); var d = a - heading; while d > .pi { d -= 2 * .pi }; while d < -.pi { d += 2 * .pi }; heading += d * min(1, dt * (abs(d) > 2 ? 3.2 : 4.4)); if abs(d) > 1.6 { want *= 0.35 } }
        let top: Float = 3.7 * slow * (dad.tired > 0.75 ? 0.82 : 1); speed += (want * top - speed) * min(1, dt * 5); if speed < 0.03 { speed = 0 }
        if speed > 0 { let was = at, n = Spot(at.x + Double(sinf(heading) * speed * dt), at.z + Double(cosf(heading) * speed * dt)), nose = Spot(n.x + Double(sinf(heading)) * 0.35, n.z + Double(cosf(heading)) * 0.35); let (s, hit) = walls.slide(nose, radius: 0.62); at = Spot(s.x - Double(sinf(heading)) * 0.35, s.z - Double(cosf(heading)) * 0.35); if at.far(was) > Double(speed * dt) * 1.6 + 0.05 { let k = Double(speed * dt) * 1.5 / at.far(was); at = Spot(was.x + (at.x - was.x) * k, was.z + (at.z - was.z) * k) }
            metres += was.far(at); bumpWait -= dt; if hit && speed > 2.2 && bumpWait < 0 && was.far(at) < Double(speed * dt) * 0.4 { bumpWait = 2.5; speed *= 0.3; pram.knock(); dad.startled = 0.8; onEvent?(.bump) } }
        if free { seconds += Double(dt) }
        place(); dad.speed = speed; dad.tick(dt); baby.tick(dt); pram.tick(dt, speed: speed); if free { events(dt) }; crowd(dt); traffic(dt); follow(dt)
        if frame % 20 == 0 { stream() }; if frame % 6 == 0 { showWay() }
        if let b = beacon { b.simdEulerAngles.y += dt; b.simdScale = [1, 1 + 0.03 * sinf(Float(frame) * 0.05), 1] }
        for (i, s) in sights.enumerated() { s.0.simdPosition.y = 0.12 + abs(sinf(Float(frame) * 0.05 + Float(i))) * 0.05 }
        sun.simdPosition = [Float(at.x) + 52, 88, Float(at.z) + 56]; if let r = scene.rootNode.childNode(withName: "rain", recursively: false) { r.simdPosition = [Float(at.x) + sinf(heading) * 3, 9, Float(at.z) + cosf(heading) * 3] }
    }
    private func events(_ dt: Float) {
        personWait -= dt
        if let t = trail { let left = t.left(at) ?? total; if !troubled && left < total * 0.62 && metres > 45 { troubled = true; onEvent?(.trouble) }; if !arrived && t.goal.far(at) < 4 { arrived = true; onEvent?(.arrived) } }
        if let c = cart, !visited, c.1.far(at) < 2.9 { visited = true; onEvent?(.cafe(c.2)) }
        if let c = cart, visited, c.1.far(at) > 9 { visited = false }
        for i in sights.indices.reversed() where sights[i].1.far(at) < 3.4 { let n = sights.remove(at: i).0; onEvent?(.sight(i)); n.runAction(.sequence([.group([.moveBy(x: 0, y: 2.2, z: 0, duration: 0.6), .fadeOut(duration: 0.6)]), .removeFromParentNode()])) }
        if frame % 30 == 0 { for m in Places.marks where !seenMarks.contains(m.id) && m.spot.far(at) < 75 { seenMarks.insert(m.id); onEvent?(.mark(m)); break } }
    }
    /// Puts Dad in front of the way ahead and shows the next few metres of it.
    private func showWay() { let pts = hint && ready ? trail?.ahead(at, points: arrows.count + 1, every: 3.4) ?? [] : []; for (i, a) in arrows.enumerated() { guard i + 1 < pts.count else { a.isHidden = true; continue }; a.isHidden = i == 0; let p = pts[i], q = pts[i + 1]; a.simdPosition = [Float(p.x), 0.17, Float(p.z)]; a.simdEulerAngles.y = Float(atan2(q.x - p.x, q.z - p.z)); a.opacity = CGFloat(0.95 - Float(i) * 0.11) } }
    func steer() { // used by the automatic player that tests every build
        guard let t = trail, let p = t.ahead(at, points: 3, every: 2).last else { stick = .zero; return }; let base = atan2f(camLook.x - camAt.x, camLook.z - camAt.z), a = Float(atan2(p.x - at.x, p.z - at.z)) - base; stick = CGPoint(x: CGFloat(-sinf(a)), y: CGFloat(-cosf(a))) }

    private func snap() { let f = SIMD3<Float>(sinf(heading), 0, cosf(heading)), p = SIMD3<Float>(Float(at.x), 0.12, Float(at.z)); camAt = p - f * 6.2 + [0, 3.5, 0]; camLook = p + f * 2.5 + [0, 1.25, 0]; camera.simdPosition = camAt; camera.simdLook(at: camLook, up: [0, 1, 0], localFront: [0, 0, -1]) }
    private func follow(_ dt: Float) {
        let p = SIMD3<Float>(Float(at.x), 0.12, Float(at.z)), y = heading + look, f = SIMD3<Float>(sinf(y), 0, cosf(y)); var a: SIMD3<Float>, l: SIMD3<Float>, k: Float
        if close { let s = SIMD3<Float>(sinf(heading + 0.5), 0, cosf(heading + 0.5)); a = p + s * 2.15 + [0, 1.75, 0]; l = p + [0, 0.98, 0]; k = 3.2 } else { a = p - f * 6.0 + [0, 3.45, 0]; l = p + f * 2.6 + [0, 1.3, 0]; k = 2.6
            // come closer rather than look through a house
            let o = Spot(Double(p.x), Double(p.z)); for q in stride(from: Float(1.5), through: 6.0, by: 0.5) { let c = Spot(Double(p.x - f.x * q), Double(p.z - f.z * q)); if walls.slide(c, radius: 0.3).1 && q > 1.4 { let m = max(2.0, q - 0.4); a = p - f * m + [0, 2.1 + (6 - m) * 0.42 + 0.5, 0]; break }; _ = o } }
        camAt += (a - camAt) * min(1, dt * k); camLook += (l - camLook) * min(1, dt * (k + 2.4)); camera.simdPosition = camAt; camera.simdLook(at: camLook, up: [0, 1, 0], localFront: [0, 0, -1]); if want0 { look *= max(0, 1 - dt * 1.4) }
    }
    private var want0: Bool { speed > 0.4 }

    // MARK: people and traffic
    private func respawn(_ w: Walker, near: Bool = false) { for _ in 0..<14 { let a = Float.random(in: near ? 0...6.28 : heading - 1.0...heading + 1.0), r = Float.random(in: near ? 9...48 : 34...52), p = Spot(at.x + Double(sinf(a) * r), at.z + Double(cosf(a) * r)); if !walls.slide(p, radius: 0.9).1 && !inRoad(p) { w.at = [Float(p.x), Float(p.z)]; w.way = Float.random(in: 0...6.28); w.pace = Float.random(in: 0.9...1.6); w.stop = Int.random(in: 0..<6) == 0 ? 8 : 0; w.root.simdPosition = [w.at.x, 0.12, w.at.y]; return } }; w.at = [Float(at.x) + 200, Float(at.z)] }
    private func inRoad(_ p: Spot) -> Bool { let q = SIMD2<Float>(Float(p.x), Float(p.z)); for t in tiles.values where abs(Double(t.i) * 256 + 128 - p.x) < 200 && abs(Double(t.j) * 256 + 128 - p.z) < 200 { for s in t.streets { for k in 1..<max(1, s.points.count) { let a = s.points[k - 1], d = s.points[k] - a, l = simd_length_squared(d); if l > 0, simd_distance(a + d * min(1, max(0, simd_dot(q - a, d) / l)), q) < s.width / 2 { return true } } } }; return false }
    private func crowd(_ dt: Float) {
        let me = SIMD2<Float>(Float(at.x), Float(at.z))
        for (i, w) in people.enumerated() { let d = w.at - me, L = simd_length(d); if L > 58 { if (frame + i) % 8 == 0 { respawn(w) }; continue }; w.stop = max(0, w.stop - dt); w.said -= dt; w.tick(dt)
            if (frame + i * 3) % 40 == 0 { w.turn = Float.random(in: -0.5...0.5) }; w.way += w.turn * dt
            if w.stop <= 0 { let f = SIMD2<Float>(sinf(w.way), cosf(w.way)), n = w.at + f * w.pace * dt; if (frame + i) % 3 == 0 { let (_, hit) = walls.slide(Spot(Double(n.x + f.x * 0.8), Double(n.y + f.y * 0.8)), radius: 0.4); if hit || ((frame + i) % 24 == 0 && inRoad(Spot(Double(n.x + f.x * 1.2), Double(n.y + f.y * 1.2)))) { w.way += 1.9 } }; w.at = n }
            if L < 1.25 && L > 0.01 { w.at += d / L * (1.25 - L); w.way = atan2f(d.x, d.y); if speed > 1.5 && personWait < 0 { personWait = 5; w.stop = 1.2; dad.startled = 0.5; onEvent?(.person) } } }
    }
    private struct Car { let node: SCNNode, long: Float; var street: Street, s: Float, dir: Int, v: Float, top: Float }
    private func traffic(_ dt: Float) {
        let me = SIMD2<Float>(Float(at.x), Float(at.z)); if ready && cars.count < 9 && frame % 24 == 0 { let near = tiles.values.flatMap(\.streets).filter { $0.points.count > 1 && $0.width >= 5.5 && { let d = simd_distance($0, me); return d > 45 && d < 150 }($0.points[0]) }; if let s = near.randomElement() { let bus = s.width > 6.5 && cars.filter { $0.long > 8 }.count < 3, n = bus ? (World.bus?.clone() ?? Props.car(0xc8402f)) : Props.car([0x35506b, 0xe8e4da, 0x2f3338, 0x8f2f2f, 0x6f8f7f].randomElement()!); scene.rootNode.addChildNode(n); cars.append(Car(node: n, long: bus ? 9 : 4, street: s, s: 0, dir: 1, v: 5, top: bus ? 6 : 7.5)) } }
        for i in cars.indices.reversed() { var c = cars[i]; let p = c.street.points; var total: Float = 0; for k in 1..<p.count { total += simd_distance(p[k], p[k - 1]) }
            var s = c.dir > 0 ? c.s : total - c.s, a = p[0], b = p[1]; for k in 1..<p.count { let l = simd_distance(p[k], p[k - 1]); a = p[k - 1]; b = p[k]; if s <= l || k == p.count - 1 { break }; s -= l }
            let l = max(0.01, simd_distance(a, b)), d = (b - a) / l * Float(c.dir), pos = a + (b - a) / l * min(l, max(0, s)), off: Float = c.street.one ? 0 : min(2.4, c.street.width / 4), q = pos + SIMD2<Float>(d.y, -d.x) * off, to = me - q, ahead = simd_dot(to, d), side = abs(simd_dot(to, SIMD2(d.y, -d.x)))
            var want = c.top; if ahead > 0 && ahead < 16 && side < 3.2 { want = 0 }; for (j, o) in cars.enumerated() where j != i { let e = SIMD2(o.node.simdPosition.x, o.node.simdPosition.z) - q, f = simd_dot(e, d); if f > 0 && f < c.long / 2 + o.long / 2 + 3 && abs(simd_dot(e, SIMD2(d.y, -d.x))) < 1.8 { want = 0 } }
            c.v += (want - c.v) * min(1, dt * (want < c.v ? 4 : 1)); c.s += c.v * dt; let yaw = atan2f(d.x, d.y); if c.node.simdPosition == .zero { c.node.simdEulerAngles.y = yaw } else { var t = yaw - c.node.simdEulerAngles.y; while t > .pi { t -= 2 * .pi }; while t < -.pi { t += 2 * .pi }; c.node.simdEulerAngles.y += t * min(1, dt * 5) }; c.node.simdPosition = [q.x, 0.0, q.y]
            if c.s >= total { let end = c.dir > 0 ? c.street.b : c.street.a; let next = tiles.values.flatMap(\.streets).filter { $0.points.count > 1 && ($0.a == end || ($0.b == end && !$0.one)) && !($0.a == c.street.a && $0.b == c.street.b) }; if let n = next.randomElement() { c.dir = n.a == end ? 1 : -1; c.street = n; c.s = 0 } else { c.node.removeFromParentNode(); cars.remove(at: i); continue } }
            if simd_distance(q, me) > 190 { c.node.removeFromParentNode(); cars.remove(at: i); continue }; cars[i] = c }
    }
    private static let bus: SCNNode? = { let m = Surface.plain(); guard let n = TileReader.model("routemaster", m) else { return nil }; let r = SCNNode(); n.simdEulerAngles.y = .pi; r.addChildNode(n); return r }()
}
