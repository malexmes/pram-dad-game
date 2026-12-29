import SceneKit
import UIKit

/// Small sets for the moments that are not in the street. The camera always sees Dad's face and the baby's.
final class Stage {
    enum Kind: String { case cover, home, platform, train, steps, ask }
    let scene = SCNScene(), camera = SCNNode()
    let dad: DadFigure, baby: BabyFigure, pram: PramFigure
    private let kind: Kind, cast = SCNNode(), set: SetPiece
    private var t: Float = 0, heard = 0, last: CFTimeInterval = 0, link: CADisplayLink?, target: Proxy?, stopped = false

    /// A display link keeps hold of its target, so it is given this instead of the stage.
    private final class Proxy {
        let f: (CADisplayLink) -> Void
        init(_ f: @escaping (CADisplayLink) -> Void) { self.f = f }
        @objc func go(_ l: CADisplayLink) { f(l) }
    }

    init(_ kind: Kind, look: Look, episode: Int, stains: [String] = [], mood: BabyMood = .happy, tired: Float = 0.2) {
        self.kind = kind
        dad = DadFigure(look: look, kit: episode - 1, stains: stains)
        baby = BabyFigure(look: look, months: Story.episode(episode).months)
        var seen = look
        if kind == .cover { seen.ahead = true }  // on the title page she looks at you
        pram = PramFigure(look: seen, episode: episode)
        switch kind {
        case .cover: set = ParkSet()
        case .home: set = HallSet()
        case .platform: set = PlatformSet()
        case .train: set = CarriageSet()
        case .steps: set = StepsSet()
        case .ask: set = AskSet()
        }
        pram.put(baby, episode: episode)
        baby.mood = mood
        if pram.cot && kind != .steps {
            pram.open = true
            set.turn += 0.5
            if kind != .home { set.mark.x += 0.42 }
            set.eye.y += 0.62
            set.aim.y -= 0.04
        }
        dad.tired = tired
        cast.add(dad.root, pram.root)
        dad.root.simdPosition = [0, 0, PramFigure.reach]
        dress()
        move(0.016)
    }
    /// Nothing moves until the first picture is up. Moving things while iOS is still making that picture holds up the whole screen.
    func run() {
        guard link == nil, !stopped else { return }
        let p = Proxy { [weak self] in self?.step($0) }
        target = p
        let l = CADisplayLink(target: p, selector: #selector(Proxy.go))
        l.add(to: .main, forMode: .common)
        link = l
    }

    /// Tells the set that something has happened: the train has gone, or somebody has said yes.
    func cue(_ n: Int) {
        if n != heard {
            heard = n
            set.cue(n)
        }
    }

    func stop() {
        stopped = true
        link?.invalidate()
        link = nil
    }
    deinit { link?.invalidate() }

    private func dress() {
        let sun = SCNNode()
        let fill = SCNNode()
        sun.light = Light.sun(kind == .cover ? 16 : 7)
        sun.simdPosition = [-9, 13, 12]
        sun.simdLook(at: [0, 0.5, 0], up: [0, 1, 0], localFront: [0, 0, -1])
        fill.light = SCNLight()
        fill.light?.type = .directional
        fill.light?.intensity = kind == .cover ? 900 : 480
        fill.light?.color = UIColor(red: 1, green: 0.95, blue: 0.89, alpha: 1)
        fill.simdPosition = [3, 2.4, 9]
        fill.simdLook(at: [0, 1, 0], up: [0, 1, 0], localFront: [0, 0, -1])
        Light.apply(Light.mood(.sun, late: kind == .cover), to: scene, sun: sun.light)
        if kind != .cover { scene.background.contents = UIColor(set.backdrop) }
        scene.rootNode.add(sun, fill, set.root, cast, camera)
        cast.simdPosition = set.mark
        cast.simdEulerAngles.y = set.turn
        dad.speed = set.pace
        camera.camera = Light.camera(set.lens, near: 0.1, far: 900)
        camera.simdPosition = set.eye
        camera.simdLook(at: set.aim, up: [0, 1, 0], localFront: [0, 0, -1])
        set.begin(cast, dad)
    }

    private func step(_ l: CADisplayLink) {
        let dt = Float(last == 0 ? 0.016 : min(0.05, l.timestamp - last))
        last = l.timestamp
        move(dt)
    }
    private func move(_ dt: Float) {
        t += dt
        SCNTransaction.begin()
        SCNTransaction.disableActions = true
        set.tick(dt, t)
        dad.tick(dt)
        baby.tick(dt)
        pram.tick(dt, speed: set.pace, rock: set.pace > 0 ? 0 : sinf(t * 1.6) * 0.010)
        camera.simdPosition = set.eye + [kind == .cover ? sinf(t * 0.22) * 0.35 : 0, 0, 0]
        camera.simdLook(at: set.aim, up: [0, 1, 0], localFront: [0, 0, -1])
        SCNTransaction.commit()
    }
}
