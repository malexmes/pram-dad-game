import SceneKit
import UIKit

/// Follows Dad from behind, comes round to his face for the talking, and never looks through a house.
final class ChaseCamera {
    let node = SCNNode()
    private let lamp = SCNLight()
    var look: Float = 0
    /// Close enough to see his face, with a little light on it.
    var close = false { didSet { lamp.intensity = close ? 520 : 0 } }
    /// Somebody's head. While this is set, the camera is in front of it and nowhere else.
    weak var face: SCNNode?
    /// She is lying down, so look from higher up.
    var over = false
    /// For people who feel sick when the view swings: it cuts instead.
    var calm = false
    /// Something is happening on Dad's right (1) or left (-1): stand back a little and look that way. Not for people who like a steady view.
    var aside: Float = 0
    /// Dad is running: the view opens up a little and keeps up. Not for people who like a steady view.
    var fast = false
    private var lean: Float = 0, rush: Float = 0
    /// The next change between near and far is a cut, not a swing.
    var jump = false
    private var peeked = false
    private var was = false, side: Float = 0.55
    private var at = SIMD3<Float>(0, 4, 8), aim = SIMD3<Float>(0, 1, 0)

    init() {
        node.camera = Light.camera(50, near: 0.2, far: 1500)
        lamp.type = .directional
        lamp.intensity = 0
        lamp.color = UIColor(red: 1, green: 0.94, blue: 0.87, alpha: 1)
        node.light = lamp
    }

    /// Which way "up" on the thumb stick is.
    var bearing: Float { atan2f(aim.x - at.x, aim.z - at.z) }

    func snap(_ p: SIMD3<Float>, _ heading: Float) {
        let f = SIMD3<Float>(sinf(heading), 0, cosf(heading))
        at = p - f * 5.4 + [0, 2.9, 0]
        aim = p + f * 2.5 + [0, 1.2, 0]
        show()
    }

    func follow(_ p: SIMD3<Float>, _ heading: Float, moving: Bool, walls: Walls, _ dt: Float) {
        if let m = face?.simdWorldTransform {
            let v = m * SIMD4<Float>(0, 0, -1, 0)
            let c = m * SIMD4<Float>(0, 0.10, 0, 1)
            let f = simd_normalize(SIMD3(v.x, v.y, v.z))
            node.simdPosition = SIMD3(c.x, c.y, c.z) + f * 0.92 + [0, 0.14 * (1 - abs(f.y)), 0]
            node.simdLook(at: SIMD3(c.x, c.y - 0.05, c.z), up: [0, 1, 0], localFront: [0, 0, -1])
            lamp.intensity = 420
            peeked = true
            return
        }
        if peeked {
            peeked = false
            lamp.intensity = close ? 520 : 0
        }
        var want: SIMD3<Float>
        var to: SIMD3<Float>
        var k: Float
        if close {
            let far: Float = over ? 2.95 : 2.7
            if !was { side = clear(p, heading, far, walls) }
            let y = heading + side
            want = p + SIMD3(sinf(y), 0, cosf(y)) * far + [0, over ? 2.4 : 1.62, 0]
            to = p + SIMD3(sinf(heading), 0, cosf(heading)) * (over ? -0.3 : -0.45) + [0, over ? 0.62 : 1.12, 0]
            k = 3.2
        } else {
            let y = heading + look
            let f = SIMD3<Float>(sinf(y), 0, cosf(y))
            lean += ((calm ? 0 : aside) - lean) * min(1, dt * 2.5)
            let back = room(p, f, walls, 5.4 + abs(lean) * 1.5)
            let right = SIMD3<Float>(-f.z, 0, f.x) * lean * 0.65
            want = p - f * back + [0, 1.35 + back * 0.29, 0]
            to = p + f * 2.4 + [0, 1.2, 0] + right
            k = 2.6 + abs(lean) * 1.4 + rush * 1.6
        }
        let more: Float = fast && !close && !calm ? 1 : 0
        if abs(more - rush) > 0.002 {
            rush += (more - rush) * min(1, dt * 2.2)
            node.camera?.fieldOfView = CGFloat(50 + rush * 7)
        }
        let cut = (calm || jump) && close != was
        was = close
        at += (want - at) * (cut ? 1 : min(1, dt * k))
        aim += (to - aim) * (cut ? 1 : min(1, dt * (k + 2.4)))
        if moving { look *= max(0, 1 - dt * 1.4) }
        show()
    }

    /// The nearest angle to his face with nothing in the way.
    private func clear(_ p: SIMD3<Float>, _ heading: Float, _ far: Float, _ walls: Walls) -> Float {
        let best: Float = over ? 0.8 : 0.55
        for turn in [best, -best, 0.1, 1.2, -1.2, 1.7, -1.7] {
            let f = SIMD3<Float>(sinf(heading + turn), 0, cosf(heading + turn))
            let free = stride(from: Float(0.8), through: far + 0.8, by: 0.4).allSatisfy {
                !walls.slide(Spot(Double(p.x + f.x * $0), Double(p.z + f.z * $0)), radius: 0.35).1
            }
            if free { return turn }
        }
        return best
    }

    private func room(_ p: SIMD3<Float>, _ f: SIMD3<Float>, _ walls: Walls, _ most: Float) -> Float {
        for q in stride(from: Float(1.5), through: most, by: 0.5) {
            if walls.slide(Spot(Double(p.x - f.x * q), Double(p.z - f.z * q)), radius: 0.3).1 { return max(2.0, q - 0.4) }
        }
        return most
    }

    private func show() {
        node.simdPosition = at
        node.simdLook(at: aim, up: [0, 1, 0], localFront: [0, 0, -1])
    }
}
