import SceneKit

/// What the street tells the game.
enum StreetEvent {
    case trouble, arrived, cafe, landmark
    case sight(Int)
    case bump, person, road
    case race(String, Int)  // somebody with a walking frame, and how the race is going
    case whee, legs, works  // going fast, little legs that cannot, and a way with steps in it
    case hop  // a road is near, so she has been lifted into the pram
    case pond(Bool)  // water on her side, so she swaps sides with Dad. True: water on both sides, so she rides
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
    var dash = false  // the run button
    private var byRoad = true
    private var side: Float = 1, swing: Float = 1, sideWait: Float = 0  // the side that she walks on: 1 is Dad's left
    private(set) var narrow = false  // water on both sides
    private(set) var damp: Float = 0  // seconds that she has been on her feet beside water. It should never be many
    private var crossing = false  // in the road, or about to step into it: every lane waits
    private var clear: Float = 0  // seconds since they were last near a road
    /// Near a road, or only just away from one. She rides, strapped in.
    var roadside: Bool { clear < 4 }
    /// Too near traffic, or in a walking race: the button is a quick walk and says so.
    var walkOnly: Bool { byRoad || kerb > 0 || roadWait > 9 || regulars.racing }
    static let margin: Float = 2.5  // metres from the kerb. Nearer than that, nobody runs and nobody races
    var racing: Bool { regulars.racing }
    var works = false  // builders have put steps on this walk
    private(set) var stirred = false  // somebody has worked out how to walk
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

    /// Straight to his face, or straight back.
    func cut(close on: Bool) { close = on }

    /// Two seconds of her face, straight on, wherever she is. Then back.
    func peek(_ on: Bool) {
        chase.face = on ? baby.crown : nil
        pram.open = on
    }
    /// Who may turn up in this street, and how far his story has got.
    func cast(race: Bool, nigel: Bool, clipboards: Bool, visit: Int) { regulars.cast(race, nigel, clipboards, visit) }

    /// Set this before `go`, and there is a corner shop at the goal.
    var shop: Bool {
        get { props.shop }
        set { props.shop = newValue }
    }

    // where everybody is
    private(set) var trail: Trail?, at = Spot(0, 0), ready = false
    private var drive = Steer(), way: Float?, wheeWait: Float = 0, legsWait: Float = 0
    private(set) var heading: Float {
        get { drive.heading }
        set { drive.heading = newValue }
    }
    private(set) var speed: Float {
        get { drive.speed }
        set { drive.speed = newValue }
    }
    var metres = 0.0, seconds = 0.0, total = 250.0, troubled = false
    private(set) var went = 0.0  // metres walked in this street. Nobody else sets it back to nothing
    private var spied = false
    var landmark = false  // there is a teapot at the end of the way
    private var arrived = false, visited = false, seen: Set<String> = [], bumpWait: Float = 0, personWait: Float = 0,
        kerb: Float = 0, roadWait: Float = 0

    private let rig = SCNNode(), sun = SCNNode(), city: City, crowd: Crowd, traffic: Traffic, props: StreetSet, rain: Rain,
        regulars: Regulars
    private let episode: Int
    private var lamps: Float = 0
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
        let m = Light.mood(w, late: late)
        Light.apply(m, to: scene, sun: sun.light)
        sun.simdEulerAngles = [-m.high, 0.75, 0]
        lamps = m.lamps
        scene.fogDensityExponent = 1.3
        wet = w == .rain
        surfaces()
        mist()
        rain.set(wet)
        pram.cover.isHidden = w != .rain
    }

    private func surfaces() { city.day(evening: lamps, wet: wet ? 1 : 0, rich: ease.level < 2 ? 1 : 0) }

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
        view?.sharpen()
        pace()
        mist()
        surfaces()
        Light.polish(chase.node.camera, ease.level)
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
        (metres, seconds, speed, glances, went, spied) = (0, 0, 0, 0, 0, false)
        (way, wheeWait, legsWait, dash, stirred) = (nil, 0, 0, false, false)
        (clear, byRoad, crossing) = (0, true, false)
        (sideWait, narrow, damp) = (0, false, 0)
        walks(false)  // until it is clear that there is no road here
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
            if works { props.build(t, from: at, walls: city.walls) { [self] in !nearRoad($0, 2.5) } }
            regulars.dress(t, from: at)
            if landmark { props.crown(t.goal, from: at) }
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

    /// The older baby walks beside the pram, until her legs say otherwise. Never beside a road.
    @discardableResult func walks(_ yes: Bool) -> Bool {
        guard episode >= 5, (baby.place == .feet) != yes, !yes || !roadside && !narrow else { return false }
        if yes {
            baby.root.removeFromParentNode()
            baby.place = .feet
            baby.root.simdEulerAngles = .zero
            swing = side
            baby.root.simdPosition = beside
            rig.addChildNode(baby.root)
        } else {
            baby.root.removeFromParentNode()
            pram.put(baby, episode: episode)
        }
        return true
    }
    var onFeet: Bool { baby.place == .feet }
    /// Beside the pram, on the side away from the water. When she changes sides she goes round behind Dad.
    private var beside: SIMD3<Float> { [0.62 * sinf(swing * .pi / 2), 0, -0.55 - 1.2 * cosf(swing * .pi / 2)] }
    private func out(_ x: Float, _ z: Float) -> Spot {
        let (s, c) = (sinf(heading), cosf(heading))
        return Spot(at.x + Double(c * x + s * z), at.z + Double(c * z - s * x))
    }
    /// Dad walks next to the water. She never does.
    private func dry(_ dt: Float) {
        sideWait -= dt
        if swing != side {
            swing = side > swing ? min(side, swing + dt * 1.5) : max(side, swing - dt * 1.5)
        }
        if onFeet { baby.root.simdPosition = beside }
        guard frame % 6 == 0 else { return }
        let here = city.byWater(out(1.6 * side, -0.55), near: 1.6)
        let there = city.byWater(out(-1.6 * side, -0.55), near: 1.6)
        narrow = here && there
        if narrow {
            if walks(false) { onEvent?(.pond(true)) }
        } else if here && sideWait < 0 {
            (side, sideWait) = (-side, 2)
            if onFeet { onEvent?(.pond(false)) } else { swing = side }
        }
        damp = onFeet && city.byWater(out(beside.x, beside.z), near: 0.7) ? damp + dt * 6 : 0
    }

    /// Over the builders' steps, with a helper on the front, and out on the far side.
    func over() {
        guard let p = props.over() else { return }
        at = p
        if let a = trail?.ahead(at, points: 3).last { heading = Float(atan2(a.x - at.x, a.z - at.z)) }
        settle()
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
        (dad.speed, baby.speed, dad.jogs) = (speed, speed, fast && baby.months >= 6 && !byRoad && !regulars.racing)
        chase.fast = fast
        dad.tick(dt)
        baby.tick(dt)
        pram.tick(dt, speed: speed)
        props.tick(dt)
        if ready || glances > 0 {
            if ready && !paused {
                seconds += Double(dt)
                events(dt)
                chase.aside = regulars.show
                if let e = regulars.tick(
                    dt, me: at, heading: heading, speed: max(0, speed), eye: chase.node.simdPosition,
                    quiet: { [self] in !nearRoad($0, World.margin) })
                {
                    if case .nearly = e { dad.startled = 0.8 }
                    onEvent?(e)
                }
            }
            personWait -= dt
            if crowd.tick(dt, me: at, heading: heading, speed: abs(speed), eye: chase.node.simdPosition) && personWait < 0
                && ready
                && !paused
            {
                personWait = 5
                dad.startled = 0.5
                onEvent?(.person)
            }
            traffic.tick(dt, me: at, crossing: crossing, eye: chase.node.simdPosition)
        }
        if glances > 0 { glance() } else { chase.follow(spot, heading, moving: speed > 0.4, walls: city.walls, dt) }
        if frame % 20 == 0 { city.stream(at) }
        if frame % 120 == 0 { comfort(120 / Double(ease.frames)) }
        if frame % 6 == 0 {
            // near a road, or walking towards one
            let far = Spot(at.x + Double(sinf(heading)) * 5, at.z + Double(cosf(heading)) * 5)
            byRoad = nearRoad(at, World.margin) || nearRoad(far, 1)
            let step = Spot(at.x + Double(sinf(heading)) * 2.4, at.z + Double(cosf(heading)) * 2.4)
            crossing = ready && (kerb > 0 || nearRoad(at, 0.4) || nearRoad(step, 0))
            let next = hint && ready ? trail?.ahead(at, points: props.ahead, every: 3.4) ?? [] : []
            props.point(next)
            way = next.count > 1 ? Float(atan2(next[1].x - at.x, next[1].z - at.z)) : nil
        }
        let (h, w) = (sun.simdEulerAngles.x, sun.simdEulerAngles.y)
        sun.simdPosition = [Float(at.x) + sinf(w) * cosf(h) * 118, -sinf(h) * 118, Float(at.z) + cosf(w) * cosf(h) * 118]
        let eye = chase.node.simdPosition  // ahead of the lens, so that no drop is as big as a lamp post
        rain.follow(Spot(Double(eye.x), Double(eye.z)), chase.bearing)
    }

    /// Going faster than a walk. She has to be in the pram for it, and there is no running across a road or up to somebody's back.
    var fast: Bool { dash && !onFeet && speed > DadFigure.pace * 1.1 }

    private func move(_ dt: Float) {
        let go = ready && !paused
        var top = DadFigure.pace * (onFeet ? 0.72 : 1) * (dad.tired > 0.75 ? 0.85 : 1)
        if dash && !onFeet {
            let care = kerb > 0 || roadWait > 9 || crowd.close(ahead: at, heading)
            // a proper jog only where there is no traffic near and she is big enough to sit up. Anywhere else it is a quick walk
            top *= care ? 1 : baby.months < 6 || byRoad || regulars.racing ? 1.35 : 1.8
        }
        if kerb > 0 { top *= 0.3 }
        drive.step(
            x: go ? Float(stick.x) : 0, y: go ? Float(stick.y) : 0, bearing: chase.bearing, top: top, way: way, dt: dt)
        guard speed != 0 else { return }
        if abs(speed) > 0.6 { stirred = true }
        advance(Double(speed * dt), dt)
    }

    /// One step forward or back, sliding along whatever is in the way.
    private func advance(_ step: Double, _ dt: Float) {
        let was = at
        let sx = Double(sinf(heading))
        let cz = Double(cosf(heading))
        let nose = step < 0 ? -0.35 : 0.35
        let length = abs(step)
        let to = traffic.round(
            Spot(at.x + sx * (step + nose), at.z + cz * (step + nose)),
            SIMD2(Float(sx), Float(cz)) * (step < 0 ? -1 : 1), dt)
        let (s, hit) = city.walls.slide(to, radius: 0.62)
        at = Spot(s.x - sx * nose, s.z - cz * nose)
        if at.far(was) > length * 1.6 + 0.05 {
            let k = length * 1.5 / at.far(was)
            at = Spot(was.x + (at.x - was.x) * k, was.z + (at.z - was.z) * k)
        }
        if step > 0 {
            metres += was.far(at)
            went += was.far(at)
        }
        bumpWait -= dt
        if hit && speed > 1.5 && bumpWait < 0 && was.far(at) < length * 0.4 {
            bumpWait = 2.5
            speed *= 0.3
            pram.knock()
            dad.startled = 0.8
            onEvent?(.bump)
        }
    }

    /// Whether a place is in the part of a street where the cars go.
    /// The pram, or Dad behind it, is in the road.
    var inRoad: Bool {
        ready && (nearRoad(at, 0) || nearRoad(Spot(at.x - Double(sinf(heading)), at.z - Double(cosf(heading))), 0))
    }
    /// The pram has gone into a car. It never should: the test looks for it.
    var inCar: Bool { ready && traffic.holds(at) }
    /// Tarmac, or anywhere that a car drives.
    private func nearRoad(_ p: Spot, _ near: Float) -> Bool { city.inRoad(p, near: near) || onRoad(p, -near) }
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
            if landmark && !spied && went > 8 {
                spied = true
                onEvent?(.landmark)
            }
            if !troubled && (t.left(at) ?? total) < total * 0.62 && went > min(45, total * 0.2) {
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
        clear += dt
        if frame % 6 == 0, byRoad {
            clear = 0
            if walks(false) { onEvent?(.hop) }
        }
        dry(dt)
        kerb = max(0, kerb - dt)
        roadWait -= dt
        if frame % 6 == 0 && roadWait < 0 && speed > 0.4 && !nearRoad(at, 0),
            nearRoad(Spot(at.x + Double(sinf(heading)) * 1.8, at.z + Double(cosf(heading)) * 1.8), 0)
        {
            (kerb, roadWait) = (1.1, 12)  // at the kerb he slows right down and looks both ways
            onEvent?(.road)
        }
        if props.atWorks(at) { onEvent?(.works) }
        wheeWait = fast ? wheeWait + dt : min(0, wheeWait + dt)
        if wheeWait > 0.7 {
            wheeWait = -Float.random(in: 3.5...6)
            onEvent?(.whee)
        }
        legsWait -= dt
        if dash && onFeet && speed > 0.5 && legsWait < 0 {
            legsWait = 11
            onEvent?(.legs)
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
        var a = Steer.wrap(Float(atan2(p.x - at.x, p.z - at.z)) - chase.bearing)
        if abs(a) > 1.8 { a = a > 0 ? 1.6 : -1.6 }  // straight back is reverse, so he turns round by going round
        stick = CGPoint(x: CGFloat(-sinf(a)), y: CGFloat(-cosf(a)))
    }
}
