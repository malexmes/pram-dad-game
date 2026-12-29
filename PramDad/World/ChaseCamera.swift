import SceneKit
import UIKit

/// Follows Dad from behind, comes round to his face for the talking, and never looks through a house.
final class ChaseCamera {
    let node = SCNNode()
    private let lamp = SCNLight()
    var look: Float = 0
    /// Close enough to see his face, with a little light on it.
    var close = false { didSet { lamp.intensity = close ? 520 : 0 } }
    /// She is lying down, so look from higher up.
    var over = false
    /// For people who feel sick when the view swings: it cuts instead.
    var calm = false
    private var was = false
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
        var want: SIMD3<Float>
        var to: SIMD3<Float>
        var k: Float
        if close {
            let y = heading + (over ? 0.98 : 0.55)
            want = p + SIMD3(sinf(y), 0, cosf(y)) * (over ? 2.35 : 2.7) + [0, over ? 2.05 : 1.62, 0]
            to = p + SIMD3(sinf(heading), 0, cosf(heading)) * (over ? -0.3 : -0.45) + [0, over ? 0.92 : 1.12, 0]
            k = 3.2
        } else {
            let y = heading + look
            let f = SIMD3<Float>(sinf(y), 0, cosf(y))
            let back = room(p, f, walls)
            want = p - f * back + [0, 1.35 + back * 0.29, 0]
            to = p + f * 2.4 + [0, 1.2, 0]
            k = 2.6
        }
        let cut = calm && close != was
        was = close
        at += (want - at) * (cut ? 1 : min(1, dt * k))
        aim += (to - aim) * (cut ? 1 : min(1, dt * (k + 2.4)))
        if moving { look *= max(0, 1 - dt * 1.4) }
        show()
    }

    private func room(_ p: SIMD3<Float>, _ f: SIMD3<Float>, _ walls: Walls) -> Float {
        for q in stride(from: Float(1.5), through: 5.4, by: 0.5) {
            if walls.slide(Spot(Double(p.x - f.x * q), Double(p.z - f.z * q)), radius: 0.3).1 { return max(2.0, q - 0.4) }
        }
        return 5.4
    }

    private func show() {
        node.simdPosition = at
        node.simdLook(at: aim, up: [0, 1, 0], localFront: [0, 0, -1])
    }
}
