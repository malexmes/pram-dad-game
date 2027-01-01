import SceneKit
import UIKit

/// Sky, sun and the light everything stands in.
enum Light {
    struct Mood {
        let sky: String, sun: CGFloat, warm: UIColor, fill: CGFloat, fog: Int, soft: CGFloat, lamps: Float, high: Float
    }
    static func mood(_ w: Weather, late: Bool) -> Mood {
        let gold = UIColor(red: 1, green: 0.79, blue: 0.55, alpha: 1)
        let day = UIColor(red: 1, green: 0.95, blue: 0.86, alpha: 1)
        let flat = UIColor(red: 0.94, green: 0.96, blue: 1, alpha: 1)
        switch w {
        case .rain:
            return Mood(sky: "sky-rain.jpg", sun: 520, warm: flat, fill: 1.6, fog: 0xb4bcc1, soft: 0.22, lamps: 0.45, high: 0.86)
        case .cloud:
            return Mood(sky: "sky-morning.jpg", sun: 700, warm: day, fill: 1.2, fog: 0xcfd2d3, soft: 0.4, lamps: 0.15, high: 0.86)
        default:
            return late
                ? Mood(
                    sky: "sky-golden.jpg", sun: 1500, warm: gold, fill: 1.35, fog: 0xe3c7a0, soft: 0.66, lamps: 0.7, high: 0.50)
                : Mood(sky: "sky-noon.jpg", sun: 1250, warm: day, fill: 1.05, fog: 0xd3dbe0, soft: 0.66, lamps: 0, high: 0.80)
        }
    }
    static func apply(_ m: Mood, to scene: SCNScene, sun: SCNLight?) {
        // Every street opens its own copy. When two shared one, the old street took the light away with it as it went,
        // and the new one stood in the dark for six seconds
        let name = "sky:" + m.sky
        if scene.rootNode.childNode(withName: name, recursively: false) == nil {
            let sky =
                Bundle.main.path(forResource: m.sky, ofType: nil).flatMap { UIImage(contentsOfFile: $0) } ?? UIImage(named: m.sky)
            scene.background.contents = sky
            scene.lightingEnvironment.contents = sky
            scene.rootNode.childNodes.filter { $0.name?.hasPrefix("sky:") == true }.forEach { $0.removeFromParentNode() }
            // and a little plain light that needs no picture, so that nothing can ever be black
            let plain = SCNNode()
            plain.name = name
            plain.light = SCNLight()
            plain.light?.type = .ambient
            scene.rootNode.addChildNode(plain)
        }
        let plain = scene.rootNode.childNode(withName: name, recursively: false)?.light
        plain?.intensity = 130 * m.fill
        plain?.color = UIColor(m.fog)
        scene.lightingEnvironment.intensity = m.fill * 0.9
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
        c.exposureOffset = 0.38
        c.saturation = 1.04
        c.contrast = 0.06
        c.bloomThreshold = 0.92
        c.bloomBlurRadius = 10
        c.vignettingIntensity = 0.22
        c.vignettingPower = 0.6
        polish(c, Comfort.shared.ease.level)
        return c
    }
    /// The soft shade in corners and the glow round lamps. Only while the phone is cool and has room to spare.
    static func polish(_ c: SCNCamera?, _ level: Int) {
        c?.bloomIntensity = level < 2 ? 0.35 : 0
        c?.screenSpaceAmbientOcclusionIntensity = level == 0 ? 0.8 : 0
        c?.screenSpaceAmbientOcclusionRadius = 0.7
        c?.screenSpaceAmbientOcclusionBias = 0.03
        c?.screenSpaceAmbientOcclusionDepthThreshold = 0.2
        c?.screenSpaceAmbientOcclusionNormalThreshold = 0.3
    }
}
