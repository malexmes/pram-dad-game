import Foundation

/// How a thumb becomes a walk with a pram: forward, round a corner, or gently backwards. No drawing, so that it can be tested.
public struct Steer {
    public var heading: Float = 0, speed: Float = 0  // speed is below zero when he backs up
    public private(set) var backing = false
    private var spin: Float = 0
    public static let back: Float = 0.95  // metres a second, looking over his shoulder

    public init() {}

    public static func wrap(_ a: Float) -> Float {
        let d = a.truncatingRemainder(dividingBy: 2 * .pi)
        return d > .pi ? d - 2 * .pi : d < -.pi ? d + 2 * .pi : d
    }

    /// `x` is right and `y` is down, as on the screen, each from -1 to 1. `bearing` is the way the camera looks and `top` the most speed there
    /// may be. `way` is the direction of the arrows: when the thumb is nearly straight ahead, the pram leans that way by itself.
    public mutating func step(x: Float, y: Float, bearing: Float, top: Float, way: Float? = nil, dt: Float) {
        let far = min(1, hypotf(x, y))
        let push = far < 0.12 ? 0 : min(1, (far - 0.12) / 0.58)  // full speed well before the edge of the ring
        guard push > 0 else {
            backing = false
            spin = 0
            speed -= speed * min(1, dt * 7)
            if abs(speed) < 0.03 { speed = 0 }
            return
        }
        let a = atan2f(x, -y)
        backing = abs(a) > (backing ? 1.9 : 2.35)
        var d: Float
        if backing {
            let off = a > 0 ? a - .pi : a + .pi
            d = Steer.wrap(bearing - off * 0.7 - heading)
        } else {
            d = Steer.wrap(bearing - a * (0.6 + 0.4 * min(1, abs(a) / 1.2)) - heading)  // small movements of the thumb stay small
            if let way, abs(a) < 0.4 {
                let p = Steer.wrap(way - heading)
                if abs(p) < 0.8 { d = d * 0.55 + p * 0.45 }
            }
        }
        let most: Float = backing ? 1.1 : 2.8
        spin += (max(-most, min(most, d * 4.6)) - spin) * min(1, dt * 11)
        heading = Steer.wrap(heading + spin * dt)
        let want = backing ? -Steer.back * push : push * top * (abs(d) > 1.2 ? 0.45 : 1)
        speed += (want - speed) * min(1, dt * (abs(want) < abs(speed) ? 7 : 4.5))
    }
}
