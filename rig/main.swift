import SceneKit
import UIKit
import CoreText
import Metal
// Draws streets and scenes of the real app with Apple's own SceneKit, straight to pictures. Only for looking at.
setvbuf(stdout, nil, _IOLBF, 0)
for f in ["CabinCondensed-Bold", "CabinCondensed-Medium", "BowlbyOne-Regular", "PatrickHand-Regular"] {
    if let u = Bundle.main.url(forResource: f, withExtension: "ttf") { CTFontManagerRegisterFontsForURL(u as CFURL, .process, nil) } else { print("no font", f) }
}
guard let gpu = MTLCreateSystemDefaultDevice() else { print("no gpu"); exit(1) }
print("gpu", gpu.name, UIScreen.main.scale)
do { _ = try gpu.makeLibrary(source: "#include <metal_stdlib>\nusing namespace metal;\n" + Facade.sums + "\n" + Paving.sums, options: nil); print("sums compile") } catch { print("SUMS", String(describing: error).prefix(4000)) }
let size = CGSize(width: 590, height: 1278)
func shoot(_ s: SCNScene, _ cam: SCNNode, _ name: String) {
    let r = SCNRenderer(device: gpu, options: nil); r.scene = s; r.pointOfView = cam
    let a = Date(); _ = r.snapshot(atTime: 1, with: size, antialiasingMode: .multisampling4X)
    let b = Date(); var im = UIImage(); for k in 0..<3 { im = r.snapshot(atTime: 1.1 + Double(k) * 0.02, with: size, antialiasingMode: .multisampling4X) }
    print(name, "first", Int(b.timeIntervalSince(a) * 1000), "then", Int(Date().timeIntervalSince(b) * 1000 / 3), "ms")
    try? im.jpegData(compressionQuality: 0.9)?.write(to: URL(fileURLWithPath: "pics/\(name).jpg"))
}
func wait(_ t: Double) { RunLoop.main.run(until: Date().addingTimeInterval(t)) }
let streets: [(String, Double, Double, Double, Double, Weather, Bool)] = [
    ("1-borough", 2485, 358, 2460, 330, .sun, false), ("2-hampstead", -3540, -5240, -3482, -5362, .sun, false), ("3-covent", 469, -506, 520, -540, .sun, true),
    ("4-exmouth", 1146, -2068, 1180, -2078, .rain, true), ("5-museum", 204, -1294, 109, -1188, .cloud, false), ("6-stjohns", -2794, -2725, -2709, -2581, .sun, true),
    ("7-stjames", -156, 454, -353, 542, .sun, false), ("8-river", 1845, -72, 1840, -140, .sun, false), ("9-river", 1846, -66, 1790, -96, .sun, true)]
let only = CommandLine.arguments.dropFirst()
var look = Look()
for (n, x, z, tx, tz, w, late) in streets where only.isEmpty || only.contains(where: n.contains) {
    autoreleasepool {
        let s = SCNScene(), city = City(s), at = Spot(x, z), sun = SCNNode()
        let m = Light.mood(w, late: late)
        sun.light = Light.sun(34); sun.simdEulerAngles = [-m.high, 0.75, 0]; s.rootNode.addChildNode(sun)
        Light.apply(m, to: s, sun: sun.light); s.fogDensityExponent = 1.3; s.fogStartDistance = 170; s.fogEndDistance = 640
        city.day(evening: m.lamps, wet: w == .rain ? 1 : 0, rich: 1)
        var ok = false; city.stream(at, all: true) { ok = true }
        let t = Date(); while !ok && Date().timeIntervalSince(t) < 60 { wait(0.1) }; wait(0.3); city.stream(at, all: true); wait(1.5)
        let h = Float(atan2(tx - x, tz - z)), f = SIMD3<Float>(sinf(h), 0, cosf(h)), p = SIMD3<Float>(Float(x), 0.12, Float(z))
        let b = Float(0.75), a = -m.high; sun.simdPosition = p + [sinf(b) * cosf(a) * 118, -sinf(a) * 118, cosf(b) * cosf(a) * 118]
        let dad = DadFigure(look: look, kit: 0), baby = BabyFigure(look: look, months: 8), pram = PramFigure(look: look, episode: 1), rig = SCNNode()
        rig.add(dad.root, pram.root); dad.root.simdPosition = [0, 0, PramFigure.reach]; pram.put(baby, episode: 1); rig.simdPosition = p; rig.simdEulerAngles.y = h; s.rootNode.addChildNode(rig)
        let c = SCNNode(); c.camera = Light.camera(50, near: 0.2, far: 1500); c.simdPosition = p - f * 5.4 + [0, 2.9, 0]; c.simdLook(at: p + f * 2.5 + [0, 1.2, 0], up: [0, 1, 0], localFront: [0, 0, -1]); s.rootNode.addChildNode(c)
        shoot(s, c, n)
        if n.hasPrefix("4") {  // the same street again, pushed close to the shops, a step at a time
            for k in 0..<4 { let r: SIMD3<Float> = [-f.z, 0, f.x]; let o: Float = k % 2 == 0 ? 3.5 : -3.5; let along: SIMD3<Float> = f * (Float(k) * 3); let g: SIMD3<Float> = p + along + r * o; rig.simdPosition = g; let back: SIMD3<Float> = f * 5.4; let up: SIMD3<Float> = [0, 2.9, 0]; c.simdPosition = g - back + up; shoot(s, c, n + "-awning at \(k)") }
        }
        city.clear()
    }
}
let acts: [(String, Double, Int)] = [("clipboard.baby", 8, 3), ("museum", 11, 4), ("russell", 11, 4), ("poo.table", 2, 1), ("end4", 11, 4), ("covent", 16, 5), ("bankside", 2, 1), ("end7", 30, 7)]
for (id, months, day) in acts where only.isEmpty || only.contains(where: id.contains) {
    autoreleasepool {
        guard let a = Acts.at(id, months: months, easy: false, seed: 7) else { print("no act", id); return }
        let s = ActScene(a, look: look, episode: day, months: months, stains: [])
        s.auto = true; s.run(); wait(5); s.stop(); shoot(s.scene, s.camera, "act-" + id)
    }
}
print("DONE")
