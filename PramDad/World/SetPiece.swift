import SceneKit
import UIKit

/// Somewhere for Dad to stand, and where to look at him from.
class SetPiece {
    let root = SCNNode()
    var eye: SIMD3<Float> = [0.55, 1.45, 3.9], aim: SIMD3<Float> = [0, 0.98, 0], lens: CGFloat = 40
    var mark: SIMD3<Float> = .zero, turn: Float = 0.12, pace: Float = 0, backdrop = 0xb9b2a6
    func tick(_ dt: Float, _ t: Float) {}
    func begin(_ pair: SCNNode, _ dad: DadFigure) {}
    func cue(_ n: Int) {}

    /// A flat piece of ground or wall with a picture on it, `repeats` times each way.
    func sheet(_ picture: String, _ w: CGFloat, _ h: CGFloat, _ each: CGFloat, tint: Int = 0xffffff, rough: Double = 0.9)
        -> SCNNode
    {
        let p = SCNPlane(width: w, height: h)
        let m = Surface.picture(picture, rough: rough)
        m.diffuse.contentsTransform = SCNMatrix4MakeScale(Float(w / each), Float(h / each), 1)
        m.multiply.contents = UIColor(tint)
        p.firstMaterial = m
        return SCNNode(geometry: p)
    }
    func floor(_ picture: String, _ w: CGFloat, _ l: CGFloat, _ each: CGFloat, tint: Int = 0xffffff) -> SCNNode {
        let n = sheet(picture, w, l, each, tint: tint)
        n.simdEulerAngles.x = -.pi / 2
        return n
    }
}

/// A path through a park in the evening light. Dad walks, and the park comes to him.
final class ParkSet: SetPiece {
    private let belt = SCNNode()
    private static let length: Float = 24

    override init() {
        super.init()
        eye = [0.62, 1.5, 4.7]
        aim = [0.02, 1.36, 0]
        lens = 46
        pace = 1.25
        turn = 0
        let grass = floor("grass.jpg", 90, 144, 3)
        let path = floor("pave.jpg", 4.4, 144, 2.4)
        grass.simdPosition = [0, -0.02, -40]
        path.simdPosition = [0, 0, -40]
        belt.add(grass, path)
        for lap in 0..<4 {
            let z = -Float(lap) * ParkSet.length
            for (x, dz, kind, size) in [
                (Float(-4.6), Float(-6), 0, Float(0.62)), (4.8, -13, 0, 0.66), (-6.4, -18, 1, 0.7), (7.6, -3, 1, 0.75)
            ] {
                let tree = Tree.real(kind)
                tree.simdPosition = [x, 0, z + dz]
                tree.simdScale = SIMD3(repeating: size)
                tree.simdEulerAngles.y = x + dz
                belt.addChildNode(tree)
            }
            if let lamp = TileReader.model("street_lamp", Surface.plain()) {
                lamp.simdPosition = [2.7, 0, z - 9]
                belt.addChildNode(lamp)
            }
            if let bench = TileReader.model("park_bench", Surface.plain()) {
                bench.simdPosition = [-2.7, 0, z - 13]
                bench.simdEulerAngles.y = .pi / 2
                belt.addChildNode(bench)
            }
        }
        root.addChildNode(belt)
    }
    override func tick(_ dt: Float, _ t: Float) { belt.simdPosition.z = fmodf(t * pace, ParkSet.length) }
}

/// The hall at home: boards, a rug, coats and a front door that was definitely shut.
final class HallSet: SetPiece {
    override init() {
        super.init()
        backdrop = 0xd8cdbb
        turn = 0.42
        mark = [0.12, 0, 0.1]
        eye = [0.2, 1.42, 4.2]
        aim = [0, 0.98, 0]
        let boards = Shape.paint(0x9a6f4a, rough: 0.45)
        let wall = Shape.paint(0x6f8a84, rough: 0.95)
        let trim = Shape.paint(0xf1ece1, rough: 0.5)
        for i in 0..<34 {
            root.addChildNode(Shape.box([0.196, 0.04, 7], boards, [Float(i - 17) * 0.2, -0.02, 0.6], round: 0.004))
        }
        root.add(
            Shape.box([9, 3.4, 0.1], wall, [0, 1.7, -1.7], round: 0), Shape.box([9, 0.18, 0.05], trim, [0, 0.09, -1.63]),
            Shape.box([9, 0.05, 0.05], trim, [0, 1.02, -1.64]),
            Shape.box([2.7, 0.02, 1.8], 0xa9583f, [0.2, 0.012, 0.2], round: 0.005, rough: 1),
            Shape.box([2.4, 0.022, 1.5], 0xd9b77c, [0.2, 0.013, 0.2], round: 0.005, rough: 1))
        door(trim)
        coats(trim)
        root.add(
            Shape.box([0.56, 0.74, 0.03], 0x3b2d22, [0.05, 1.86, -1.62]),
            Shape.box([0.46, 0.64, 0.02], 0xbfcfd0, [0.05, 1.86, -1.60], round: 0))
        root.add(
            Shape.ball([0.16, 0.02, 0.16], 0xb98a4a, [0.05, 1.80, -1.595]),
            Shape.ball([0.06, 0.06, 0.01], 0xe9c46a, [0.13, 2.0, -1.59]))
    }
    private func door(_ trim: SCNMaterial) {
        let x: Float = 1.62
        root.add(
            Shape.box([1.12, 2.24, 0.08], trim, [x, 1.12, -1.63]),
            Shape.box([0.94, 2.08, 0.10], 0x2d4a5c, [x, 1.04, -1.61], round: 0.01, rough: 0.4))
        for (y, h) in [(Float(0.42), Float(0.56)), (1.12, 0.56)] {
            for dx in [Float(-0.21), 0.21] {
                root.addChildNode(Shape.box([0.32, h, 0.02], 0x26404f, [x + dx, y, -1.555], round: 0.01, rough: 0.4))
            }
        }
        root.add(
            Shape.box([0.70, 0.40, 0.02], Shape.paint(0xdfe9ec, rough: 0.1), [x, 1.78, -1.555], round: 0.01),
            Shape.ball([0.035, 0.035, 0.035], 0xc9a765, [x - 0.38, 1.02, -1.53], rough: 0.2))
    }
    private func coats(_ trim: SCNMaterial) {
        root.addChildNode(Shape.box([1.5, 0.09, 0.03], trim, [-1.55, 1.68, -1.63]))
        for (i, c) in [0x3a4658, 0x6b7a5a, 0xc98f3c, 0x7a3b3b].enumerated() {
            let x = -2.1 + Float(i) * 0.36
            let long: Float = [0.86, 0.74, 0.42, 0.62][i]
            root.add(
                Shape.rod([x, 1.66, -1.61], [x, 1.68, -1.54], 0.012, 0x9a7a4a),
                Shape.box([0.27, long, 0.13], c, [x, 1.62 - long / 2, -1.54], round: 0.06, rough: 1))
        }
        for i in 0..<3 {
            root.addChildNode(
                Shape.box(
                    [0.11, 0.09, 0.27], [0x5e4028, 0xe0dace, 0x4a5f78][i], [-2.1 + Float(i) * 0.3, 0.05, -1.42], round: 0.04))
        }
    }
}

/// A small brick station. The train comes in, waits, and does not wait for ever.
final class PlatformSet: SetPiece {
    private let train = SCNNode()
    private var at: Float = -46
    private(set) var goal: Float = 0, state = State.coming
    enum State { case coming, waiting, gone }

    override init() {
        super.init()
        backdrop = 0xcfd6d8
        turn = 0.5
        mark = [-0.1, 0, 0.5]
        eye = [0.7, 1.5, 5.0]
        aim = [0, 1.05, 0]
        lens = 44
        let slab = floor("pave.jpg", 60, 6.4, 1.6)
        let edge = Shape.box([60, 0.03, 0.5], 0xe9e2d2, [0, 0.004, -1.15], round: 0)
        let wall = sheet("brick.jpg", 60, 5, 1.6)
        slab.simdPosition = [0, 0, 1.8]
        wall.simdPosition = [0, 1.4, -6.4]
        let line = Shape.box([60, 0.035, 0.09], 0xe0b63c, [0, 0.005, -0.80], round: 0)
        root.add(slab, edge, line, wall, Shape.box([60, 0.4, 5.6], 0x6a635a, [0, -1.3, -4.1], round: 0, rough: 1))
        for i in 0..<7 {
            let x = Float(i - 3) * 6
            root.add(
                Shape.box([0.16, 3.4, 0.16], 0x2f5a50, [x + 2, 1.7, 3.4]),
                Shape.box([1.3, 0.9, 0.05], 0xf1ece1, [x, 1.75, -6.34], round: 0.02))
            poster(x, i)
        }
        carriages()
        root.addChildNode(train)
        train.simdPosition = [at, 0, -2.75]
    }

    /// Holiday posters for nowhere in particular: a hill, a sun and the sea.
    private func poster(_ x: Float, _ i: Int) {
        let sky = [0x9cc7c9, 0xf0c98a, 0xe8a58c][i % 3]
        let hill = [0x5f8a5a, 0x3f7078, 0x7a5a6a][i % 3]
        root.add(
            Shape.box([1.18, 0.78, 0.02], sky, [x, 1.75, -6.31], round: 0),
            Shape.box([1.18, 0.20, 0.02], hill, [x, 1.46, -6.295], round: 0),
            Shape.ball([0.12, 0.12, 0.01], 0xfff1cf, [x + 0.26, 1.93, -6.295]),
            Shape.ball([0.42, 0.20, 0.01], hill, [x - 0.12, 1.56, -6.295]))
    }

    /// Two carriages of our own: pale, with a dark window band and teal doors.
    private func carriages() {
        let pale = Shape.paint(0xdedfda, rough: 0.35)
        let glass = Shape.paint(0x141a1e, rough: 0.08)
        let teal = Shape.paint(0x2f6f73, rough: 0.4)
        for c in 0..<2 {
            let x = Float(c) * 19.4 - 9.7
            train.add(
                Shape.box([19, 2.9, 2.7], pale, [x, 1.35, 0], round: 0.22),
                Shape.box([18.4, 0.85, 2.72], glass, [x, 1.75, 0], round: 0.08),
                Shape.box([18.8, 0.5, 2.3], 0x33383b, [x, -0.25, 0]))
            for d in [Float(-6), 0, 6] {
                train.add(
                    Shape.box([1.5, 2.15, 2.75], teal, [x + d, 1.08, 0], round: 0.03),
                    Shape.box([0.5, 0.8, 2.78], glass, [x + d - 0.36, 1.6, 0], round: 0.04))
                train.add(
                    Shape.box([0.5, 0.8, 2.78], glass, [x + d + 0.36, 1.6, 0], round: 0.04),
                    Shape.box([0.02, 2.1, 2.79], 0x1a2022, [x + d, 1.08, 0], round: 0))
            }
        }
    }
    /// Odd numbers send it away. Even numbers bring the next one.
    override func cue(_ n: Int) {
        state = n % 2 == 1 ? .gone : .coming
        goal = n % 2 == 1 ? 90 : 0
        if n % 2 == 0 { at = -46 }
    }
    override func tick(_ dt: Float, _ t: Float) {
        let v: Float = state == .gone ? 2.5 + (at - 0) * 0.5 : max(0.5, (goal - at) * 1.1)
        at = min(goal, at + v * dt)
        if state == .coming && goal - at < 0.3 { state = .waiting }
        train.simdPosition.x = at
    }
}

/// Inside the train. London goes past the window.
final class CarriageSet: SetPiece {
    private let outside = SCNNode()
    override init() {
        super.init()
        backdrop = 0xbdd3dd
        turn = 0.36
        mark = [0.25, 0, 0.1]
        eye = [0.25, 1.45, 4.3]
        aim = [0, 1.06, 0]
        lens = 44
        let wall = Shape.paint(0xe6e5df, rough: 0.5)
        let floorPaint = Shape.paint(0x4d555a, rough: 0.6)
        let rail = 0xd9b24a
        root.add(
            Shape.box([8, 0.1, 4.2], floorPaint, [0, -0.05, 0.4], round: 0),
            Shape.box([8, 0.92, 0.12], wall, [0, 0.46, -1.35], round: 0),
            Shape.box([8, 0.62, 0.12], wall, [0, 2.36, -1.35], round: 0),
            Shape.box([8, 0.08, 4.0], wall, [0, 2.62, 0.4], round: 0),
            Shape.box([8, 0.03, 0.3], Shape.paint(0xffffff, rough: 0.2), [0, 2.57, 0.1]),
            Shape.box([8, 0.04, 0.22], 0x9aa1a4, [0, 0.93, -1.24]))
        for x in [Float(-3.4), -1.15, 1.15, 3.4] {
            root.addChildNode(Shape.box([0.34, 1.2, 0.13], wall, [x, 1.5, -1.35], round: 0.02))
        }
        for x in [Float(-1.95), -1.25, 1.55, 2.25] { seat(x) }
        root.add(
            Shape.rod([-0.72, 0, -0.55], [-0.72, 2.58, -0.55], 0.018, rail, metal: 0.4),
            Shape.rod([-3.8, 2.1, -0.55], [3.8, 2.1, -0.55], 0.015, rail, metal: 0.4))
        for i in 0..<14 { house(i) }
        let grass = floor("grass.jpg", 120, 14, 3)
        grass.simdPosition = [0, -1.0, -11]
        outside.addChildNode(grass)
        root.addChildNode(outside)
        for (seed, x, z, y) in [(37, Float(-1.75), Float(-0.62), Float(0.1)), (12, 1.9, -0.62, -0.1)] {
            let w = Walker(seed, close: true)
            w.person?.play("sit")
            w.root.simdPosition = [x, 0, z]
            w.root.simdEulerAngles.y = y
            root.addChildNode(w.root)
            riders.append(w)
        }
    }
    private var riders: [Walker] = []

    private func seat(_ x: Float) {
        let cloth = Shape.paint(0x35565e, rough: 1)
        let trim = Shape.paint(0x2a2f33, rough: 0.6)
        root.add(
            Shape.box([0.62, 0.14, 0.5], cloth, [x, 0.42, -0.95], round: 0.05),
            Shape.box([0.62, 0.76, 0.13], cloth, [x, 0.84, -1.18], round: 0.06),
            Shape.box([0.34, 0.17, 0.09], 0xd9b77c, [x, 1.16, -1.10], round: 0.04, rough: 1),
            Shape.box([0.5, 0.34, 0.36], trim, [x, 0.18, -1.0]))
    }
    private func house(_ i: Int) {
        let x = Float(i) * 4.2 - 28
        if i % 4 == 3 {
            let tree = Tree.real(1)
            tree.simdPosition = [x, -1, -8]
            tree.simdScale = [0.42, 0.42, 0.42]
            outside.addChildNode(tree)
            return
        }
        let wall = sheet("brick.jpg", 4.1, 5.4, 1.6, tint: [0xffffff, 0xf0e2cf, 0xdfe3e4][i % 3])
        wall.simdPosition = [x, 1.7, -7.4]
        let n = SCNNode()
        n.addChildNode(wall)
        for (wx, wy) in [(Float(-1), Float(1.0)), (1, 1.0), (-1, 3.0), (1, 3.0)] {
            n.add(
                Shape.box([0.95, 1.35, 0.05], 0xf1ece1, [x + wx, wy, -7.36], round: 0.01),
                Shape.box([0.8, 1.2, 0.06], 0x1f282d, [x + wx, wy, -7.35], round: 0, rough: 0.1))
        }
        n.addChildNode(Shape.box([4.2, 0.5, 0.8], 0x5a5f66, [x, 4.6, -7.5], round: 0.02))
        outside.addChildNode(n)
    }
    override func tick(_ dt: Float, _ t: Float) {
        outside.simdPosition.x = 16.8 - fmodf(t * 6.5, 16.8)
        root.simdPosition.y = sinf(t * 9) * 0.0025
        riders.forEach {
            $0.person?.play("sit")
            $0.person?.tick(dt)
        }
    }
}

/// A flight of steps, a pram, and somebody kind on the other end of it.
final class StepsSet: SetPiece {
    private let helper = Walker(19, close: true)
    private var pair: SCNNode?, down: Float = 0, dad: DadFigure?, carrying = false
    private static let rise: Float = 0.16, run: Float = 0.34, count = 14

    override init() {
        super.init()
        backdrop = 0x8d8a82
        turn = 0
        eye = [2.3, 1.25, 4.6]
        aim = [0, 0.95, 0.2]
        lens = 46
        let stone = Shape.paint(0xb4aa99, rough: 0.9)
        let nose = Shape.paint(0xe6dcc6, rough: 0.8)
        for i in 0..<StepsSet.count {
            let y = -Float(i) * StepsSet.rise
            let z = Float(i) * StepsSet.run - 2.0
            root.add(
                Shape.box([3.4, 2.4, StepsSet.run], stone, [0, y - 1.2, z], round: 0.01),
                Shape.box([3.4, 0.03, 0.05], nose, [0, y + 0.003, z + StepsSet.run / 2 - 0.02], round: 0.005))
        }
        for (x, yaw) in [(Float(-1.7), Float.pi / 2), (1.7, -Float.pi / 2)] {
            let wall = sheet("brick.jpg", 14, 9, 1.6)
            wall.simdEulerAngles.y = yaw
            wall.simdPosition = [x, 0.6, 0.5]
            if x < 0 { root.addChildNode(wall) }
            let slope = StepsSet.rise / StepsSet.run
            root.addChildNode(
                Shape.rod(
                    [x * 0.95, 0.95 + slope * 1.6, -3.6], [x * 0.95, 0.95 - slope * 4.6, 2.6], 0.025, 0x3a4144, metal: 0.6))
        }
        let back = sheet("brick.jpg", 8, 7, 1.6)
        let top = floor("pave.jpg", 8, 5, 1.6)
        back.simdPosition = [0, 2.6, -6]
        top.simdPosition = [0, 0, -4.6]
        root.add(back, top)
    }
    override func begin(_ pair: SCNNode, _ dad: DadFigure) {
        (self.pair, self.dad) = (pair, dad)
        dad.act = "shy"
        pair.simdPosition = [-0.35, 0, -3.5]
        helper.root.simdPosition = [0.95, 0, -2.75]
        helper.root.simdEulerAngles.y = .pi + 0.9
        root.addChildNode(helper.root)
        eye = [1.5, 1.45, 0.9]
        aim = [0.15, 1.0, -3.2]
    }
    /// Somebody has said yes. One at each end, and mind the third step.
    override func cue(_ n: Int) {
        guard n > 0, let pair, !carrying else { return }
        carrying = true
        dad?.act = "lift"
        helper.act = "lift"
        helper.root.simdPosition = [0, 0, 1.05]
        helper.root.simdEulerAngles.y = .pi
        pair.addChildNode(helper.root)
        eye = [2.0, 1.15, 4.3]
        aim = [0, 0.75, -0.3]
    }
    override func tick(_ dt: Float, _ t: Float) {
        helper.move(dt)
        guard carrying else { return }
        down = min(1, down + dt * 0.22)
        let z = -1.6 + down * 2.4
        pair?.simdPosition = [0, -(z + 2.0) / StepsSet.run * StepsSet.rise + 0.26, z]
        pair?.simdEulerAngles.x = 0.10
    }
}

/// A quiet bit of pavement, Dad, and somebody who has not been asked yet.
final class AskSet: SetPiece {
    private let helper = Walker(29, close: true)
    override init() {
        super.init()
        turn = 0.5
        mark = [-0.55, 0, 0]
        eye = [0.3, 1.45, 4.6]
        aim = [0.1, 1.0, 0]
        let ground = floor("pave.jpg", 14, 9, 2.4)
        let wall = sheet("brick.jpg", 14, 7, 1.6)
        wall.simdPosition = [0, 3.5, -2.8]
        helper.root.simdPosition = [1.15, 0, 0.1]
        helper.root.simdEulerAngles.y = -0.75
        root.add(ground, wall, helper.root)
    }
    override func begin(_ pair: SCNNode, _ dad: DadFigure) { dad.act = "shy" }
    override func cue(_ n: Int) { if n > 0 { helper.act = "hello" } }
    override func tick(_ dt: Float, _ t: Float) { helper.move(dt) }
}
