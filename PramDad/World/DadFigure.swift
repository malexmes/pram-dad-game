import SceneKit
import UIKit

/// Pram Dad. Same trousers since Tuesday.
final class DadFigure {
    static let pace: Float = 2.2  // metres a second, at a walk
    let root = SCNNode()
    private var man: Person?
    private let kit: Int, look: Look
    private(set) var marks: [String] = []
    var tired: Float = 0.2, happy: Float = 0.6, speed: Float = 0, jogs = false, pushing = true, startled: Float = 0, act: String?
    /// "" is tired but fond, as he usually is; "glad" and "wow" are what his face does when she does something.
    var face = "" { didSet { if face != oldValue { wear() } } }
    private var closet: [String: (who: Person, marks: [String])] = [:]
    init(look: Look, kit: Int, stains: [String] = []) {
        self.look = look
        self.kit = max(0, kit) % Palette.kits.count
        marks = stains
        wear()
    }
    private func wear() {
        let id = "dad_" + Family.id(look.dad) + (face.isEmpty ? "" : "_" + face)
        if closet[id] == nil {
            let f = Family.at(look.dad)
            let k = Palette.kits[kit]
            guard
                let p = Person(
                    id,
                    dyes: Family.dyes([
                        f.hair, kit == 0 ? f.shirt : k.shirt, Palette.gilet(look), kit == 0 ? f.trousers : k.trousers, f.shoes,
                        f.bag, 0xb08040
                    ]), start: "idle", stains: DadFigure.spill(marks))
            else { return }
            closet[id] = (p, marks)
        }
        guard let p = closet[id]?.who, p !== man else { return }
        if closet[id]?.marks != marks {
            p.repaint(DadFigure.spill(marks))
            closet[id]?.marks = marks
        }
        if let m = man {
            p.follow(m)
            m.root.removeFromParentNode()
        }
        man = p
        root.addChildNode(p.root)
    }
    var crown: SCNNode? { man?.crown }
    private static func spill(_ m: [String]) -> [(Int, Int)] {
        m.prefix(5).enumerated().map {
            (["coffee": 0x5a3a22, "milk": 0xfaf6ea, "shirt": 0xb98a2f, "scarf": 0xb98a2f][$1] ?? 0xe07b2a, $0 * 3 + 1)
        }
    }
    func mark(_ m: [String]) {
        guard m != marks else { return }
        marks = m
        man?.repaint(DadFigure.spill(m))
        for (id, c) in closet where c.who === man { closet[id]?.marks = m }
    }
    func tick(_ dt: Float) {
        startled = max(0, startled - dt)
        guard let man else { return }
        man.play(act ?? (abs(speed) > 0.12 ? (jogs ? "run" : tired > 0.75 ? "tired" : "walk") : "idle"))
        man.tick(dt, ground: act == "lift" ? 0.62 * dt : jogs ? speed * dt : max(-1, min(speed, speed > 2.5 ? 2.4 : 1.8)) * dt)
    }
}
