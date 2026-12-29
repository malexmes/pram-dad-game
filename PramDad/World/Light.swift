import SceneKit
import UIKit

/// Sky, sun and the light everything stands in.
enum Light {
    struct Mood { let sky: String, sun: CGFloat, warm: UIColor, fill: CGFloat, fog: Int, soft: CGFloat }
    static func mood(_ w: Weather, late: Bool) -> Mood {
        let gold = UIColor(red: 1, green: 0.86, blue: 0.68, alpha: 1)
        let day = UIColor(red: 1, green: 0.95, blue: 0.86, alpha: 1)
        let flat = UIColor(red: 0.94, green: 0.96, blue: 1, alpha: 1)
        switch w {
        case .rain: return Mood(sky: "sky-rain.jpg", sun: 320, warm: flat, fill: 1.25, fog: 0xa9b1b6, soft: 0.22)
        case .cloud: return Mood(sky: "sky-morning.jpg", sun: 700, warm: day, fill: 1.2, fog: 0xcfd2d3, soft: 0.4)
        default:
            return late
                ? Mood(sky: "sky-golden.jpg", sun: 1250, warm: gold, fill: 1.45, fog: 0xe0cdb2, soft: 0.6)
                : Mood(sky: "sky-noon.jpg", sun: 1250, warm: day, fill: 1.05, fog: 0xd3dbe0, soft: 0.6)
        }
    }
    static func apply(_ m: Mood, to scene: SCNScene, sun: SCNLight?) {
        let sky = UIImage(named: m.sky)
        scene.background.contents = sky
        scene.lightingEnvironment.contents = sky
        scene.lightingEnvironment.intensity = m.fill
        scene.fogColor = UIColor(m.fog)
        sun?.intensity = m.sun
        sun?.color = m.warm
        sun?.shadowColor = UIColor(red: 0.05, green: 0.06, blue: 0.12, alpha: m.soft)
    }
    /// The one sun. `reach` is how much ground its shadows cover, in metres each way.
    static func sun(_ reach: CGFloat) -> SCNLight {
        let s = SCNLight()
        s.type = .directional
        s.castsShadow = true
        s.shadowMapSize = CGSize(width: 2048, height: 2048)
        s.shadowSampleCount = 8
        s.shadowRadius = 2.5
        s.shadowBias = 0.02
        s.orthographicScale = reach
        s.zNear = 1
        s.zFar = 220
        s.automaticallyAdjustsShadowProjection = false
        s.shadowMode = .forward
        return s
    }
    /// One camera for the whole game, with the same gentle film look.
    static func camera(_ fov: CGFloat, near: Double, far: Double) -> SCNCamera {
        let c = SCNCamera()
        c.fieldOfView = fov
        c.zNear = near
        c.zFar = far
        c.wantsHDR = true
        c.wantsExposureAdaptation = false
        c.exposureOffset = 0.15
        c.saturation = 1.04
        c.contrast = 0.04
        return c
    }
}
