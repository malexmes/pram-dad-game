import SceneKit
import UIKit

/// Draws an act (Core/Act.swift): the place, Dad, the baby, whoever else is about and all the small things. The act says where everything is.
final class ActScene {
    let scene = SCNScene(), camera = SCNNode(), months: Double
    private(set) var act: any Act, size: Float
    var hand = Hand(), paused = false, auto = false
    var onEvents: ([Acts.Event]) -> Void = { _ in }, onFrame: () -> Void = {}, onOver: () -> Void = {}
    private let dad: DadFigure, bea: BabyFigure, pram: PramFigure, episode: Int, stains: [String], who: String
    private var folk: [Int: Walker] = [:], things: [String: [SCNNode]] = [:]
    private var riding: Bool?, done = false, frozen = false, sick: Float = 0, since: Float = 0
    private var pulled: (face: String, left: Float) = ("", 0)
    private var last: CFTimeInterval = 0, link: CADisplayLink?, target: Proxy?

    private final class Proxy {
        let f: (CADisplayLink) -> Void
        init(_ f: @escaping (CADisplayLink) -> Void) { self.f = f }
        @objc func go(_ l: CADisplayLink) { f(l) }
    }

    /// Can be made away from the main thread. Everything the act will ever need is made here, so that nothing holds it up later.
    init(_ act: any Act, look: Look, episode: Int, months: Double, stains: [String]) {
        self.act = act
        self.episode = episode
        self.months = months
        self.stains = stains
        who = Family.id(look.baby)
        var seen = look
        seen.ahead = true
        dad = DadFigure(look: look, kit: episode - 1, stains: stains)
        bea = BabyFigure(look: look, months: months, feet: true)
        pram = PramFigure(look: seen, episode: episode)
        size = bea.size
        pram.open = true
        scene.rootNode.add(dad.root, bea.root, pram.root, camera)
        camera.camera = Light.camera(46, near: 0.1, far: 900)
        ground(act.set)
        light(act.set.late)
        rehearse()
    }

    // MARK: running
    func run() {
        guard link == nil else { return }
        last = 0
        for w in folk.values { w.root.isHidden = true }
        move(0.016)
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

    func tap(_ i: Int) {
        guard !paused, !done else { return }
        pass(act.tap(i))
    }
    private func pass(_ e: [Acts.Event]) {
        guard !e.isEmpty else { return }
        if let f = e.compactMap(Acts.face).first { pulled = f }
        onEvents(e)
    }
    /// Straight to the end of a scene with nothing to do in it.
    func skip() {
        guard !paused, !done else { return }
        done = true
        onOver()
    }
    private func step(_ l: CADisplayLink) {
        let dt = Float(last == 0 ? 0.016 : min(0.05, l.timestamp - last))
        last = l.timestamp
        guard !paused, !done else { return }
        if auto { help(dt) }
        let e = act.tick(dt, hand)
        pulled.left -= dt
        pass(e)
        move(dt)
        onFrame()
        if act.over {
            done = true
            onOver()
        }
    }
    /// The test player does what a good player would, ten times a second.
    private func help(_ dt: Float) {
        since += dt
        guard since > 0.1 else { return }
        since = 0
        switch act.best {
        case .tap(let i): tap(i)
        case .slide(let x): hand.x = x
        case .hold(let h): hand.down = h
        case .none: break
        }
    }

    // MARK: one moment
    private func move(_ dt: Float) {
        let f = act.frame
        let still = act.panel.still
        // a photograph: everybody gets where they were going at once, and stays there
        let d = still ? (frozen ? 0 : 0.35) : dt
        frozen = still
        SCNTransaction.begin()
        SCNTransaction.disableActions = true
        people(f, d)
        props(f)
        let v = Acts.view(f, act.panel, last: act is Finale)
        camera.camera?.fieldOfView = CGFloat(v.lens)
        camera.simdPosition = f.eye
        camera.simdLook(at: v.aim, up: [0, 1, 0], localFront: [0, 0, -1])
        SCNTransaction.commit()
    }
    private static func turn(_ way: Float, _ tip: Float, _ roll: Float = 0) -> simd_quatf {
        simd_quatf(angle: way, axis: [0, 1, 0]) * simd_quatf(angle: tip, axis: [1, 0, 0])
            * simd_quatf(angle: roll, axis: [0, 0, 1])
    }
    private func stand(_ n: SCNNode, _ p: Frame.Pose, spin: Float = 0) {
        n.simdPosition = [p.x, p.y, p.z]
        n.simdOrientation = ActScene.turn(p.way, p.tip) * simd_quatf(angle: spin, axis: [0, 1, 0])
        n.isHidden = p.hidden
    }
    private func people(_ f: Frame, _ dt: Float) {
        stand(dad.root, f.dad)
        dad.face = !f.face.isEmpty ? f.face : pulled.left > 0 ? pulled.face : ""
        dad.speed = f.dad.speed
        dad.act = f.dad.clip.isEmpty ? "idle" : f.dad.clip
        dad.mark(stains + [String](repeating: "carrot", count: f.stains))
        dad.tick(dt)
        pram.root.isHidden = f.pram == nil
        if let p = f.pram { stand(pram.root, p) }
        seat(f)
        bea.mood = BabyMood(rawValue: f.mood) ?? .happy
        bea.act = f.bea.clip.isEmpty ? nil : f.bea.clip
        bea.speed = f.bea.speed
        bea.gaze = f.gaze
        bea.tick(dt)
        pram.tick(dt, speed: 0)
        for w in folk.values { w.root.isHidden = true }
        for (i, p) in f.folk.enumerated() {
            let w = somebody(p.seed)
            w.root.isHidden = p.pose.hidden
            stand(w.root, p.pose)
            w.act = p.pose.clip
            w.pace = p.pose.speed > 0 ? p.pose.speed : w.own
            if (i + Int(sick * 60)) % 2 == 0 || dt > 0.1 { w.move(dt * (dt > 0.1 ? 1 : 2)) }
        }
        sick += dt
    }
    private func seat(_ f: Frame) {
        if riding != f.riding {
            riding = f.riding
            bea.root.removeFromParentNode()
            bea.root.simdOrientation = simd_quatf(angle: 0, axis: [0, 1, 0])
            if f.riding {
                pram.put(bea, episode: episode)
                bea.root.isHidden = false
            } else {
                bea.place = .feet
                scene.rootNode.addChildNode(bea.root)
            }
        }
        if !f.riding { stand(bea.root, f.bea, spin: f.spin) }
    }
    private func somebody(_ seed: Int) -> Walker {
        if let w = folk[seed] { return w }
        let w = Walker(seed, close: true)
        folk[seed] = w
        scene.rootNode.addChildNode(w.root)
        return w
    }

    // MARK: small things
    private func props(_ f: Frame) {
        var used: [String: Int] = [:]
        for p in f.props {
            let k = used[p.name, default: 0]
            used[p.name] = k + 1
            let n = thing(p.name, k)
            n.isHidden = false
            n.simdScale = [p.size, p.size, p.size]
            if p.on == .free {
                n.simdPosition = [p.x, p.y, p.z]
                n.simdOrientation = ActScene.turn(p.way, p.tip, p.roll)
                continue
            }
            let his = p.on == .dad
            guard let crown = his ? dad.crown : bea.crown else { continue }
            let s = his ? 1 : bea.size
            let head = his ? 1 : bea.headSize
            var off = simd_float4x4(ActScene.turn(p.way + (p.on == .crown ? f.gaze : 0), 0))
            if p.on == .mouth {
                off =
                    off * ActScene.shift([0, 0.075 * head, -(0.19 * head + p.z / s)])
                    * simd_float4x4(simd_quatf(angle: 1.9, axis: [1, 0, 0]))
            } else {
                off =
                    off * ActScene.shift([0, (his ? 0.155 : 0.205) * head, -0.01])
                    * simd_float4x4(simd_quatf(angle: .pi, axis: [0, 1, 0]))
            }
            off =
                off * simd_float4x4(simd_quatf(angle: p.roll, axis: [0, 0, 1]))
                * simd_float4x4(diagonal: SIMD4(SIMD3(repeating: p.size / s), 1))
            n.simdTransform = crown.simdWorldTransform * off
        }
        for (name, all) in things {
            for k in used[name, default: 0]..<max(all.count, used[name, default: 0]) { all[k].isHidden = true }
        }
    }
    private static func shift(_ v: SIMD3<Float>) -> simd_float4x4 {
        var m = matrix_identity_float4x4
        m.columns.3 = SIMD4(v, 1)
        return m
    }
    private func thing(_ name: String, _ k: Int) -> SCNNode {
        while things[name, default: []].count <= k {
            let n = ActScene.make(name)
            if name == "screen", let p = portrait() { n.addChildNode(p) }
            scene.rootNode.addChildNode(n)
            things[name, default: []].append(n)
        }
        return things[name, default: []][k]
    }
    /// Her own sleeping face, as big as the screen Dad has shared by mistake.
    private func portrait() -> SCNNode? {
        guard let i = UIImage(named: "face_baby_\(who)_asleep.jpg") else { return nil }
        let g = SCNPlane(width: 1.04, height: 0.78)
        let m = SCNMaterial()
        m.lightingModel = .lambert
        m.diffuse.contents = i
        // a square picture in the middle of a wide screen, with its plain edges carried on to the sides
        let wide = Float(1.04 / 0.78)
        var fit = SCNMatrix4MakeScale(wide, 1, 1)
        fit.m41 = (1 - wide) / 2
        m.diffuse.contentsTransform = fit
        m.diffuse.wrapS = .clamp
        m.diffuse.wrapT = .clamp
        m.multiply.contents = UIColor(white: 0.78, alpha: 1)  // daylight would bleach it
        g.firstMaterial = m
        let n = SCNNode(geometry: g)
        n.simdPosition = [0, 0.55, 0.03]
        return n
    }
    /// A name from Core/Bits.swift, or a model.
    static func make(_ name: String) -> SCNNode {
        let id = name.replacingOccurrences(of: "*", with: "")
        guard let bits = Bits.all[id] else { return TileReader.model(id, Surface.plain()) ?? SCNNode() }
        let n = SCNNode()
        for b in bits {
            let s: SCNNode
            switch b.kind {
            case .box: s = Shape.box(b.b, b.colour, b.a, round: CGFloat(min(0.02, min(b.b.x, min(b.b.y, b.b.z)) * 0.25)))
            case .ball: s = Shape.ball(b.b, b.colour, b.a)
            case .drum: s = Shape.drum(CGFloat(b.b.x), CGFloat(b.b.y), b.colour, b.a)
            case .rod: s = Shape.rod(b.a, b.b, b.turn.x, b.colour)
            case .wedge: s = Shape.wedge(b.b, b.colour, b.a)
            }
            if b.kind == .box || b.kind == .drum { s.simdEulerAngles = b.turn }
            n.addChildNode(s)
        }
        return n
    }

    // MARK: building it
    /// Plays the whole act once, very fast and out of sight, and makes everything it asks for.
    private func rehearse() {
        var a = act
        var h = Hand()
        var most: [String: Int] = [:]
        var faces: Set<String> = []
        for k in 0..<900 where !a.over {
            if k % 2 == 0 {
                switch a.best {
                case .tap(let i): _ = a.tap(i)
                case .slide(let x): h.x = x
                case .hold(let d): h.down = d
                case .none: break
                }
            }
            _ = a.tick(0.05, h)
            let f = a.frame
            var n: [String: Int] = [:]
            for p in f.props { n[p.name, default: 0] += 1 }
            for (i, c) in n { most[i] = max(most[i, default: 0], c) }
            for p in f.folk { _ = somebody(p.seed) }
            dad.face = f.face
            if faces.insert("\(f.mood) \(f.riding)").inserted {
                seat(f)
                bea.mood = BabyMood(rawValue: f.mood) ?? .happy
            }
        }
        for (i, c) in most { _ = thing(i, c - 1) }
        for face in ["glad", "wow"] where !(act is Finale) { dad.face = face }
        riding = nil
        for _ in 0..<8 { move(0.05) }  // everybody's already doing it when the page opens
        // all in the first picture, behind the loading page, so that nothing is made ready in the middle
        // (far off and out of the way, or a stranger stands in front of Dad for a moment)
        for n in things.values.joined() + folk.values.map(\.root) where n.isHidden {
            n.simdPosition = [0, 0, -75]
            n.isHidden = false
        }
    }
    private func ground(_ b: Backdrop) {
        func flat(_ picture: String, _ side: CGFloat, _ each: Float, _ z: Float, _ y: Float) {
            let g = SCNPlane(width: side, height: side)
            let m = Surface.picture(picture, rough: 0.95)
            if picture == "grass.jpg" { m.shaderModifiers = [.surface: "_surface.diffuse.rgb *= float3(2.4, 2.9, 1.7);"] }
            if b.ground == .stone { m.shaderModifiers = [.surface: "_surface.diffuse.rgb *= float3(1.18, 1.14, 1.06);"] }
            m.diffuse.contentsTransform = SCNMatrix4MakeScale(Float(side) / each, Float(side) / each, 1)
            g.firstMaterial = m
            let n = SCNNode(geometry: g)
            n.simdPosition = [0, y, z]
            n.simdEulerAngles.x = -.pi / 2
            scene.rootNode.addChildNode(n)
        }
        let side = b.pieces.contains { $0.id == "river" } ? 240 : CGFloat(max(240, (b.pieces.map { -$0.at.z }.max() ?? 0) * 2.2))
        // where there is a river, the ground stops at the wall
        let wall = b.pieces.contains { $0.id == "river" } ? b.pieces.first { $0.id == "wall" }?.at.z : nil
        flat(b.ground == .grass ? "grass.jpg" : "pave.jpg", side, b.ground == .grass ? 3 : 2.4, wall.map { 120 + $0 } ?? 0, 0)
        let small: Set = ["park_bench", "street_lamp", "cafe_set", "litter_bin"]
        for p in b.pieces {
            // a whole street of houses is drawn as one thing
            let n = (Bits.all[p.id]?.count ?? 0) > 20 ? ActScene.make(p.id).flattenedClone() : ActScene.make(p.id)
            n.simdPosition = p.at
            n.simdEulerAngles.y = p.way
            n.simdScale = [p.size, p.size, p.size]
            scene.rootNode.addChildNode(n)
        }
        let ease = Comfort.shared.ease
        for (i, t) in b.trees.enumerated() where ease.level < 2 || i % 2 == 0 {
            let n = Tree.real(t.kind)
            n.simdPosition = [t.x, 0, t.z]
            n.simdEulerAngles.y = Float(i) * 1.7
            n.simdScale = SIMD3(repeating: t.size)
            scene.rootNode.addChildNode(n)
        }
        // pictures of trees along the back, unless there is something better to look at
        guard b.pieces.allSatisfy({ small.contains($0.id) }) else { return }
        for i in 0..<15 {
            let h: Float = 11 + Float(i * 3 % 5) * 1.6
            let g = SCNPlane(width: CGFloat(h), height: CGFloat(h))
            g.firstMaterial = backs[i % 2]
            let n = SCNNode(geometry: g)
            n.simdPosition = [Float(i - 7) * 5.2, h / 2 - 0.2, -36 - Float(i * 5 % 4) * 2.5]
            n.castsShadow = false
            scene.rootNode.addChildNode(n)
        }
    }
    private let backs = ["park.png", "plane.png"].map { Surface.cutout($0, far: nil) }
    private func light(_ late: Bool) {
        let sun = SCNNode()
        let fill = SCNNode()
        let ease = Comfort.shared.ease
        sun.light = Light.sun(9)
        sun.light?.shadowMapSize = CGSize(width: ease.shadow, height: ease.shadow)
        sun.simdPosition = [-14, 20, 18]
        sun.simdLook(at: .zero, up: [0, 1, 0], localFront: [0, 0, -1])
        fill.light = SCNLight()
        fill.light?.type = .directional
        fill.light?.intensity = late ? 620 : 420
        fill.light?.color = UIColor(red: 1, green: 0.96, blue: 0.9, alpha: 1)
        fill.simdPosition = [3, 3, 10]
        fill.simdLook(at: [0, 1, 0], up: [0, 1, 0], localFront: [0, 0, -1])
        Light.apply(Light.mood(.sun, late: late), to: scene, sun: sun.light)
        scene.lightingEnvironment.intensity = late ? 1.5 : 1.3
        scene.rootNode.add(sun, fill)
    }
}
