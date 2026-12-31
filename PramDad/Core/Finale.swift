import Foundation

/// The last thing that happens each day: a few quiet seconds at home time, before anybody mentions a score.
public struct Finale: Act {
    let day: Int
    private var t: Float = 0, said = false
    static let length: Float = 7.5
    init(_ day: Int) { self.day = day }
    public var over: Bool { t > Finale.length }
    public var quality: Double { 1 }
    public var best: Move? { nil }
    public var panel: Panel { Panel(Story.episode(day).finale) }
    public var set: Backdrop {
        var b = Backdrop()
        b.late = true
        b.ground = .pave
        switch day {
        case 1:
            b.pieces = [
                .init("wall", 0, 0, -3.0), .init("river", 0, -0.5, -33), .init("bank", 0, 0, -62),
                .init("tower_bridge", 80, 5, -330)
            ]
        case 2:
            b.pieces = [
                .init("park_bench", 0, 0, -0.5, way: .pi), .init("street_lamp", 2.6, 0, -1.6), .init("terrace", 0, 0, -17)
            ]
        case 3:
            b.pieces = [
                .init("park_bench", 0, 0, -0.5, way: .pi), .init("street_lamp", -2.4, 0, -1.8), .init("towers", 6, 0, -60)
            ]
        case 4:
            b.ground = .grass
            b.trees = Acts.park(-10)
        case 5:
            b.ground = .grass
            b.trees = Acts.park(-13)
        case 6: b.pieces = [.init("door", 0, 0, -2.6), .init("street_lamp", -2.9, 0, 0.6)]
        default:
            b.ground = .grass
            b.trees = Acts.park(-13)
        }
        return b
    }
    public mutating func tick(_ dt: Float, _ hand: Hand) -> [Acts.Event] {
        t += dt
        guard !said, t > 3.6 else { return [] }
        said = true
        switch day {
        case 2: return [.play(.prr)]
        case 3: return [.play(.pop)]
        case 4, 7: return [.play(.coo)]
        case 5: return [.play(.giggle)]
        default: return []
        }
    }
    public var frame: Frame {
        var f = Frame()
        let u = t / Finale.length
        f.eye = [0.3, 1.5, 3.6 - 0.5 * u]
        f.aim = [0, 0.9, 0]
        f.lens = 42
        switch day {
        case 1:
            f.pram = Frame.Pose(0.15, 0, 0.1, 1.2, "")
            f.riding = true
            f.mood = "asleep"
            f.dad = Frame.Pose(-0.62, 0, -0.40, 0.95, "bob")
            f.props = [Frame.Prop("gull", 0.55, 0.91, -2.95, way: -0.5, size: 1.7)]
            let k = Acts.ease((t - 2.6) / 3.2)  // from the best view in London to a better one
            f.eye = [Acts.mix(-1.1, -0.25, k), Acts.mix(2.05, 1.95, k), Acts.mix(4.4, 1.75, k)]
            f.aim = [Acts.mix(-0.12, 0.42, k), Acts.mix(1.08, 0.78, k), Acts.mix(0, 0.22, k)]
        case 2:
            f.dad = Frame.Pose(-0.18, 0, -0.42, 0.3, "sit")
            f.pram = Frame.Pose(-0.62, 0, 0.75, 0.35, "")
            f.riding = true
            f.mood = "asleep"
            f.eye = [0.45, 2.15, 4.7 - 0.4 * u]
            f.aim = [-0.1, 0.85, 0]
            let nod = t > 3.6 ? abs(sinf(t * 5)) * 0.25 : 0
            f.face = t > 4.2 ? "glad" : ""
            f.props = [Frame.Prop("pigeon", 0.42, 0.46, -0.42, way: t > 2.4 ? -0.7 : 0.3, tip: nod, size: 1.8)]
        case 3:
            // he eats her carrot while she's asleep. She isn't asleep
            let caught = t > 4.4
            f.dad = Frame.Pose(-0.34, 0, -0.42, 0.2, "munch")
            f.stains = 5
            f.face = caught ? "wow" : "glad"
            f.pram = Frame.Pose(0.47, 0, 0.35, -0.3, "")
            f.riding = true
            f.mood = caught ? "amazed" : "asleep"
            f.gaze = caught ? -0.7 * Acts.ease((t - 4.4) / 0.4) : 0
            f.props = [
                Frame.Prop("carrot", -0.30, 1.17 + sinf(t * 3.5) * 0.008, -0.10, tip: 0.5, roll: 0.9, size: 1.4),
                Frame.Prop("bowl", -0.36, 0.60, -0.10, size: 0.9)
            ]
            f.eye = [0.1, 1.55, 3.7 - 0.4 * u]
            f.aim = [0.08, 0.86, 0]
        case 4:
            f.dad = Frame.Pose(-0.34, 0, -0.1, 0.45, "floor")
            f.bea = Frame.Pose(0.30, 0, 0.22, -0.6, "floor")
            f.mood = "happy"
            let k = Acts.ease((t - 1.5) / 1.6)
            f.props = [
                Frame.Prop("ricecake", Acts.mix(0.20, -0.14, k), 0.29, 0.45, tip: 0.8, size: 0.85),
                Frame.Prop("cake", 0.40, 0, 0.85, size: 0.6), Frame.Prop("rug", 0, 0, 0.2)
            ]
            f.face = t > 2.6 ? "glad" : ""
            f.pram = Frame.Pose(0.9, 0, -1.9, -0.5, "")
            f.eye = [0.1, 1.2, 3.4 - 0.4 * u]
            f.aim = [0, 0.5, 0]
        case 5:
            let z = t * 0.42 - 1.6
            f.dad = Frame.Pose(-0.24, 0, z, 0, "stroll")
            f.face = "glad"
            f.dad.speed = 0.42
            f.bea = Frame.Pose(0.28, 0, z, 0, "hold")
            f.bea.speed = 0.42
            for i in 0..<3 {
                f.props.append(
                    Frame.Prop("snail", 0.50 + Float(i) * 0.16, 0, t * 0.62 - 2.6 + Float(i) * 0.42, way: 0.5, size: 2.6))
            }
            f.eye = [0.45, 1.1, z + 4.0]
            f.aim = [0.06, 0.8, z]
        case 6:
            let z = 1.5 - min(t, 6) * 0.42
            f.dad = Frame.Pose(-0.24, 0, z, .pi, t < 6 ? "stroll" : "lend")
            f.dad.speed = t < 6 ? 0.42 : 0
            f.bea = Frame.Pose(0.30, 0, z, .pi, t < 6 ? "hold" : "stand")
            f.bea.speed = f.dad.speed
            f.gaze = t > 3 && t < 5 ? 0.9 : 0
            f.pram = Frame.Pose(1.5, 0, -0.9, -0.5, "")
            f.eye = [0.5, 1.35, 5.4]
            f.aim = [0, 1.0, 0]
        default:
            // away home across the grass, and all that can be seen of her is one face, fast asleep on his shoulder
            let z = 0.7 - t * 0.4
            f.dad = Frame.Pose(0, 0, z, .pi, "carried")
            f.dad.speed = 0.4
            f.bea = Frame.Pose(-0.13, 0.98, z - 0.27, 0, "doze", tip: 0.12)
            f.mood = "asleep"
            f.eye = [-0.35, 1.72, z + 2.3 + 0.5 * u]
            f.aim = [-0.02, 1.30, z]
        }
        return f
    }
}
