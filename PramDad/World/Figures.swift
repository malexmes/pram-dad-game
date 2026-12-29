import SceneKit
import UIKit

extension UIColor {
    convenience init(_ h: Int) { self.init(red: CGFloat(h >> 16 & 255) / 255, green: CGFloat(h >> 8 & 255) / 255, blue: CGFloat(h & 255) / 255, alpha: 1) }
}
/// Everybody is built from soft shapes, in code. No scans, no borrowed models.
enum Clay {
    private static var store: [Int: SCNMaterial] = [:]
    static func paint(_ c: Int, shine: CGFloat = 0.12) -> SCNMaterial { let key = c << 4 | Int(shine * 10); if let m = store[key] { return m }; let m = SCNMaterial(); m.lightingModel = .blinn; m.diffuse.contents = UIColor(c); m.specular.contents = UIColor(white: shine, alpha: 1); m.shininess = 0.3; store[key] = m; return m }
    static func ball(_ r: SIMD3<Float>, _ c: Int, _ p: SIMD3<Float> = .zero, seg: Int = 20, shine: CGFloat = 0.12) -> SCNNode { let g = SCNSphere(radius: 1); g.segmentCount = seg; g.firstMaterial = paint(c, shine: shine); let n = SCNNode(geometry: g); n.simdScale = r; n.simdPosition = p; return n }
    static func rod(_ a: SIMD3<Float>, _ b: SIMD3<Float>, _ r: Float, _ c: Int, shine: CGFloat = 0.12) -> SCNNode { let d = b - a, L = simd_length(d), g = SCNCapsule(capRadius: CGFloat(r), height: CGFloat(L + r * 2)); g.radialSegmentCount = 12; g.capSegmentCount = 5; g.firstMaterial = paint(c, shine: shine); let n = SCNNode(geometry: g); n.simdPosition = (a + b) / 2; if L > 0.0001 { n.simdOrientation = simd_quatf(from: [0, 1, 0], to: d / L) }; return n }
    static func box(_ s: SIMD3<Float>, _ c: Int, _ p: SIMD3<Float> = .zero, round: CGFloat = 0.02, shine: CGFloat = 0.12) -> SCNNode { let g = SCNBox(width: CGFloat(s.x), height: CGFloat(s.y), length: CGFloat(s.z), chamferRadius: round); g.chamferSegmentCount = 3; g.firstMaterial = paint(c, shine: shine); let n = SCNNode(geometry: g); n.simdPosition = p; return n }
    static func ring(_ R: CGFloat, _ r: CGFloat, _ c: Int, _ p: SIMD3<Float>, _ e: SIMD3<Float> = .zero, shine: CGFloat = 0.12) -> SCNNode { let g = SCNTorus(ringRadius: R, pipeRadius: r); g.ringSegmentCount = 24; g.pipeSegmentCount = 10; g.firstMaterial = paint(c, shine: shine); let n = SCNNode(geometry: g); n.simdPosition = p; n.simdEulerAngles = e; return n }
    static func drum(_ r: CGFloat, _ h: CGFloat, _ c: Int, _ p: SIMD3<Float>, _ e: SIMD3<Float> = .zero) -> SCNNode { let g = SCNCylinder(radius: r, height: h); g.radialSegmentCount = 20; g.firstMaterial = paint(c); let n = SCNNode(geometry: g); n.simdPosition = p; n.simdEulerAngles = e; return n }
}
extension SCNNode { @discardableResult func add(_ n: SCNNode...) -> SCNNode { n.forEach(addChildNode); return self } }

enum Palette {
    static let skin = [0xf6cfb2, 0xe5ac85, 0xc4865c, 0x8d5a3b, 0x5f3b28], hair = [0x2a211d, 0x5b3a25, 0xb5793a, 0xc7502f, 0x8d8a88]
    static let hats = [0xf2b632, 0xe5647a, 0x5fa8a0, 0x7d6bb5, 0xf4efe6], prams = [0x1f5f58, 0xc8402f, 0x27406b, 0xe0a52c, 0x6b7f56]
    struct Kit { let shirt: Int, gilet: Int?, trousers: Int, shoes: Int, scarf: Int?, name: String }
    /// Dad's wardrobe goes downhill with every episode. That is the joke.
    static let kits: [Kit] = [
        Kit(shirt: 0xcfe0f2, gilet: 0x27406b, trousers: 0xc9a877, shoes: 0x7a4b2c, scarf: 0xc8402f, name: "Ironed shirt, best gilet"),
        Kit(shirt: 0xe9c7c7, gilet: 0x4c5f3a, trousers: 0x3e4d66, shoes: 0xe9e4da, scarf: 0xe0a52c, name: "Second-best shirt"),
        Kit(shirt: 0xfbfaf6, gilet: nil, trousers: 0x3e4d66, shoes: 0x7a4b2c, scarf: 0x1f5f58, name: "White shirt. Why"),
        Kit(shirt: 0xd9823b, gilet: 0x5d6470, trousers: 0x5b5148, shoes: 0xe9e4da, scarf: 0x7d6bb5, name: "Radiator collection"),
        Kit(shirt: 0x9aa7a0, gilet: 0xa33b32, trousers: 0x6e7f94, shoes: 0x3a3a3a, scarf: 0xf4efe6, name: "Gilet, no questions"),
        Kit(shirt: 0x40566e, gilet: 0xe0a52c, trousers: 0x4a4a4a, shoes: 0xe9e4da, scarf: 0xc8402f, name: "The gilet returns"),
    ]
}

/// Pram Dad: big heart, big gilet, small amount of sleep.
final class DadFigure {
    let root = SCNNode(), hips = SCNNode(), chest = SCNNode(), head = SCNNode(), legs = [SCNNode(), SCNNode()], shins = [SCNNode(), SCNNode()], arms = [SCNNode(), SCNNode()], fore = [SCNNode(), SCNNode()], lids = [SCNNode(), SCNNode()], brows = [SCNNode(), SCNNode()], bags = SCNNode(), mouth = SCNNode(), stains = SCNNode(), scarf = SCNNode()
    private var t: Float = 0, blink: Float = 2
    var tired: Float = 0.2, happy: Float = 0.6, speed: Float = 0, pushing = true, startled: Float = 0

    init(look: Look, kit: Int, stains marks: [String] = []) {
        let k = Palette.kits[kit % 6], skin = Palette.skin[look.skin % 5], hair = Palette.hair[look.hair % 5], shirt = k.shirt
        root.addChildNode(hips); hips.simdPosition = [0, 0.88, 0]
        hips.add(Clay.ball([0.20, 0.17, 0.165], k.trousers))
        for (i, s) in [Float(-1), 1].enumerated() {
            legs[i].simdPosition = [s * 0.105, -0.03, 0]; hips.addChildNode(legs[i]); legs[i].add(Clay.rod([0, 0, 0], [0, -0.36, 0], 0.088, k.trousers), shins[i]); shins[i].simdPosition = [0, -0.39, 0]
            shins[i].add(Clay.rod([0, 0, 0], [0, -0.33, 0], 0.07, k.trousers), Clay.ball([0.075, 0.06, 0.135], k.shoes, [0, -0.41, 0.045]), Clay.box([0.13, 0.03, 0.25], 0xf7f3ea, [0, -0.455, 0.045], round: 0.014))
        }
        hips.addChildNode(chest); chest.simdPosition = [0, 0.10, 0]
        chest.add(Clay.ball([0.225, 0.31, 0.19], shirt, [0, 0.24, 0]), Clay.ball([0.20, 0.17, 0.19], shirt, [0, 0.07, 0.035]))   // a modest, honest tummy
        if let g = k.gilet { for (y, w, d) in [(Float(0.02), CGFloat(0.200), Float(0.95)), (0.115, 0.212, 0.92), (0.21, 0.212, 0.88), (0.305, 0.200, 0.84), (0.39, 0.170, 0.80)] { let q = Clay.ring(w, 0.056, g, [0, y, 0.012]); q.simdScale = [1, 1, d]; chest.addChildNode(q) }; chest.add(Clay.box([0.035, 0.40, 0.02], shirt, [0, 0.22, 0.232]), Clay.ring(0.115, 0.034, g, [0, 0.47, 0.0])) }
        scarf.add(Clay.ring(0.105, 0.042, k.scarf ?? 0xc8402f, [0, 0.50, 0.005]), Clay.rod([0.07, 0.47, 0.12], [0.10, 0.24, 0.235], 0.036, k.scarf ?? 0xc8402f)); chest.addChildNode(scarf)
        // the tote bag he got free and will never stop using
        chest.add(Clay.rod([0.15, 0.46, 0.0], [-0.26, 0.02, 0.05], 0.014, 0xeadfc6), Clay.box([0.08, 0.30, 0.28], 0xf0e6cf, [-0.29, -0.10, 0.02], round: 0.03), Clay.drum(0.055, 0.084, 0x2f7a52, [-0.29, -0.09, 0.02], [0, 0, .pi / 2]))
        for (i, s) in [Float(-1), 1].enumerated() {
            arms[i].simdPosition = [s * 0.225, 0.39, 0]; chest.addChildNode(arms[i]); arms[i].add(Clay.rod([0, 0, 0], [s * 0.02, -0.24, 0], 0.062, shirt), fore[i]); fore[i].simdPosition = [s * 0.022, -0.27, 0]
            fore[i].add(Clay.rod([0, 0, 0], [0, -0.13, 0], 0.052, shirt), Clay.rod([0, -0.16, 0], [0, -0.21, 0], 0.040, skin), Clay.ball([0.052, 0.06, 0.05], skin, [0, -0.265, 0.005]))
        }
        chest.addChildNode(head); head.simdPosition = [0, 0.60, 0.01]; head.simdScale = [1.16, 1.16, 1.16]
        head.add(Clay.rod([0, -0.10, -0.005], [0, 0, 0], 0.062, skin), Clay.ball([0.128, 0.155, 0.135], skin, [0, 0.10, 0]), Clay.ball([0.115, 0.085, 0.115], skin, [0, 0.03, 0.022]), Clay.ball([0.026, 0.030, 0.032], skin, [0, 0.085, 0.142]), Clay.ball([0.022, 0.036, 0.018], skin, [-0.130, 0.09, 0]), Clay.ball([0.022, 0.036, 0.018], skin, [0.130, 0.09, 0]))
        if look.beard > 0 { let b = look.beard == 1 ? hair : 0x8d8a88; head.add(Clay.ball([0.118, 0.082, 0.112], b, [0, 0.005, 0.026], shine: 0), Clay.ball([0.022, 0.05, 0.05], b, [-0.112, 0.055, 0.02], shine: 0), Clay.ball([0.022, 0.05, 0.05], b, [0.112, 0.055, 0.02], shine: 0), Clay.ball([0.046, 0.014, 0.022], b, [0, 0.050, 0.136], shine: 0)) }
        // hair that has been slept on, briefly, on one side
        head.add(Clay.ball([0.137, 0.105, 0.138], hair, [0, 0.175, -0.020], shine: 0.05), Clay.ball([0.075, 0.05, 0.065], hair, [0.045, 0.255, 0.045], shine: 0.05), Clay.ball([0.06, 0.045, 0.06], hair, [-0.05, 0.25, 0.03], shine: 0.05)); let tuft = Clay.rod([0.02, 0.26, -0.08], [0.055, 0.335, -0.115], 0.017, hair); head.add(tuft, Clay.rod([-0.01, 0.26, -0.08], [-0.015, 0.325, -0.125], 0.014, hair))
        for (i, s) in [Float(-1), 1].enumerated() {
            head.add(Clay.ball([0.030, 0.034, 0.016], 0xffffff, [s * 0.050, 0.118, 0.122], shine: 0.4), Clay.ball([0.0145, 0.017, 0.009], 0x2b2320, [s * 0.047, 0.115, 0.1375], shine: 0.9))
            lids[i].add(Clay.ball([0.034, 0.038, 0.019], skin)); lids[i].simdPosition = [s * 0.050, 0.148, 0.121]; head.addChildNode(lids[i])
            brows[i].add(Clay.rod([-0.028, 0, 0], [0.028, 0, 0], 0.0085, hair)); brows[i].simdPosition = [s * 0.050, 0.172, 0.130]; head.addChildNode(brows[i])
            bags.add(Clay.ball([0.029, 0.010, 0.010], 0x9a7fa0, [s * 0.050, 0.076, 0.127], shine: 0))
        }
        head.addChildNode(bags); mouth.simdPosition = [0, 0.022, 0.137]; head.addChildNode(mouth); mouth.add(Clay.ball([0.036, 0.013, 0.010], 0x7a2f2f, shine: 0)); chest.addChildNode(stains); mark(marks)
    }
    /// What has happened today stays on him until he gets home.
    func mark(_ m: [String]) {
        stains.childNodes.forEach { $0.removeFromParentNode() }
        for (i, s) in m.prefix(5).enumerated() { let c = ["coffee": 0x5a3a22, "milk": 0xffffff, "shirt": 0xb98a2f, "scarf": 0xb98a2f][s] ?? 0xe07b2a, x = Float([0.10, -0.09, 0.05, -0.12, 0.12][i]), y = Float([0.36, 0.28, 0.17, 0.12, 0.24][i]); let b = Clay.ball([0.045, 0.040, 0.012], c, [x, y, 0.232 - abs(x) * 0.35], seg: 10, shine: 0); stains.add(b, Clay.ball([0.016, 0.020, 0.010], c, [x + 0.045, y - 0.035, 0.222 - abs(x) * 0.35], seg: 8, shine: 0)) }
    }
    func tick(_ dt: Float) {
        t += dt * (1 + speed * 1.75); blink -= dt; if blink < -0.12 { blink = Float.random(in: 1.4...4) }; startled = max(0, startled - dt)
        let go = min(1, speed / 1.2), a = sinf(t * 2.6) * go, lift = abs(cosf(t * 2.6)) * go
        for i in 0..<2 { let s: Float = i == 0 ? 1 : -1, w = a * s; legs[i].simdEulerAngles.x = -w * 0.62; shins[i].simdEulerAngles.x = max(0, -cosf(t * 2.6 + (i == 0 ? 0 : .pi))) * go * 0.95 + 0.04 }
        hips.simdPosition.y = 0.885 + lift * 0.035 - tired * 0.02; hips.simdEulerAngles.y = a * 0.07; hips.simdEulerAngles.z = a * 0.03
        chest.simdEulerAngles.x = (pushing ? 0.13 + go * 0.05 : 0.02) + tired * 0.11 + sinf(t * 0.9) * 0.012; chest.simdEulerAngles.y = -a * 0.06
        head.simdEulerAngles = [-0.10 + tired * 0.16 + sinf(t * 0.45) * 0.03, sinf(t * 0.31) * 0.18 * (1 - go), sinf(t * 0.6) * 0.03 * tired]
        for i in 0..<2 { let s: Float = i == 0 ? -1 : 1; if pushing { arms[i].simdEulerAngles = [-0.62, 0, s * -0.05]; fore[i].simdEulerAngles = [-0.86, 0, s * -0.10] } else { arms[i].simdEulerAngles = [sinf(t * 1.1) * 0.05 + a * (i == 0 ? 0.4 : -0.4), 0, s * 0.12]; fore[i].simdEulerAngles = [-0.25, 0, 0] } }
        let shut: Float = blink < 0 ? 0.036 : tired * 0.022 - startled * 0.02; for l in lids { l.simdPosition.y = 0.156 - shut }
        for (i, b) in brows.enumerated() { let s: Float = i == 0 ? -1 : 1; b.simdPosition.y = 0.172 + startled * 0.022 + (1 - happy) * 0.006; b.simdEulerAngles.z = s * (-(1 - happy) * 0.38 - tired * 0.10) }
        bags.opacity = CGFloat(min(1, tired * 1.3)); mouth.simdScale = [0.8 + happy * 0.35, startled > 0 ? 2.4 : 0.6 + happy * 0.9, 1]; scarf.isHidden = false
    }
}

enum BabyMood: String { case happy, calm, sad, crying, asleep, amazed, proud }

/// The baby. Very cute, and knows it. A woolly hat with ears, big eyes and round cheeks. Our own design.
final class BabyFigure {
    let root = SCNNode(), head = SCNNode(), eyes = SCNNode(), shut = SCNNode(), smile = SCNNode(), wail = SCNNode(), oh = SCNNode(), tears = SCNNode(), hands = [SCNNode(), SCNNode()], cheeks = SCNNode()
    var mood: BabyMood = .calm { didSet { if mood != oldValue { face() } } }
    private var t: Float = 0, blink: Float = 3
    init(look: Look, months: Double) {
        let skin = Palette.skin[look.babySkin % 5], hat = Palette.hats[look.hat % 5], grow = Float(0.86 + min(months, 24) / 24 * 0.34), suit = [0xf4efe6, 0xa9cfd0, 0xf2b9a0, 0xc9d59a, 0xb9a9d9][(look.hat + 1) % 5]
        root.simdScale = [grow, grow, grow]
        root.add(Clay.ball([0.105, 0.125, 0.09], suit, [0, 0.03, 0]), Clay.rod([-0.05, -0.05, 0.03], [-0.075, -0.075, 0.15], 0.036, suit), Clay.rod([0.05, -0.05, 0.03], [0.075, -0.075, 0.15], 0.036, suit), Clay.ball([0.034, 0.045, 0.032], months > 12 ? 0xc8402f : suit, [-0.08, -0.06, 0.19]), Clay.ball([0.034, 0.045, 0.032], months > 12 ? 0xc8402f : suit, [0.08, -0.06, 0.19]))
        for (i, s) in [Float(-1), 1].enumerated() { hands[i].simdPosition = [s * 0.095, 0.08, 0.02]; hands[i].add(Clay.rod([0, 0, 0], [s * 0.05, -0.03, 0.09], 0.030, suit), Clay.ball([0.029, 0.029, 0.029], skin, [s * 0.055, -0.03, 0.125])); root.addChildNode(hands[i]) }
        root.addChildNode(head); head.simdPosition = [0, 0.235, 0.01]
        head.add(Clay.ball([0.132, 0.122, 0.122], skin), Clay.ball([0.052, 0.044, 0.035], skin, [-0.072, -0.040, 0.082]), Clay.ball([0.052, 0.044, 0.035], skin, [0.072, -0.040, 0.082]), Clay.ball([0.014, 0.012, 0.013], skin, [0, -0.018, 0.124]))
        cheeks.add(Clay.ball([0.024, 0.017, 0.010], 0xf08a80, [-0.078, -0.036, 0.108], shine: 0), Clay.ball([0.024, 0.017, 0.010], 0xf08a80, [0.078, -0.036, 0.108], shine: 0)); cheeks.opacity = 0.65; head.addChildNode(cheeks)
        // knitted hat: a dome, a thick ribbed brim and two ears, one of which has flopped
        head.add(Clay.ball([0.139, 0.120, 0.131], hat, [0, 0.040, -0.012], shine: 0), Clay.ball([0.045, 0.048, 0.026], hat, [-0.092, 0.142, -0.01], shine: 0), Clay.ball([0.024, 0.026, 0.012], 0xf7d9c4, [-0.092, 0.142, 0.012], shine: 0)); let flop = SCNNode(); flop.simdPosition = [0.100, 0.130, 0]; flop.simdEulerAngles = [0.7, 0, -0.5]; flop.add(Clay.ball([0.045, 0.048, 0.026], hat, [0, 0.012, 0], shine: 0), Clay.ball([0.024, 0.026, 0.012], 0xf7d9c4, [0, 0.012, 0.022], shine: 0)); head.addChildNode(flop)
        let brim = Clay.ring(0.119, 0.024, hat, [0, 0.050, -0.004], [0.10, 0, 0], shine: 0); brim.simdScale = [1.05, 1.0, 1.0]; head.addChildNode(brim)
        for s in [Float(-1), 1] { eyes.add(Clay.ball([0.0225, 0.0275, 0.012], 0x2a1e1a, [s * 0.050, 0.004, 0.113], shine: 1), Clay.ball([0.0075, 0.009, 0.005], 0xffffff, [s * 0.050 + 0.007, 0.014, 0.1235], shine: 1), Clay.ball([0.0035, 0.004, 0.003], 0xffffff, [s * 0.050 - 0.006, -0.004, 0.1238], shine: 1)); let c = Clay.ring(0.019, 0.0042, 0x5b3a30, [s * 0.050, 0.004, 0.116], [.pi / 2, 0, 0]); c.simdScale = [1, 1, 0.45]; shut.addChildNode(c); tears.add(Clay.ball([0.011, 0.016, 0.008], 0x9fdcf2, [s * 0.062, -0.028, 0.120], shine: 1)) }
        smile.add(Clay.ball([0.027, 0.016, 0.010], 0x9b3a3d, [0, -0.058, 0.111], shine: 0), Clay.ball([0.015, 0.006, 0.006], 0xf09a94, [0, -0.066, 0.119], shine: 0), Clay.box([0.012, 0.007, 0.004], 0xffffff, [0, -0.048, 0.121], round: 0.002)); wail.add(Clay.ball([0.034, 0.033, 0.012], 0x8b2f35, [0, -0.062, 0.108], shine: 0), Clay.ball([0.020, 0.012, 0.008], 0xf09a94, [0, -0.080, 0.115], shine: 0)); oh.add(Clay.ball([0.012, 0.014, 0.008], 0x9b3a3d, [0, -0.060, 0.115], shine: 0))
        head.add(eyes, shut, smile, wail, oh, tears); face()
    }
    private func face() { eyes.isHidden = mood == .asleep || mood == .crying || mood == .proud; shut.isHidden = !eyes.isHidden; smile.isHidden = !(mood == .happy || mood == .proud); wail.isHidden = mood != .crying; oh.isHidden = !(mood == .calm || mood == .amazed || mood == .asleep || mood == .sad); tears.isHidden = !(mood == .crying); oh.simdScale = mood == .amazed ? [1.7, 1.7, 1] : mood == .sad ? [1.8, 0.4, 1] : [0.9, 0.6, 1] }
    func tick(_ dt: Float) {
        t += dt; blink -= dt; if blink < -0.12 { blink = Float.random(in: 2...5) }; if !eyes.isHidden { eyes.simdScale.y = blink < 0 ? 0.12 : mood == .amazed ? 1.15 : 1 }
        let shake: Float = mood == .crying ? sinf(t * 22) * 0.05 : 0, breathe = sinf(t * (mood == .asleep ? 1.4 : 2.4))
        head.simdEulerAngles = mood == .asleep ? [0.24 + breathe * 0.02, 0.18, 0.22] : [mood == .crying ? -0.22 : sinf(t * 0.7) * 0.07, sinf(t * 0.53) * 0.35 + shake, sinf(t * 0.9) * 0.06]
        for (i, h) in hands.enumerated() { let s: Float = i == 0 ? -1 : 1, k: Float = mood == .crying ? 9 : mood == .happy ? 6 : 1.6, w: Float = mood == .asleep ? 0.02 : mood == .crying || mood == .happy ? 0.55 : 0.16; h.simdEulerAngles.x = -0.3 - w * (1 + sinf(t * k + s)) * 0.8 }
    }
}

/// The pram changes as the baby grows: carrycot, pushchair, then a buggy she will not sit in.
final class PramFigure {
    let root = SCNNode(), body = SCNNode(), seat = SCNNode(), wheels: [SCNNode], cup = SCNNode(), cover = SCNNode()
    private var roll: Float = 0, bounce: Float = 0
    init(look: Look, episode: Int) {
        let c = Palette.prams[look.pram % 5], dark = 0x2c3136, tan = 0xb27a4a; var w: [SCNNode] = []
        for (x, z, r) in [(Float(-0.27), Float(-0.30), CGFloat(0.15)), (0.27, -0.30, 0.15), (-0.20, 0.36, 0.105), (0.20, 0.36, 0.105)] { let n = SCNNode(); n.simdPosition = [x, Float(r), z]; n.add(Clay.ring(r - 0.024, 0.026, dark, .zero, [0, 0, .pi / 2]), Clay.ring(r - 0.055, 0.008, 0xd9d4c8, .zero, [0, 0, .pi / 2], shine: 0.7), Clay.drum(0.026, 0.07, 0xd9d4c8, .zero, [0, 0, .pi / 2])); for k in 0..<4 { let a = Float(k) * .pi / 4; n.addChildNode(Clay.rod([0, cosf(a) * Float(r - 0.05), sinf(a) * Float(r - 0.05)], [0, -cosf(a) * Float(r - 0.05), -sinf(a) * Float(r - 0.05)], 0.005, 0xd9d4c8, shine: 0.7)) }; root.addChildNode(n); w.append(n) }
        wheels = w; root.addChildNode(body)
        for s in [Float(-1), 1] { body.add(Clay.rod([s * 0.25, 0.15, -0.30], [s * 0.22, 0.52, 0.10], 0.015, 0x9aa0a4, shine: 0.7), Clay.rod([s * 0.20, 0.11, 0.36], [s * 0.23, 0.62, -0.22], 0.015, 0x9aa0a4, shine: 0.7), Clay.rod([s * 0.23, 0.62, -0.22], [s * 0.23, 0.98, -0.50], 0.015, 0x9aa0a4, shine: 0.7)) }
        body.add(Clay.rod([-0.23, 0.98, -0.50], [0.23, 0.98, -0.50], 0.021, tan), Clay.rod([-0.25, 0.15, -0.30], [0.25, 0.15, -0.30], 0.012, 0x9aa0a4), Clay.box([0.38, 0.13, 0.42], dark, [0, 0.27, 0.0], round: 0.05), Clay.ball([0.10, 0.07, 0.12], 0xf0e6cf, [0.05, 0.35, 0.02]), Clay.ball([0.07, 0.06, 0.09], 0xe5647a, [-0.09, 0.35, -0.04]))
        cup.simdPosition = [0.30, 0.90, -0.42]; cup.add(Clay.ring(0.042, 0.007, dark, [0, 0.03, 0]), Clay.drum(0.037, 0.105, 0x2f7a52, [0, 0.03, 0]), Clay.drum(0.041, 0.018, 0xf4efe6, [0, 0.09, 0]), Clay.drum(0.0385, 0.035, tan, [0, 0.035, 0])); body.addChildNode(cup)
        let deep = episode <= 2; seat.simdPosition = [0, deep ? 0.66 : 0.60, 0.06]; body.addChildNode(seat)
        if deep { // carrycot
            seat.add(Clay.ball([0.235, 0.155, 0.40], c, [0, -0.045, 0.0]), Clay.ball([0.195, 0.10, 0.345], 0xf4efe6, [0, 0.055, 0.0]), Clay.ring(0.215, 0.018, tan, [0, 0.045, 0])); if let r = seat.childNodes.last { r.simdScale = [1, 1, 1.75] }
        } else { seat.add(Clay.box([0.36, 0.09, 0.32], c, [0, -0.02, 0.06], round: 0.04), Clay.box([0.36, 0.50, 0.09], c, [0, 0.22, -0.13], round: 0.045), Clay.box([0.28, 0.42, 0.03], 0xf4efe6, [0, 0.22, -0.08], round: 0.015), Clay.rod([-0.18, 0.13, 0.25], [0.18, 0.13, 0.25], 0.022, tan), Clay.rod([-0.18, 0.13, 0.25], [-0.18, 0.10, -0.10], 0.018, dark), Clay.rod([0.18, 0.13, 0.25], [0.18, 0.10, -0.10], 0.018, dark), Clay.box([0.34, 0.03, 0.15], dark, [0, -0.17, 0.27], round: 0.012)) }
        // hood: three padded hoops, folded back so that everybody can see the baby
        for (k, a) in [Float(-0.95), -0.55, -0.15].enumerated() { let g = SCNTorus(ringRadius: 0.235, pipeRadius: 0.052); g.ringSegmentCount = 28; g.firstMaterial = Clay.paint(k == 2 ? c : c, shine: 0.05); let n = SCNNode(geometry: g); n.simdPosition = [0, deep ? 0.06 : 0.30, -0.17]; n.simdEulerAngles = [.pi / 2 + a * 0.75, 0, 0]; n.simdScale = [1, 1, 1.05]; seat.addChildNode(n) }
        // mobile of toys on the bar
        if episode == 2 || episode == 3 { seat.add(Clay.rod([-0.20, 0.24, 0.16], [0.20, 0.24, 0.16], 0.009, tan), Clay.ball([0.030, 0.030, 0.030], 0xf2b632, [-0.10, 0.19, 0.16]), Clay.ball([0.030, 0.030, 0.030], 0xe5647a, [0, 0.18, 0.16]), Clay.ball([0.030, 0.030, 0.030], 0x5fa8a0, [0.10, 0.19, 0.16])) }
        let film = SCNBox(width: 0.46, height: 0.52, length: 0.66, chamferRadius: 0.14), m = SCNMaterial(); m.lightingModel = .blinn; m.diffuse.contents = UIColor(white: 1, alpha: 1); m.transparency = 0.22; m.specular.contents = UIColor.white; film.firstMaterial = m; cover.geometry = film; cover.simdPosition = [0, 0.16, 0.04]; cover.isHidden = true; seat.addChildNode(cover)
    }
    func put(_ b: BabyFigure, episode: Int) { b.root.simdPosition = episode <= 2 ? [0, 0.10, -0.05] : [0, 0.10, 0.00]; b.root.simdEulerAngles = episode <= 2 ? [-0.55, 0, 0] : [-0.12, 0, 0]; seat.addChildNode(b.root) }
    func knock() { bounce = 1 }
    func tick(_ dt: Float, speed: Float, rock: Float = 0) { roll += speed * dt / 0.15; for (i, w) in wheels.enumerated() { w.simdEulerAngles.x = roll * (i < 2 ? 1 : 1.43) }; bounce = max(0, bounce - dt * 2.4); body.simdPosition.y = sinf(bounce * 14) * bounce * 0.035 + (speed > 0.2 ? sinf(roll * 3) * 0.003 : 0); body.simdEulerAngles.x = sinf(bounce * 12) * bounce * 0.07 + rock }
}

/// People in the street. Light enough for a crowd.
final class Walker {
    let root = SCNNode(), legs = [SCNNode(), SCNNode()], arms = [SCNNode(), SCNNode()]; var at = SIMD2<Float>(0, 0), way: Float = 0, pace: Float = 1.2, t = Float.random(in: 0...6), stop: Float = 0, turn: Float = 0, said: Float = 0
    init(_ seed: Int) {
        func p(_ a: [Int], _ k: Int) -> Int { a[(seed &* 31 &+ k &* 17 &+ (seed >> 2)) & 0x7fffffff % a.count] }
        let coat = p([0x35506b, 0xb8493a, 0xd9a441, 0x4d6b50, 0x7a5a78, 0x2f3338, 0xe8ddc8, 0x5f8f96], 1), leg = p([0x2f3640, 0x4a5a72, 0x6b5a48, 0x3b3b3b], 2), skin = p(Palette.skin, 3), hair = p(Palette.hair, 4), h = 0.92 + Float((seed &* 7) & 15) / 80
        root.simdScale = [h, h, h]
        for (i, s) in [Float(-1), 1].enumerated() { legs[i].simdPosition = [s * 0.09, 0.84, 0]; legs[i].add(Clay.rod([0, 0, 0], [0, -0.70, 0], 0.075, leg), Clay.ball([0.065, 0.05, 0.12], 0x2b2624, [0, -0.79, 0.04], seg: 8)); arms[i].simdPosition = [s * 0.235, 1.38, 0]; arms[i].add(Clay.rod([0, 0, 0], [s * 0.03, -0.46, 0.02], 0.055, coat), Clay.ball([0.045, 0.05, 0.045], skin, [s * 0.035, -0.55, 0.03], seg: 8)); root.add(legs[i], arms[i]) }
        root.add(Clay.ball([0.225, 0.36, 0.17], coat, [0, 1.17, 0], seg: 14), Clay.ball([0.115, 0.135, 0.12], skin, [0, 1.66, 0.01], seg: 14), Clay.ball([0.124, 0.11, 0.124], hair, [0, 1.71, -0.025], seg: 12))
        for s in [Float(-1), 1] { root.add(Clay.ball([0.013, 0.017, 0.008], 0x2a1e1a, [s * 0.042, 1.67, 0.122], seg: 6)) }
        switch seed % 5 { case 0: root.add(Clay.ball([0.135, 0.07, 0.135], coat, [0, 1.77, -0.01], seg: 12), Clay.ball([0.035, 0.035, 0.035], 0xf4efe6, [0, 1.86, 0], seg: 8)); case 1: root.add(Clay.box([0.28, 0.36, 0.14], p([0xe0a52c, 0x1f5f58, 0xc8402f], 6), [0, 1.22, -0.22], round: 0.05)); case 2: root.add(Clay.ring(0.10, 0.045, p([0xc8402f, 0xf2b632, 0x7d6bb5], 5), [0, 1.50, 0.01])); case 3: root.add(Clay.ball([0.06, 0.09, 0.05], hair, [0, 1.62, -0.14], seg: 8)); default: root.add(Clay.drum(0.036, 0.10, 0xf4efe6, [0.27, 0.92, 0.10])) }
        root.enumerateHierarchy { n, _ in n.castsShadow = false }
    }
    func tick(_ dt: Float) { let go: Float = stop > 0 ? 0 : 1; t += dt * pace * 4.2 * go; let a = sinf(t) * 0.5 * go; legs[0].simdEulerAngles.x = a; legs[1].simdEulerAngles.x = -a; arms[0].simdEulerAngles.x = -a * 0.7; arms[1].simdEulerAngles.x = a * 0.7; root.simdPosition = [at.x, 0.12 + abs(cosf(t)) * 0.02 * go, at.y]; root.simdEulerAngles.y = way }
}

enum Props {
    static func car(_ c: Int) -> SCNNode { let n = SCNNode(); n.add(Clay.box([1.72, 0.62, 4.0], c, [0, 0.62, 0], round: 0.24, shine: 0.6), Clay.box([1.50, 0.62, 2.1], 0x6f8d9e, [0, 1.12, -0.12], round: 0.24, shine: 0.9), Clay.box([1.42, 0.10, 1.7], c, [0, 1.42, -0.12], round: 0.05, shine: 0.6)); for (x, z) in [(Float(-0.80), Float(-1.25)), (0.80, -1.25), (-0.80, 1.25), (0.80, 1.25)] { n.addChildNode(Clay.drum(0.32, 0.20, 0x2a2d30, [x, 0.32, z], [0, 0, .pi / 2])) }; for s in [Float(-0.58), 0.58] { n.add(Clay.ball([0.15, 0.09, 0.05], 0xfff4cf, [s, 0.66, 1.98], seg: 8), Clay.ball([0.13, 0.07, 0.04], 0xc8302a, [s, 0.68, -1.99], seg: 8)) }; let f = n.flattenedClone(); f.castsShadow = false; return f }
    /// The coffee cart: a yellow trike with a striped roof. You can see it from half a street away, which is the point.
    static func cart(_ name: String) -> SCNNode {
        let n = SCNNode(); n.add(Clay.box([1.7, 0.85, 0.85], 0xf2b632, [0, 0.72, 0], round: 0.08), Clay.box([1.8, 0.07, 1.0], 0xb27a4a, [0, 1.17, 0], round: 0.03), Clay.box([0.55, 0.36, 0.42], 0xc9ced1, [-0.4, 1.38, -0.1], round: 0.05, shine: 0.8), Clay.drum(0.035, 0.11, 0xf4efe6, [0.2, 1.26, 0.15]), Clay.drum(0.035, 0.11, 0xf4efe6, [0.32, 1.26, 0.18]), Clay.drum(0.26, 0.09, 0x2a2d30, [-0.72, 0.28, 0.44], [.pi / 2, 0, 0]), Clay.drum(0.26, 0.09, 0x2a2d30, [0.72, 0.28, 0.44], [.pi / 2, 0, 0])); for x in [Float(-0.82), 0.82] { n.addChildNode(Clay.rod([x, 1.15, -0.4], [x, 2.25, -0.4], 0.025, 0x7a5a3a)) }
        for k in 0..<7 { n.addChildNode(Clay.box([0.29, 0.06, 1.35], k % 2 == 0 ? 0xc8402f : 0xfbfaf5, [Float(k - 3) * 0.29, 2.28, 0.1], round: 0.02)) }
        let f = n.flattenedClone(), t = SCNText(string: name, extrusionDepth: 0.5); t.font = UIFont(name: "BowlbyOne-Regular", size: 10) ?? .boldSystemFont(ofSize: 10); t.flatness = 0.4; t.firstMaterial = Clay.paint(0x1b2430); let q = SCNNode(geometry: t), (a, b) = t.boundingBox, w = b.x - a.x, k = min(0.026, 1.5 / w); q.simdScale = [k, k, k]; q.simdPosition = [-(a.x + w / 2) * k, 0.62, 0.43]; let r = SCNNode(); r.add(f, q); let man = Walker(23); man.root.simdPosition = [0.1, 0, -0.95]; r.addChildNode(man.root); return r
    }
    static func arrow() -> SCNNode { let p = UIBezierPath(); p.move(to: CGPoint(x: -0.42, y: -0.22)); p.addLine(to: CGPoint(x: 0, y: 0.20)); p.addLine(to: CGPoint(x: 0.42, y: -0.22)); p.addLine(to: CGPoint(x: 0.42, y: 0.10)); p.addLine(to: CGPoint(x: 0, y: 0.52)); p.addLine(to: CGPoint(x: -0.42, y: 0.10)); p.close(); let s = SCNShape(path: p, extrusionDepth: 0.02), m = SCNMaterial(); m.lightingModel = .constant; m.diffuse.contents = UIColor(0xffc931); s.firstMaterial = m; let n = SCNNode(geometry: s); n.simdEulerAngles.x = .pi / 2; let r = SCNNode(); r.addChildNode(n); r.castsShadow = false; n.castsShadow = false; return r }
    static func beacon(_ c: Int, _ h: Float = 30) -> SCNNode { let g = SCNCylinder(radius: 1.5, height: CGFloat(h)), m = SCNMaterial(); m.lightingModel = .constant; m.diffuse.contents = UIColor(c); m.transparency = 0.24; m.writesToDepthBuffer = false; m.isDoubleSided = true; g.firstMaterial = m; let n = SCNNode(geometry: g); n.simdPosition.y = h / 2; n.castsShadow = false; let r = SCNNode(); r.add(n, Clay.ring(1.5, 0.10, c, [0, 0.2, 0])); return r }
    /// Something worth pointing at.
    static func sight(_ k: Int) -> SCNNode {
        let r = SCNNode(); switch k % 4 {
        case 0: for q in 0..<4 { let a = Float(q) * 1.7; r.add(Clay.ball([0.09, 0.09, 0.14], 0x8d97a3, [cosf(a) * 0.4, 0.13, sinf(a) * 0.4], seg: 10), Clay.ball([0.05, 0.06, 0.05], 0x5f7d78, [cosf(a) * 0.4, 0.27, sinf(a) * 0.4 + 0.11], seg: 8), Clay.ball([0.013, 0.013, 0.03], 0xe0a52c, [cosf(a) * 0.4, 0.27, sinf(a) * 0.4 + 0.17], seg: 6)) }
        case 1: let c = 0xd99a55; r.add(Clay.ball([0.13, 0.14, 0.27], c, [0, 0.34, 0], seg: 12), Clay.ball([0.12, 0.12, 0.12], c, [0, 0.56, 0.27], seg: 12), Clay.ball([0.055, 0.05, 0.08], 0xf6e5cc, [0, 0.52, 0.38], seg: 8), Clay.ball([0.022, 0.018, 0.018], 0x2a1e1a, [0, 0.55, 0.46], seg: 6), Clay.ball([0.035, 0.08, 0.03], 0xa9703a, [-0.10, 0.60, 0.25], seg: 8), Clay.ball([0.035, 0.08, 0.03], 0xa9703a, [0.10, 0.60, 0.25], seg: 8), Clay.rod([0, 0.42, -0.26], [0, 0.62, -0.36], 0.028, c)); for (x, z) in [(Float(-0.07), Float(0.16)), (0.07, 0.16), (-0.07, -0.16), (0.07, -0.16)] { r.addChildNode(Clay.rod([x, 0.05, z], [x, 0.25, z], 0.035, c)) }; for s in [Float(-0.042), 0.042] { r.addChildNode(Clay.ball([0.015, 0.018, 0.01], 0x2a1e1a, [s, 0.59, 0.375], seg: 6)) }
        case 2: r.add(Clay.rod([0, 0, 0], [0, 1.4, 0], 0.012, 0xffffff)); for (q, c) in [0xc8402f, 0xf2b632, 0x5fa8a0].enumerated() { let a = Float(q) * 2.1; r.addChildNode(Clay.ball([0.20, 0.24, 0.20], c, [cosf(a) * 0.2, 1.62 + Float(q) * 0.12, sinf(a) * 0.2], seg: 14, shine: 0.7)) }
        default: let w = Walker(41); r.add(w.root, Clay.box([0.34, 0.13, 0.10], 0xb27a4a, [0, 1.22, 0.22], round: 0.05), Clay.rod([0.1, 1.22, 0.22], [0.52, 1.42, 0.22], 0.022, 0x7a4b2c)); w.arms[0].simdEulerAngles.x = -0.9; w.arms[1].simdEulerAngles.x = -0.9 }
        return r
    }
}
