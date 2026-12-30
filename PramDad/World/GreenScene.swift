import SceneKit
import UIKit

/// Teapot Green in 3D: a giant's breakfast left out on a lawn, with a fence round it and children all over it. What happens is in Core/Green.swift.
final class GreenScene: Steered {
    let scene = SCNScene(), camera = SCNNode()
    var stick = CGPoint.zero { didSet { if stick != .zero { stirred = true } } }
    var dash = false, paused = false, calm = false
    private(set) var stirred = false, green: Green, frames = 0
    let walkOnly = true  // a quick walk is the most anybody does in here
    var onEvents: ([Green.Event]) -> Void = { _ in }
    private let dad: DadFigure, bea: BabyFigure, pram: PramFigure
    private var kids: [BabyFigure] = [], grown: [Walker] = [], parts: [SCNNode] = [], drive = Steer(), at = Spot(-0.4, 11.6)
    private var walls = Walls(), eye = SIMD3<Float>(-0.4, 3, 16), aim = SIMD3<Float>(0, 1, 9), was = false, bearing: Float = .pi
    private var last: CFTimeInterval = 0, link: CADisplayLink?, target: Proxy?

    private final class Proxy {
        let f: (CADisplayLink) -> Void
        init(_ f: @escaping (CADisplayLink) -> Void) { self.f = f }
        @objc func go(_ l: CADisplayLink) { f(l) }
    }

    init(look: Look, seed: UInt64) {
        let ease = Comfort.shared.ease
        green = Green(seed: seed, kids: [8, 7, 6, 5][ease.level])
        dad = DadFigure(look: look, kit: 6)
        bea = BabyFigure(look: look, months: 30, feet: true)
        pram = PramFigure(look: look, episode: 7)
        bea.mood = .happy
        for i in green.kids.indices {
            var l = Look()
            l.baby = look.baby + 1 + i
            l.hat = 1 + i % 5
            let c = BabyFigure(look: l, months: i % 3 == 0 ? 23 : 30, light: true, feet: true)
            c.mood = i % 4 == 2 ? .amazed : .happy
            let s = 1 + Float(i % 4) * 0.045
            c.root.simdScale = [s, s, s]
            kids.append(c)
            scene.rootNode.addChildNode(c.root)
        }
        for (i, p) in Green.grown.enumerated() {
            let w = Walker(i * 5 + 2)
            w.at = [Float(p.at.x), Float(p.at.z)]
            w.way = p.way
            w.act = p.clip
            grown.append(w)
            scene.rootNode.addChildNode(w.root)
        }
        scene.rootNode.add(dad.root, bea.root, pram.root, camera)
        toys()
        ground(ease)
        light(ease)
        fence()
        drive.heading = .pi
        camera.camera = Light.camera(50, near: 0.15, far: 400)
        move(0.016)
    }

    // MARK: running
    func run() {
        guard link == nil else { return }
        last = 0
        let p = Proxy { [weak self] in self?.step($0) }
        target = p
        let l = CADisplayLink(target: p, selector: #selector(Proxy.go))
        l.add(to: .main, forMode: .common)
        link = l
    }
    func stop() {
        link?.invalidate()
        link = nil
    }
    deinit { link?.invalidate() }
    /// The big button.
    func help() { onEvents(green.tap()) }

    private func step(_ l: CADisplayLink) {
        let dt = Float(last == 0 ? 0.016 : min(0.05, l.timestamp - last))
        last = l.timestamp
        if !paused { move(dt) }
    }
    private func move(_ dt: Float) {
        frames += 1
        let busy = green.mode == .act || green.mode == .off || green.mode == .over
        if busy {
            drive.speed = 0
        } else {
            drive.step(x: Float(stick.x), y: Float(stick.y), bearing: bearing, top: dash ? 2.5 : 1.7, dt: dt)
            let next = Spot(
                at.x + Double(sinf(drive.heading) * drive.speed * dt), at.z + Double(cosf(drive.heading) * drive.speed * dt))
            at = walls.slide(next, radius: 0.34).0
        }
        let events = green.tick(dt, me: at, way: drive.heading, speed: drive.speed)
        if busy {
            at = green.dad.spot
            drive.heading = green.dad.way
        }
        SCNTransaction.begin()
        SCNTransaction.disableActions = true
        show(dt)
        look(dt)
        SCNTransaction.commit()
        if !events.isEmpty { onEvents(events) }
    }
    private func show(_ dt: Float) {
        func stand(_ n: SCNNode, _ p: Green.Pose) {
            n.simdPosition = [p.x, p.y, p.z]
            n.simdOrientation = simd_quatf(angle: p.way, axis: [0, 1, 0]) * simd_quatf(angle: p.tip, axis: [1, 0, 0])
            n.isHidden = p.hidden
        }
        let d = green.dad
        stand(dad.root, d)
        let v = d.speed
        dad.speed = v
        dad.act = d.clip == "stand" && abs(v) > 0.12 ? (v > 2 ? "jog" : "stroll") : d.clip
        dad.tick(dt)
        stand(bea.root, green.bea)
        bea.speed = green.bea.speed
        bea.act = green.bea.clip
        bea.tick(dt)
        for (c, k) in zip(kids, green.kids) {
            stand(c.root, k.pose)
            c.speed = k.pose.speed
            c.act = k.pose.clip
            if !k.pose.hidden { c.tick(dt) }
            // nobody stands in front of the camera
            if hypotf(k.pose.x - eye.x, k.pose.z - eye.z) < 1.5 { c.root.isHidden = true }
        }
        for (i, w) in grown.enumerated() where (frames + i) % 2 == 0 { w.tick(dt * 2) }
        guard parts.count > 7 else { return }
        parts[1].simdScale = [1 + green.squash * 0.5, max(0.4, 1 - green.squash * 2.4), 1 + green.squash * 0.5]
        parts[2].simdEulerAngles.y = -green.lemon
        parts[3].simdEulerAngles.x = green.swing
        parts[4].simdEulerAngles.x = green.other
        parts[5].simdEulerAngles.z = green.tilt
        for (i, k) in [(6, Float(1)), (7, -0.8)] {
            parts[i].simdEulerAngles = [green.wobble * k, 0, green.wobble * 0.7]
            parts[i].simdScale = [1 - green.wobble * 0.5, 1 + green.wobble * k, 1 - green.wobble * 0.5]
        }
    }

    // MARK: the camera
    /// It turns to face her by itself, so up on the thumb stick always walks towards her. When Dad is helping, it comes round to see them both.
    private func look(_ dt: Float) {
        let close = green.mode == .act || green.mode == .off || green.mode == .over || green.near
        let me = SIMD3<Float>(green.dad.x, green.dad.y, green.dad.z)
        let to = green.target
        var want: SIMD3<Float>
        var see: SIMD3<Float>
        var k: Float = 2.8
        if close {
            let (angle, far) = view
            let b = green.bea.hidden ? me : SIMD3(green.bea.x, green.bea.y, green.bea.z)
            var mid = (me + b) / 2
            if green.turn.thing == .lemon && green.k == 2 { mid = [8.2, 0, 1.4] }
            want = mid + SIMD3(sinf(angle), 0, cosf(angle)) * far + [0, 1.55 + b.y * 0.35, 0]
            see = mid + [0, 0.78, 0]
        } else {
            let (x, z) = (Float(to.x) - me.x, Float(to.z) - me.z)
            if hypotf(x, z) > 2.2 { bearing += Steer.wrap(atan2f(x, z) - bearing) * min(1, dt * 1.9) }
            let f = SIMD3<Float>(sinf(bearing), 0, cosf(bearing))
            want = me - f * 4.5 + [0, 2.75, 0]
            see = me + f * 2.6 + [0, 0.85, 0]
            // over the top of the teapot and the toast, never through them
            for (c, r, high) in [
                (SIMD2<Float>(0, -8.5), Float(3.4), Float(5.4)), ([-7.3, 6.4], 3.4, 3.4), ([10.1, -8], 2.9, 4.4)
            ] {
                let d = simd_distance(SIMD2(want.x, want.z), c)
                if d < r + 1.5 { want.y = max(want.y, 2.75 + (high - 2.75) * min(1, (r + 1.5 - d) / 1.5)) }
            }
            k = 3.4
        }
        let cut = calm && close != was || frames < 2
        was = close
        eye += (want - eye) * (cut ? 1 : min(1, dt * k))
        aim += (see - aim) * (cut ? 1 : min(1, dt * (k + 1.4)))
        if close { bearing = atan2f(aim.x - eye.x, aim.z - eye.z) }
        camera.simdPosition = eye
        camera.simdLook(at: aim, up: [0, 1, 0], localFront: [0, 0, -1])
    }
    /// Where the camera stands for each thing: the way round from the two of them, and how far off.
    private var view: (Float, Float) {
        switch green.turn.thing {
        case .egg: (0.3, 3.7)
        case .toast: (0.3, 5.7)
        case .gate, .home: (.pi - 0.45, 3.9)
        case .teapot: green.k % 2 == 0 ? (-0.15, 4.4) : (0.1, 6.2)
        case .lemon: green.k == 2 ? (.pi - 0.15, 6.6) : (.pi + 0.5, 4.4)
        case .spoon: (.pi - 0.55, 4.6)
        case .jelly: green.k == 1 ? (.pi - 0.3, 4.5) : (1.2, 4.3)
        case .swing: (0.45, 4.7)
        }
    }

    // MARK: building it
    /// Reads tools/play/green.mjs's file. Each moving part turns round its own pivot.
    private func toys() {
        guard let d = Packed.open("green", "toy"), d.count > 8 else { return }
        parts = (0..<8).map { _ in SCNNode() }
        parts.forEach(scene.rootNode.addChildNode)
        var o = 8
        for _ in 0..<d.u32(4) {
            guard o + 40 <= d.count else { return }
            let part = d.u32(o)
            let f = (1...7).map { d.f32(o + $0 * 4) }
            let n = d.u32(o + 32)
            let m = d.u32(o + 36)
            let size = n * 24
            guard part < 8, o + 40 + size + m * 4 <= d.count else { return }
            let v = d.subdata(in: (o + 40)..<(o + 40 + size))
            let g = SCNGeometry(
                sources: [(SCNGeometrySource.Semantic.vertex, 0), (.normal, 12)].map {
                    SCNGeometrySource(
                        data: v, semantic: $0.0, vectorCount: n, usesFloatComponents: true, componentsPerVector: 3,
                        bytesPerComponent: 4, dataOffset: $0.1, dataStride: 24)
                },
                elements: [
                    SCNGeometryElement(
                        data: d.subdata(in: (o + 40 + size)..<(o + 40 + size + m * 4)), primitiveType: .triangles,
                        primitiveCount: m / 3, bytesPerIndex: 4)
                ])
            let paint = Surface.plain()
            paint.diffuse.contents = UIColor(red: CGFloat(f[1]), green: CGFloat(f[2]), blue: CGFloat(f[3]), alpha: 1)
            paint.roughness.contents = NSNumber(value: f[0])
            g.materials = [paint]
            parts[part].simdPosition = [f[4], f[5], f[6]]
            parts[part].addChildNode(SCNNode(geometry: g))
            o += 40 + size + m * 4
        }
    }
    private func ground(_ ease: Ease) {
        func flat(_ picture: String, _ w: CGFloat, _ l: CGFloat, _ each: Float, _ p: SIMD3<Float>) {
            let g = SCNPlane(width: w, height: l)
            let m = Surface.picture(picture, rough: 0.95)
            m.diffuse.contentsTransform = SCNMatrix4MakeScale(Float(w) / each, Float(l) / each, 1)
            g.firstMaterial = m
            let n = SCNNode(geometry: g)
            n.simdPosition = p
            n.simdEulerAngles.x = -.pi / 2
            scene.rootNode.addChildNode(n)
        }
        flat("grass.jpg", 190, 190, 3, [0, 0, 0])
        flat("pave.jpg", 3.2, 60, 2.4, [0, 0.02, 44.7])
        // real trees outside the fence, and pictures of trees behind those
        let count = [16, 13, 10, 7][ease.level]
        for i in 0..<count {
            let a = (Float(i) + 0.5) / Float(count) * 2 * .pi
            let r: Float = 23 + Float(i * 7 % 5) * 1.9
            guard abs(sinf(a) * r) > 5 || cosf(a) < 0 else { continue }  // not on the path
            let t = Tree.real([1, 2, 1, 0][i % 4])
            t.simdPosition = [sinf(a) * r, 0, cosf(a) * r]
            t.simdEulerAngles.y = Float(i) * 1.7
            t.simdScale = SIMD3(repeating: [0.62, 0.95, 0.7, 0.5][i % 4])
            scene.rootNode.addChildNode(t)
        }
        for i in 0..<44 {
            let a = Float(i) / 44 * 2 * .pi
            let r: Float = 46 + Float(i * 5 % 7) * 3
            let h: Float = 11 + Float(i * 3 % 5) * 1.6
            let g = SCNPlane(width: CGFloat(h), height: CGFloat(h))
            g.firstMaterial = backs[i % 2]
            let n = SCNNode(geometry: g)
            n.simdPosition = [sinf(a) * r, h / 2 - 0.2, cosf(a) * r]
            n.simdEulerAngles.y = a + .pi
            n.castsShadow = false
            scene.rootNode.addChildNode(n)
        }
        // the pram with its brake on, a seat for whoever gets there first, and the sign
        pram.cover.isHidden = true
        pram.root.simdPosition = [-4.7, 0, 12.0]
        pram.root.simdEulerAngles.y = 2.5
        if let bench = TileReader.model("park_bench", Surface.plain()) {
            bench.simdPosition = [-3.0, 0, 12.5]
            bench.simdEulerAngles.y = .pi
            scene.rootNode.addChildNode(bench)
        }
        for way in [Float(0), .pi] {
            let g = SCNPlane(width: 2.7, height: 0.5)
            let m = Surface.plain(double: false)
            m.diffuse.contents = GreenScene.sign()
            m.transparencyMode = .aOne
            g.firstMaterial = m
            let n = SCNNode(geometry: g)
            n.simdPosition = [0, 2.93, 14.5 + (way == 0 ? 0.085 : -0.085)]
            n.simdEulerAngles.y = way
            n.castsShadow = false
            scene.rootNode.addChildNode(n)
        }
    }
    private let backs = ["park.png", "plane.png"].map { Surface.cutout($0, far: nil) }
    private static func sign() -> UIImage {
        let f = UIGraphicsImageRendererFormat()
        f.scale = 1
        f.opaque = false
        return UIGraphicsImageRenderer(size: CGSize(width: 1080, height: 200), format: f).image { _ in
            let words = "Teapot Green" as NSString
            let a: [NSAttributedString.Key: Any] = [
                .font: UIFont(name: "BowlbyOne-Regular", size: 112) ?? .systemFont(ofSize: 112),
                .foregroundColor: UIColor(0x1f5f58)
            ]
            let s = words.size(withAttributes: a)
            words.draw(at: CGPoint(x: (1080 - s.width) / 2, y: (200 - s.height) / 2), withAttributes: a)
        }
    }
    private func light(_ ease: Ease) {
        let sun = SCNNode()
        let fill = SCNNode()
        sun.light = Light.sun(19)
        sun.light?.shadowMapSize = CGSize(width: ease.shadow, height: ease.shadow)
        sun.simdPosition = [-24, 42, 26]
        sun.simdLook(at: .zero, up: [0, 1, 0], localFront: [0, 0, -1])
        fill.light = SCNLight()
        fill.light?.type = .directional
        fill.light?.intensity = 260
        fill.simdPosition = [10, 8, -14]
        fill.simdLook(at: .zero, up: [0, 1, 0], localFront: [0, 0, -1])
        Light.apply(Light.mood(.sun, late: false), to: scene, sun: sun.light)
        scene.rootNode.add(sun, fill)
    }
    /// What Dad can't walk through. Nobody walks in front of a swing.
    private func fence() {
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
        walls.add(1.5, -7.5, 5.5, -4.65)  // the spout
        walls.add(2.7, 8.2, 7.6, 8.2)  // the spoon
        for i in 0..<5 { walls.add(-9.4 + Float(i) * 1.05, 5.5, -9.4 + Float(i) * 1.05, 7.3) }  // the toast
        for (a, b, c, d) in [(Float(8.1), Float(-9.05), Float(12.1), Float(-9.05)), (8.1, -6.9, 12.1, -6.9)] {
            walls.add(a, b, c, d)
        }
        walls.add(8.1, -9.05, 8.1, -6.9)
        walls.add(12.1, -9.05, 12.1, -6.9)
        walls.add(-3.8, 12.5, -2.2, 12.5)  // the bench
    }

    /// For the test player: the thumb it would need to get to where Dad should be.
    func steer() {
        guard green.mode != .act, !green.near else {
            stick = .zero
            return
        }
        let a = Steer.wrap(bearing - Green.ahead(at, green.target))
        stick = abs(a) > 2 ? CGPoint(x: a > 0 ? 1 : -1, y: 0) : CGPoint(x: CGFloat(sinf(a)), y: CGFloat(-cosf(a)))
    }
}

/// Anything the thumb stick and the quick button can move.
protocol Steered: AnyObject {
    var stick: CGPoint { get set }
    var dash: Bool { get set }
    var stirred: Bool { get }
    var walkOnly: Bool { get }
}
extension World: Steered {}
