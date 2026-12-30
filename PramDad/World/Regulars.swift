import SceneKit

/// People who are always about: a man on a small scooter who has never once got the phone, and two charity fundraisers outside the station.
final class Regulars {
    private let nigel: Scooterist, racer = Racer(), asking: [Fundraiser], city: City
    /// Everybody here takes the place of somebody in the crowd, so the street is never busier than it was.
    var count: Int { 2 + asking.filter { $0.here }.count }

    init(_ root: SCNNode, _ city: City) {
        self.city = city
        nigel = Scooterist()
        asking = [Fundraiser("student_f"), Fundraiser("student_m")]
        root.addChildNode(nigel.root)
        root.addChildNode(racer.root)
        asking.forEach { root.addChildNode($0.root) }
        clear()
    }
    /// Who may come today. The clipboards have the morning off when it is her very first outing.
    func cast(_ race: Bool, _ nigel: Bool, _ clipboards: Bool, _ visit: Int) {
        (self.race, self.once, boards) = (race, nigel, clipboards)
        self.nigel.visit = visit
        if !nigel { self.nigel.rest(9999) }
        if race { self.nigel.rest(9999) }  // one lot at a time
    }
    private var race = true, once: Bool?, boards = true
    func clear() {
        nigel.rest(Float.random(in: 16...40))
        racer.rest()
        asking.forEach { $0.leave() }
    }

    /// The fundraisers stand where the way passes a station. In one street in three without a station, they are there anyway.
    func dress(_ trail: Trail, from at: Spot) {
        let way = trail.ahead(at, points: 200)
        guard boards, way.count > 24 else { return }
        var best = (far: 70.0, k: -1)
        for k in 6..<(way.count - 8) {
            for h in Places.all.stations {
                let d = way[k].far(Spot(h.x, h.z))
                if d < best.far { best = (d, k) }
            }
        }
        if best.k < 0 && Int.random(in: 0..<3) > 0 { return }
        let k = best.k < 0 ? way.count / 4 : best.k
        for (i, f) in asking.enumerated() {
            let a = way[min(way.count - 2, k + i * 2)]
            let b = way[min(way.count - 1, k + i * 2 + 1)]
            let l = max(0.1, a.far(b))
            for side in i == 0 ? [2.3, -2.3, 3.1, -3.1] : [-2.3, 2.3, -3.1, 3.1] {
                let p = Spot(a.x - (b.z - a.z) / l * side, a.z + (b.x - a.x) / l * side)
                if !city.walls.slide(p, radius: 0.6).1 && !city.inRoad(p) && !city.wet(p) && asking.allSatisfy({ !$0.near(p) }) {
                    f.stand(p, facing: a)
                    break
                }
            }
        }
    }

    /// Shows everybody for a moment behind the loading screen, so that nothing is made ready in the middle of a walk.
    func rehearse(_ at: Spot, _ on: Bool) {
        nigel.rehearse(at, on)
        racer.rehearse(at, on)
        for (i, f) in asking.enumerated() where f.here { f.rehearse(on ? Spot(at.x - 1.6 - Double(i), at.z + 1.6) : nil) }
    }

    /// Where there is something worth seeing, so that the camera makes room for it: 1 is on Dad's right, -1 on his left.
    var show: Float { racer.showing ? -1 : nigel.passing ? 1 : 0 }
    /// A walking race is on. Dad keeps one foot on the ground, because those are the rules.
    var racing: Bool { racer.busy }

    func tick(_ dt: Float, me at: Spot, heading: Float, speed: Float, eye: SIMD3<Float>, quiet: (Spot) -> Bool)
        -> StreetEvent?
    {
        for f in asking where f.here {
            if f.tick(dt, me: at, eye: eye) { return .fundraiser }
        }
        if race, let n = racer.tick(dt, me: at, heading: heading, speed: speed, free: nigel.idle, eye: eye, city, quiet) {
            return .race(racer.name, n)
        }
        if racer.busy && nigel.idle { return nil }  // one at a time, please
        let news = nigel.tick(dt, me: at, heading: heading, speed: speed, eye: eye, city)
        if case .puzzled = news, once != nil { once = false }
        if once == false && nigel.idle { nigel.rest(9999) }  // once in a street is funny. Twice is a nuisance
        return news
    }
}

/// He goes for the phone and gets something else. He passes on Dad's right, never near the baby, and he never touches the pram.
private final class Scooterist {
    private enum Act { case resting, coming, gone, puzzled, off }
    let root = SCNNode()
    private let man: Person?, prizes: [SCNNode]
    private var act = Act.resting, wait: Float = 30, at = SIMD2<Float>(0, 0), way: Float = 0, pace: Float = 0, clock: Float = 0,
        prize = 0, stuck = 0, turn: Float = 0
    /// From just before the grab until he is in front, where he can be seen without any help.
    private(set) var passing = false
    var idle: Bool { act == .resting }
    var visit: Int?  // his story so far. It decides what he goes home with

    init() {
        var d = Walker.folk["chore_man"]?.dyes.first ?? []
        if d.count > 7 {  // silver hair, a plum jacket and a sky blue woolly hat, so that he is easy to tell from Dad
            (d[1], d[2], d[4], d[7]) = ([1, 1, 1], [0.95, 0.93, 0.90], [0.26, 0.09, 0.33], [0.16, 0.47, 0.68])
        }
        man = Person(
            "chore_man", dyes: d.map { $0.count > 2 ? SIMD3($0[0], $0[1], $0[2]) : SIMD3(1, 1, 1) }, start: "ride")
        let hand: SIMD3<Float> = [0.075, 1.60, 0.45]
        let banana = SCNNode()
        banana.add(
            Shape.rod([-0.07, 0.05, 0], [-0.02, 0, 0], 0.019, 0xf2cf3a),
            Shape.rod([-0.02, 0, 0], [0.05, 0.01, 0], 0.02, 0xf2cf3a),
            Shape.rod([0.05, 0.01, 0], [0.09, 0.06, 0], 0.016, 0xe6bd2c))
        let wipes = SCNNode()
        wipes.add(
            Shape.box([0.19, 0.10, 0.05], 0x8fd0c8, round: 0.02), Shape.box([0.08, 0.045, 0.012], 0xffffff, [0, 0, 0.028]))
        let nappy = SCNNode()
        nappy.add(Shape.box([0.17, 0.12, 0.06], 0xfafaf6, round: 0.03), Shape.box([0.18, 0.02, 0.064], 0xf0b53c, [0, 0.03, 0]))
        let plan = Shape.box([0.15, 0.21, 0.004], 0xfdf8e8, round: 0.002)
        let sock = SCNNode()
        sock.add(
            Shape.box([0.05, 0.10, 0.04], 0xe86a8a, round: 0.018),
            Shape.box([0.05, 0.045, 0.09], 0xe86a8a, [0, -0.045, 0.03], round: 0.02),
            Shape.box([0.054, 0.018, 0.044], 0xffffff, [0, 0.04, 0], round: 0.008))
        let cloth = SCNNode()
        cloth.add(
            Shape.box([0.17, 0.21, 0.012], 0xf6f2e6, round: 0.006),
            Shape.box([0.08, 0.07, 0.014], 0xd9c98e, [0.02, -0.03, 0], round: 0.006))
        let duck = SCNNode()
        duck.add(
            Shape.box([0.09, 0.07, 0.13], 0xf6c92a, round: 0.034),
            Shape.ball([0.038, 0.038, 0.038], 0xf6c92a, [0, 0.06, 0.035]),
            Shape.box([0.03, 0.012, 0.03], 0xf08a24, [0, 0.055, 0.08], round: 0.005))
        prizes = [banana, wipes, nappy, plan, SCNNode(), sock, cloth, duck]
        for p in prizes {
            p.simdPosition = hand
            root.addChildNode(p)
        }
        root.add(
            Shape.box([0.13, 0.03, 0.64], 0xe58aa6, [0, 0.085, 0.02], round: 0.014, rough: 0.4),
            Shape.drum(0.06, 0.03, 0x22262a, [0, 0.06, 0.36], [0, 0, .pi / 2]),
            Shape.drum(0.06, 0.03, 0x22262a, [0, 0.06, -0.31], [0, 0, .pi / 2]),
            Shape.rod([0, 0.10, 0.35], [0, 1.05, 0.37], 0.015, 0xc9ced1, rough: 0.25),
            Shape.rod([-0.19, 1.05, 0.37], [0.19, 1.05, 0.37], 0.014, 0x7f5bb0))
        for x in [Float(-0.2), 0.2] {
            root.addChildNode(Shape.rod([x, 1.04, 0.36], [x * 1.08, 0.90, 0.31], 0.006, 0xf2cf3a))  // streamers, like all the best ones
        }
        if let man {
            man.root.simdPosition.y = 0.1
            root.addChildNode(man.root)
        }
        rest(30)
    }

    func rest(_ seconds: Float) {
        (act, wait, stuck, turn, passing) = (.resting, seconds, 0, 0, false)
        root.isHidden = true
        root.opacity = 1
        prizes.forEach { $0.isHidden = true }
    }
    func rehearse(_ p: Spot, _ on: Bool) {
        root.isHidden = !on
        prizes.forEach { $0.isHidden = !on }
        root.simdPosition = [Float(p.x) + 1.6, 0.12, Float(p.z) + 1.6]
    }

    private func spot(_ p: SIMD2<Float>) -> Spot { Spot(Double(p.x), Double(p.y)) }

    func tick(_ dt: Float, me: Spot, heading: Float, speed: Float, eye: SIMD3<Float>, _ city: City) -> StreetEvent? {
        let dad = SIMD2(Float(me.x), Float(me.z))
        guard act != .resting else {
            wait -= dt
            if wait < 0 && speed > 1.2 { set(off: dad, heading, city) }
            return nil
        }
        var news: StreetEvent?
        clock += dt
        let f = SIMD2(sinf(way), cosf(way))
        let r = SIMD2(-cosf(way), sinf(way))
        let along = simd_dot(at - dad, f)
        switch act {
        case .coming:
            pace = max(4.4, speed + 2.2)
            man?.play(along > -3.2 ? "grab" : "ride")
            if along > -0.5 {
                act = .gone
                clock = 0
                prize =
                    visit.map { Words.saga[$0 % Words.saga.count].prize }
                    ?? (prize + Int.random(in: 1..<prizes.count)) % prizes.count  // never the same thing twice running
                prizes[prize].isHidden = false
                man?.play("huh")
                news = .nearly(prize)
            }
        case .gone:
            pace = along > 6.5 ? max(0, pace - dt * 5) : max(4.6, speed + 2)
            if along > 6.5 && pace < 0.3 || clock > 6 {
                act = .puzzled
                clock = 0
                news = .puzzled
            }
        case .puzzled:
            pace = along < 3.4 ? speed + 0.6 : 0  // he stops and turns round, to have a proper look at what he's got
            if clock > 3.4 {
                act = .off
                clock = 0
                man?.play("ride")
            }
        case .off:
            pace = min(5, pace + dt * 3)
            root.opacity = CGFloat(max(0, 1 - max(0, clock - 2)))
            if clock > 3 { rest(Float.random(in: 55...130)) }
        case .resting: break
        }
        turn += ((act == .puzzled ? .pi * 0.86 : 0) - turn) * min(1, dt * 5)
        passing = act == .coming && along > -4.5 || act == .gone && along < 3
        // he keeps to his line, a good step and a half to the right of Dad
        let side = simd_dot(at - dad, r)
        at += f * pace * dt + r * (1.6 - side) * min(1, dt * 1.5)
        let (s, hit) = city.walls.slide(spot(at), radius: 0.4)
        at = [Float(s.x), Float(s.z)]
        stuck = hit ? stuck + 1 : 0
        for back in [Float(0), 0.95] {  // the pram, then Dad
            let away = at - (dad - SIMD2(sinf(heading), cosf(heading)) * back)
            let far = simd_length(away)
            if far < 1.3 { at += (far > 0.01 ? away / far : r) * (1.3 - far) }
        }
        if stuck > 40 { rest(Float.random(in: 30...60)) }
        let wobble = act == .puzzled ? 0 : act == .gone ? sinf(clock * 7) * 0.09 : sinf(clock * 9) * 0.025
        root.simdPosition = [at.x, 0.12, at.y]
        root.simdEulerAngles = [0, way + turn + wobble, wobble * 0.8]
        if act != .resting { root.isHidden = simd_distance(at, SIMD2(eye.x, eye.z)) < 1.1 }
        man?.tick(dt)
        return news
    }

    /// Only where there is a clear run on Dad's right.
    private func set(off dad: SIMD2<Float>, _ heading: Float, _ city: City) {
        let f = SIMD2(sinf(heading), cosf(heading))
        let r = SIMD2(-cosf(heading), sinf(heading))
        for k in stride(from: Float(-9), through: 14, by: 1.0) where city.walls.slide(spot(dad + f * k + r * 1.6), radius: 0.5).1
        {
            wait = 2
            return
        }
        way = heading
        at = dad - f * 9 + r * 1.6
        (act, clock, stuck, turn) = (.coming, 0, 0, 0)
        prizes.forEach { $0.isHidden = true }
        man?.play("ride")
    }
}

/// Raises money for a good cause, in the rain, with a smile. Real kindness and a real clipboard.
private final class Fundraiser {
    let root = SCNNode()
    private let person: Person?
    private var at = SIMD2<Float>(0, 0), way: Float = 0, met = false
    private(set) var here = false

    init(_ id: String) {
        var d = (Walker.folk[id]?.dyes.first ?? []).map { $0.count > 2 ? SIMD3($0[0], $0[1], $0[2]) : SIMD3<Float>(1, 1, 1) }
        if d.count > 4 { d[4] = Family.lin(0xf0a81e) }  // a sunny jacket, and nobody's colours
        person = Person(id, dyes: d, start: "board")
        if let person { root.addChildNode(person.root) }
        let board = SCNNode()
        board.add(
            Shape.box([0.22, 0.008, 0.30], 0x7a5230, round: 0.004), Shape.box([0.19, 0.004, 0.25], 0xffffff, [0, 0.007, -0.01]),
            Shape.box([0.08, 0.016, 0.02], 0xb9bec2, [0, 0.01, 0.13]))
        board.simdPosition = [0.02, id == "student_f" ? 1.15 : 1.22, 0.40]
        board.simdEulerAngles.x = -0.5
        root.addChildNode(board)
        leave()
    }
    func leave() {
        here = false
        root.isHidden = true
        at = [0, 9999]
    }
    func near(_ p: Spot) -> Bool { here && simd_distance(at, [Float(p.x), Float(p.z)]) < 1.8 }
    func stand(_ p: Spot, facing q: Spot) {
        at = [Float(p.x), Float(p.z)]
        way = Float(atan2(q.x - p.x, q.z - p.z))
        (here, met) = (true, false)
        root.isHidden = false
        root.simdPosition = [at.x, 0.12, at.y]
        root.simdEulerAngles.y = way
    }
    func rehearse(_ p: Spot?) {
        root.isHidden = false
        root.simdPosition = p.map { [Float($0.x), 0.12, Float($0.z)] } ?? [at.x, 0.12, at.y]
    }
    /// Returns true the first time Dad comes near.
    func tick(_ dt: Float, me: Spot, eye: SIMD3<Float>) -> Bool {
        let d = SIMD2(Float(me.x), Float(me.z)) - at
        let far = simd_length(d)
        root.isHidden = far > 60 || simd_distance(at, SIMD2(eye.x, eye.z)) < 1.3
        guard far < 34 else { return false }
        if far < 11 && far > 0.2 {
            var t = (atan2f(d.x, d.y) - way).truncatingRemainder(dividingBy: 2 * .pi)
            if t > .pi { t -= 2 * .pi } else if t < -.pi { t += 2 * .pi }
            way += t * min(1, dt * 3)
            root.simdEulerAngles.y = way
        }
        person?.play(far < 11 && !met ? "hiya" : "board")
        person?.tick(dt)
        guard far < 4.2, !met else { return false }
        met = true
        return true
    }
}
