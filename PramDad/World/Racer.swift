import SceneKit
import UIKit

/// Doreen or Ron, with a walking frame, tennis balls and a flag. Whoever it is waits for the pram, races it for a few seconds, wins and
/// waves. It is a walking race: no running, and only where there is no traffic near. Once in a walk, on Dad's left.
final class Racer {
    private enum Act { case waiting, ready, racing, won, done }
    let root = SCNNode(), name: String
    private let person: Person?, frame = SCNNode()
    private var act = Act.waiting, wait: Float = 40, at = SIMD2<Float>(0, 0), way: Float = 0, pace: Float = 0, clock: Float = 0,
        run: Float = 0, turn: Float = 0, stuck = 0, cheeky = false
    var busy: Bool { act == .ready || act == .racing || act == .won }
    private(set) var showing = false
    /// They take turns.
    private static var she = Bool.random()
    /// Seconds before the first race, when a test wants one soon.
    static var soon: Float?

    init() {
        Racer.she.toggle()
        let she = Racer.she
        let id = she ? "old_woman" : "old_man"
        name = she ? "Doreen, 84" : "Ron, 87"
        let d = Walker.folk[id]?.dyes.randomElement() ?? []
        person = Person(id, dyes: d.map { $0.count > 2 ? SIMD3($0[0], $0[1], $0[2]) : SIMD3(1, 1, 1) }, start: "ready")
        if let person { root.addChildNode(person.root) }
        let silver = Shape.paint(0xc9ced1, rough: 0.3)
        for x in [Float(-0.2), 0.2] {
            for (z, k) in [(Float(0.27), Float(-0.03)), (0.52, 0.04)] {
                let leg = Shape.rod([x * 1.12, 0.05, z + k], [x, 0.84, z], 0.013, 0xc9ced1, rough: 0.3)
                frame.add(leg, Shape.ball([0.034, 0.034, 0.034], 0xd6e64a, [x * 1.12, 0.034, z + k]))
            }
            frame.add(
                Shape.rod([x, 0.84, 0.26], [x, 0.84, 0.53], 0.013, 0xc9ced1, rough: 0.3),
                Shape.rod([x, 0.845, 0.30], [x, 0.845, 0.46], 0.02, 0x7f5bb0, rough: 0.8),
                Shape.rod([x * 1.06, 0.45, 0.26], [x * 1.06, 0.45, 0.54], 0.01, 0xc9ced1, rough: 0.3))
        }
        frame.add(
            Shape.rod([-0.2, 0.80, 0.52], [0.2, 0.80, 0.52], 0.012, 0xc9ced1, rough: 0.3),
            Shape.box([0.42, 0.02, 0.02], silver, [0, 0.45, 0.54], round: 0.008),
            Shape.box([0.17, 0.13, 0.012], 0xffffff, [0, 0.68, 0.535], round: 0.01),
            Shape.box([0.028, 0.09, 0.014], 0xd2362f, [0, 0.68, 0.537], round: 0.004),
            Shape.rod([-0.2, 0.84, 0.50], [-0.24, 1.98, 0.40], 0.006, 0xc9ced1), Racer.flag(she ? "84" : "87"))
        root.addChildNode(frame)
        rest()
    }
    /// A race flag with an age on it, high enough to be seen over any shoulder.
    private static func flag(_ age: String) -> SCNNode {
        let size = CGSize(width: 128, height: 88)
        let form = UIGraphicsImageRendererFormat()
        form.scale = 1
        let picture = UIGraphicsImageRenderer(size: size, format: form).image { c in
            UIColor(red: 0.95, green: 0.50, blue: 0.10, alpha: 1).setFill()
            c.fill(CGRect(origin: .zero, size: size))
            let ink: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 66, weight: .black), .foregroundColor: UIColor.white
            ]
            let wide = (age as NSString).size(withAttributes: ink)
            (age as NSString).draw(
                at: CGPoint(x: (size.width - wide.width) / 2, y: (size.height - wide.height) / 2), withAttributes: ink)
        }
        let cloth = SCNMaterial()
        cloth.lightingModel = .physicallyBased
        cloth.diffuse.contents = picture
        cloth.roughness.contents = 0.9
        cloth.isDoubleSided = false
        let n = SCNNode()
        for turn in [Float(0), .pi] {  // the same on both sides, and the right way round
            let side = SCNNode(geometry: SCNPlane(width: 0.36, height: 0.25))
            side.geometry?.materials = [cloth]
            side.simdPosition = [-0.42, 1.84, 0.40 + (turn == 0 ? 0.002 : -0.002)]
            side.simdEulerAngles.y = turn
            n.addChildNode(side)
        }
        return n
    }
    /// Metres between the two of them, near enough to stay in the picture.
    private static let apart: Float = 1.45
    func rest() {
        (act, wait, clock, run, turn, stuck, cheeky) = (.waiting, Racer.soon ?? Float.random(in: 20...36), 0, 0, 0, 0, false)
        showing = false
        root.isHidden = true
        root.opacity = 1
    }
    func rehearse(_ p: Spot, _ on: Bool) {
        root.isHidden = !on
        root.simdPosition = [Float(p.x) - 1.7, 0.12, Float(p.z) + 1.9]
    }
    private func spot(_ p: SIMD2<Float>) -> Spot { Spot(Double(p.x), Double(p.y)) }

    /// 0 when the race is offered, 1 part of the way along and 2 when it has been won. Not by Dad.
    func tick(
        _ dt: Float, me: Spot, heading: Float, speed: Float, free: Bool, eye: SIMD3<Float>, _ city: City,
        _ quiet: (Spot) -> Bool
    ) -> Int? {
        let dad = SIMD2(Float(me.x), Float(me.z))
        if act == .done { return nil }
        if act == .waiting {
            wait -= dt
            if wait < 0 && free && speed > 1.2 { set(off: dad, heading, city, quiet) }
            return nil
        }
        clock += dt
        // side by side means turning when the pram turns, or the race ends up off the edge of the screen
        if act == .racing { way += atan2f(sinf(heading - way), cosf(heading - way)) * min(1, dt * 2) }
        showing = act == .racing || act == .ready && clock < 6 || act == .won && clock < 3.5
        let f = SIMD2(sinf(way), cosf(way))
        let left = SIMD2(cosf(way), -sinf(way))
        let lead = simd_dot(at - dad, f)
        var news: Int?
        switch act {
        case .ready:
            person?.play("ready")
            pace = 0
            if !cheeky && lead < 7.5 {
                cheeky = true
                news = 0
            }
            if lead < 1.6 && speed > 0.5 {
                (act, clock, cheeky) = (.racing, 0, false)
            } else if clock > 16 || simd_distance(at, dad) > 20 {
                (act, clock) = (.won, 3)  // nobody came, so off home with a wave
            }
        case .racing:
            person?.play("race")
            let want = min(3.9, max(1.7, speed + (3.4 - lead) * 0.55))  // always just in front, however fast the pram goes
            pace += (want - pace) * min(1, dt * 4)
            if !cheeky && clock > 2.2 {
                cheeky = true
                news = 1
            }
            if run > 15 || clock > 11 || stuck > 25 || !clear(at + f * 2.5, city, quiet) {
                (act, clock) = (.won, 0)
                news = 2
            }
        case .won:
            person?.play("won")
            pace = max(0, pace - dt * 9)
            root.opacity = CGFloat(max(0, 1 - max(0, clock - 4.5)))
            if clock > 5.5 {
                act = .done
                showing = false
                root.isHidden = true
                return nil
            }
        case .waiting, .done: break
        }
        // round to look at Dad before the race and after it
        turn += ((act == .won || act == .ready && lead > 3.4 ? -.pi * 0.8 : 0) - turn) * min(1, dt * 5)
        if pace > 0 {
            let side = simd_dot(at - dad, left)
            let was = at
            at += f * pace * dt + left * (Racer.apart - side) * min(1, dt * 1.2) * (act == .racing ? 1 : 0)
            let (s, hit) = city.walls.slide(spot(at), radius: 0.45)
            at = [Float(s.x), Float(s.z)]
            stuck = hit ? stuck + 1 : 0
            run += simd_distance(was, at)
        }
        for back in [Float(0), 0.95] {  // the pram, then Dad
            let away = at - (dad - SIMD2(sinf(heading), cosf(heading)) * back)
            let far = simd_length(away)
            if far < 1.3 { at += (far > 0.01 ? away / far : left) * (1.3 - far) }
        }
        root.simdPosition = [at.x, 0.12, at.y]
        root.simdEulerAngles.y = way + turn
        frame.simdPosition.y = act == .racing ? abs(sinf(run * 5)) * 0.035 : 0
        root.isHidden = simd_distance(at, SIMD2(eye.x, eye.z)) < 1.2
        person?.tick(dt, ground: pace * dt)
        return news
    }

    private func clear(_ p: SIMD2<Float>, _ city: City, _ quiet: (Spot) -> Bool) -> Bool {
        !city.inRoad(spot(p)) && !city.wet(spot(p)) && quiet(spot(p))
    }
    /// Only where there is a clear, straight way for them both, with no road beside it.
    private func set(off dad: SIMD2<Float>, _ heading: Float, _ city: City, _ quiet: (Spot) -> Bool) {
        let f = SIMD2(sinf(heading), cosf(heading))
        let left = SIMD2(cosf(heading), -sinf(heading))
        for k in stride(from: Float(0), through: 26, by: 1) {
            let p = spot(dad + f * k + left * Racer.apart)
            if city.walls.slide(p, radius: 0.55).1 || city.inRoad(p) || city.wet(p) || city.wet(spot(dad + f * k)) || !quiet(p)
                || !quiet(spot(dad + f * k))
            {
                wait = 1.5
                return
            }
        }
        way = heading
        at = dad + f * 11 + left * Racer.apart
        (act, clock, run, turn, stuck, pace, cheeky) = (.ready, 0, 0, 0, 0, 0, false)
        root.opacity = 1
    }
}
