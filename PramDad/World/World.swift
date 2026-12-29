import SceneKit

/// What the street tells the game.
enum StreetEvent {
    case trouble, arrived, cafe
    case sight(Int)
    case bump, person, road
    case nearly(Int)
    case puzzled, fundraiser
    case mark(Places.Mark)
    case ready
    case eased(Int)
}

/// The open city, with Dad, the pram and the baby in it. The parts do the work; this keeps them in step.
final class World: NSObject {
    let scene = SCNScene(), chase = ChaseCamera()
    weak var view: SCNView?
    let dad: DadFigure, baby: BabyFigure, pram: PramFigure
    var onEvent: ((StreetEvent) -> Void)?

    // what the player does
    var stick = CGPoint.zero, paused = false, hint = true
    var look: Float {
        get { chase.look }
        set { chase.look = newValue }
    }
    var close: Bool {
        get { chase.close }
        set {
            chase.close = newValue
            pram.open = newValue
        }
    }

    /// Set this before `go`, and there is a corner shop at the goal.
    var shop: Bool {
        get { props.shop }
        set { props.shop = newValue }
    }

    // where everybody is
    private(set) var trail: Trail?, at = Spot(0, 0), heading: Float = 0, speed: Float = 0, ready = false
    var metres = 0.0, seconds = 0.0, total = 250.0, troubled = false
    private var arrived = false, visited = false, seen: Set<String> = [], bumpWait: Float = 0, personWait: Float = 0,
        kerb: Float = 0, roadWait: Float = 0

    private let rig = SCNNode(), sun = SCNNode(), city: City, crowd: Crowd, traffic: Traffic, props: StreetSet, rain: Rain,
        regulars: Regulars
    private let episode: Int
    private var wet = false, covered = false  // put back after the look round
    private var ease = Ease(level: 0)
    private var glances = 0  // looks left to take before the street is shown
    private var link: CADisplayLink?, clock: CFTimeInterval = 0, frame = 0
    private(set) var frames = 0, slowFrames = 0

    init(look l: Look, episode: Int, stains: [String]) {
        let root = scene.rootNode
        self.episode = episode
        dad = DadFigure(look: l, kit: episode - 1, stains: stains)
        baby = BabyFigure(look: l, months: Story.episode(episode).months)
        pram = PramFigure(look: l, episode: episode)
        city = City(scene)
        crowd = Crowd(root, city)
        traffic = Traffic(root, city)
        props = StreetSet(root)
        rain = Rain(root)
        regulars = Regulars(root, city)
        super.init()
        rig.add(dad.root, pram.root)
        dad.root.simdPosition = [0, 0, PramFigure.reach]
        pram.put(baby, episode: episode)
        sun.light = Light.sun(34)
        sun.simdEulerAngles = [-0.86, 0.75, 0]
        root.add(rig, chase.node, sun)
        chase.over = pram.cot
        weather(.sun)
    }

    var nearBench: Bool {
        city.bench(near: at) || (props.cart.map { $0.far(at) < 6 } ?? false) || (trail.map { $0.goal.far(at) < 8 } ?? false)
    }
    var tilesHeld: Int { city.held }
    private var spot: SIMD3<Float> { [Float(at.x), 0.12, Float(at.z)] }

    func weather(_ w: Weather, late: Bool = false) {
        Light.apply(Light.mood(w, late: late), to: scene, sun: sun.light)
        scene.fogDensityExponent = 1.3
        wet = w == .rain
        mist()
        rain.set(wet)
        pram.cover.isHidden = w != .rain
    }

    /// The mist comes in with the edge of the map, so that nobody sees London being put away.
    private func mist() {
        let near = ease.reach < 2
        scene.fogStartDistance = near ? 80 : wet ? 90 : 170
        scene.fogEndDistance = near ? 270 : wet ? 460 : 640
    }

    /// Draws a little less when the phone is hot, short of memory or old, and a little more when it has recovered.
    private func comfort(_ seconds: Double) {
        Comfort.shared.check(seconds)
        let new = Comfort.shared.ease
        guard new != ease else { return }
        let less = new.reach < ease.reach
        ease = new
        (city.reach, city.trees, traffic.most) = (ease.reach, ease.trees, ease.cars)
        crowd.thin(max(1, ease.people - regulars.count), round: at)
        sun.light?.shadowMapSize = CGSize(width: ease.shadow, height: ease.shadow)
        view?.preferredFramesPerSecond = ease.frames
        pace()
        mist()
        if less && trail != nil { city.stream(at, all: true) }
        onEvent?(.eased(ease.level))
    }
    private func pace() {
        let f = Float(ease.frames)
        link?.preferredFrameRateRange = CAFrameRateRange(minimum: min(30, f), maximum: f, preferred: f)
    }

    // MARK: starting a street

    /// Goes to a place and builds what is round it. `goal` is nil when the player is free to wander.
    func go(to start: Spot, goal: Spot?, face: Spot? = nil) {
        (at, trail, ready, arrived, visited, troubled) = (start, nil, false, false, false, false)
        (metres, seconds, speed, glances) = (0, 0, 0, 0)
        comfort(0)
        props.clear()
        crowd.clear()
        traffic.clear()
        regulars.clear()
        let f = face ?? goal ?? Spot(start.x, start.z + 10)
        heading = Float(atan2(f.x - start.x, f.z - start.z))
        settle()
        city.stream(at, all: true) { [weak self] in self?.city.trail(from: start, to: goal) { self?.open($0) } }
    }

    private func open(_ t: Trail?) {
        trail = t
        if let t {
            total = t.left(at) ?? 250
            if let a = t.ahead(at, points: 3).last { heading = Float(atan2(a.x - at.x, a.z - at.z)) }
            props.dress(t, from: at, walls: city.walls)
            regulars.dress(t, from: at)
        }
        crowd.fill(ease.people - regulars.count, round: at)
        city.stream(at)
        settle()
        covered = !pram.cover.isHidden
        glances = World.looks
    }

    // MARK: looking round first

    private static let looks = 48  // four ways, twice, six frames each

    /// Behind the loading screen the camera looks all round once. iOS gets everything ready to draw then, and not in the middle of a walk.
    private func glance() {
        let done = World.looks - glances
        if done % 6 == 0 {
            let turn = Float(done / 6) * .pi / 2
            props.ghost(done >= World.looks / 2)
            pram.open = done >= World.looks / 2
            pram.cover.isHidden = done < World.looks / 2
            if done == 0 { rain.set(true) }
            regulars.rehearse(at, true)
            chase.node.simdPosition = spot + [sinf(turn) * 4, 2.2, cosf(turn) * 4]
            chase.node.simdEulerAngles = [0, turn, 0]
        }
        glances -= 1
        guard glances == 0 else { return }
        props.ghost(false)
        regulars.rehearse(at, false)
        pram.open = chase.close
        pram.cover.isHidden = !covered
        if !wet { rain.set(false) }
        settle()
        ready = true
        onEvent?(.ready)
    }

    private func settle() {
        place()
        chase.snap(spot, heading)
    }

    private func place() {
        rig.simdPosition = spot
        rig.simdEulerAngles.y = heading
    }

    /// The older baby walks beside the pram, until her legs say otherwise.
    func walks(_ yes: Bool) {
        guard episode >= 5, (baby.place == .feet) != yes else { return }
        if yes {
            baby.root.removeFromParentNode()
            baby.place = .feet
            baby.root.simdEulerAngles = .zero
            baby.root.simdPosition = [0.62, 0, -0.55]
            rig.addChildNode(baby.root)
        } else {
            baby.root.removeFromParentNode()
            pram.put(baby, episode: episode)
        }
    }

    func letGo() {
        stop()
        props.clear()
        crowd.clear()
        traffic.clear()
        city.clear()
        trail = nil
        view?.scene = nil
        Body.forget()
    }

    // MARK: every frame

    func run() {
        guard link == nil else { return }
        clock = 0
        let l = CADisplayLink(target: self, selector: #selector(step))
        l.add(to: .main, forMode: .common)
        link = l
        pace()
        view?.rendersContinuously = true
    }
    func stop() {
        link?.invalidate()
        link = nil
        view?.rendersContinuously = false  // no drawing, and no battery, while nobody is looking
    }

    @objc private func step(_ l: CADisplayLink) {
        let dt = clock == 0 ? 1 / 60 : l.timestamp - clock
        clock = l.timestamp
        frames += 1
        if dt > 0.036 { slowFrames += 1 }
        SCNTransaction.begin()
        SCNTransaction.disableActions = true
        tick(Float(min(0.05, dt)))
        SCNTransaction.commit()
    }

    private func tick(_ dt: Float) {
        frame += 1
        move(dt)
        place()
        (dad.speed, baby.speed) = (speed, speed)
        dad.tick(dt)
        baby.tick(dt)
        pram.tick(dt, speed: speed)
        props.tick(dt)
        if ready || glances > 0 {
            if ready && !paused {
                seconds += Double(dt)
                events(dt)
                chase.aside = regulars.show
                if let e = regulars.tick(dt, me: at, heading: heading, speed: speed, eye: chase.node.simdPosition) {
                    if case .nearly = e { dad.startled = 0.8 }
                    onEvent?(e)
                }
            }
            personWait -= dt
            if crowd.tick(dt, me: at, heading: heading, speed: speed, eye: chase.node.simdPosition) && personWait < 0 && ready
                && !paused
            {
                personWait = 5
                dad.startled = 0.5
                onEvent?(.person)
            }
            traffic.tick(dt, me: at, eye: chase.node.simdPosition)
        }
        if glances > 0 { glance() } else { chase.follow(spot, heading, moving: speed > 0.4, walls: city.walls, dt) }
        if frame % 20 == 0 { city.stream(at) }
        if frame % 120 == 0 { comfort(120 / Double(ease.frames)) }
        if frame % 6 == 0 { props.point(hint && ready ? trail?.ahead(at, points: props.ahead, every: 3.4) ?? [] : []) }
        sun.simdPosition = [Float(at.x) + 52, 88, Float(at.z) + 56]
        let eye = chase.node.simdPosition  // ahead of the lens, so that no drop is as big as a lamp post
        rain.follow(Spot(Double(eye.x), Double(eye.z)), chase.bearing)
    }

    private func move(_ dt: Float) {
        var want = Float(min(1, hypot(stick.x, stick.y)))
        if want < 0.12 || !ready || paused { want = 0 }
        if want > 0 {
            var d = (chase.bearing - atan2f(Float(stick.x), Float(-stick.y)) - heading).truncatingRemainder(dividingBy: 2 * .pi)
            if d > .pi { d -= 2 * .pi } else if d < -.pi { d += 2 * .pi }
            heading += d * min(1, dt * (abs(d) > 2 ? 3.2 : 4.4))
            if abs(d) > 1.6 { want *= 0.35 }
        }
        let small: Float = baby.place == .feet ? 0.72 : 1
        let top = DadFigure.pace * small * (dad.tired > 0.75 ? 0.85 : 1) * (kerb > 0 ? 0.3 : 1)
        speed += (want * top - speed) * min(1, dt * 5)
        if speed < 0.03 { speed = 0 }
        guard speed > 0 else { return }
        advance(Double(speed * dt), dt)
    }

    /// One step forward, sliding along whatever is in the way.
    private func advance(_ step: Double, _ dt: Float) {
        let was = at
        let sx = Double(sinf(heading))
        let cz = Double(cosf(heading))
        let nose = 0.35
        let (s, hit) = city.walls.slide(Spot(at.x + sx * (step + nose), at.z + cz * (step + nose)), radius: 0.62)
        at = Spot(s.x - sx * nose, s.z - cz * nose)
        if at.far(was) > step * 1.6 + 0.05 {
            let k = step * 1.5 / at.far(was)
            at = Spot(was.x + (at.x - was.x) * k, was.z + (at.z - was.z) * k)
        }
        metres += was.far(at)
        bumpWait -= dt
        if hit && speed > 1.5 && bumpWait < 0 && was.far(at) < step * 0.4 {
            bumpWait = 2.5
            speed *= 0.3
            pram.knock()
            dad.startled = 0.8
            onEvent?(.bump)
        }
    }

    /// Whether a place is in the part of a street where the cars go.
    private func onRoad(_ p: Spot, _ inside: Float) -> Bool {
        let q = SIMD2(Float(p.x), Float(p.z))
        for s in city.streets where s.points.count > 1 && s.width >= 5.5 {
            for k in 1..<s.points.count {
                let d = s.points[k] - s.points[k - 1]
                let t = max(0, min(1, simd_dot(q - s.points[k - 1], d) / max(0.01, simd_dot(d, d))))
                if simd_distance(q, s.points[k - 1] + d * t) < s.width / 2 - inside { return true }
            }
        }
        return false
    }

    private func events(_ dt: Float) {
        if let t = trail {
            if !troubled && (t.left(at) ?? total) < total * 0.62 && metres > 45 {
                troubled = true
                onEvent?(.trouble)
            }
            if !arrived && t.goal.far(at) < 4 {
                arrived = true
                onEvent?(.arrived)
            }
        }
        if let c = props.cart {
            if !visited && c.far(at) < 2.9 {
                visited = true
                onEvent?(.cafe)
            } else if visited && c.far(at) > 9 {
                visited = false
            }
        }
        kerb = max(0, kerb - dt)
        roadWait -= dt
        if frame % 6 == 0 && roadWait < 0 && speed > 0.4 && !onRoad(at, 0),
            onRoad(Spot(at.x + Double(sinf(heading)) * 1.8, at.z + Double(cosf(heading)) * 1.8), 0.3)
        {
            (kerb, roadWait) = (1.1, 12)  // at the kerb he slows right down and looks both ways
            onEvent?(.road)
        }
        if let i = props.spotted(at) { onEvent?(.sight(i)) }
        if frame % 30 == 0, let m = Places.marks.first(where: { !seen.contains($0.id) && $0.spot.far(at) < 75 }) {
            seen.insert(m.id)
            onEvent?(.mark(m))
        }
    }

    /// The automatic player that tests every build uses the thumb stick like anybody else.
    func steer() {
        guard let p = trail?.ahead(at, points: 3, every: 2).last else {
            stick = .zero
            return
        }
        let a = Float(atan2(p.x - at.x, p.z - at.z)) - chase.bearing
        stick = CGPoint(x: CGFloat(-sinf(a)), y: CGFloat(-cosf(a)))
    }
}
