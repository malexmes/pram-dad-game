import SceneKit
import UIKit

enum BabyMood: String { case happy, calm, sad, crying, asleep, amazed, proud }

/// The baby. Two bodies carry her from two months to nearly two years, each at the size and with the head of her age.
final class BabyFigure {
    enum Place { case cot, seat, feet }
    let root = SCNNode(), months: Double, size: Float
    private let look: Look, grown: Growth
    private var self_: Person?, shown = ""
    var speed: Float = 0, act: String?, gaze: Float = 0
    private var closet: [String: Person] = [:]  // one for each face she has pulled today
    var place: Place = .seat {
        didSet {
            if place != oldValue {
                shown = ""
                wear()
            }
        }
    }
    var mood: BabyMood = .calm { didSet { if mood != oldValue { wear() } } }
    var older: Bool { months >= 10 }
    private let light: Bool  // half the triangles, for the other children
    init(look: Look, months: Double, light: Bool = false, feet: Bool = false) {
        self.look = look
        self.light = light
        self.months = months
        grown = Growth.at(months)
        size = grown.length / 1.75
        place = feet ? .feet : months < 6 ? .cot : .seat
        wear()
    }
    private var face: String {
        switch mood {
        case .happy, .proud: return "happy"
        case .calm, .sad: return "calm"
        case .crying: return "crying"
        case .asleep: return "asleep"
        case .amazed: return "amazed"
        }
    }
    private var clip: String {
        if let act { return act }
        switch place {
        case .cot: return mood == .happy || mood == .crying || mood == .amazed ? "lieup" : "lie"
        case .feet: return speed > 1.7 ? "dash" : abs(speed) > 0.1 ? "toddle" : mood == .crying ? "up" : "stand"
        case .seat:
            return mood == .crying ? "wail" : mood == .asleep ? "doze" : mood == .happy || mood == .proud ? "play" : "rest"
        }
    }
    private func wear() {
        let id = (older ? "tot_" : "baby_") + Family.id(look.baby) + "_" + face
        guard id != shown else { return }
        if let p = closet[id + "\(place)"] { return put(p, id) }
        let f = Family.at(look.baby)
        let hat = Palette.hat(look)
        let knit = older ? hat : f.knit
        guard
            let p = Person(
                id,
                dyes: Family.dyes([
                    f.babyHair, knit, knit, older ? 0x4a5f78 : 0x8aa0a8, older ? 0x8a5c38 : 0xb98f5e, hat, 0xf2eee2
                ]), part: place == .feet ? (light ? .half : .whole) : .above, start: clip)
        else { return }
        p.headSize = grown.head
        p.root.simdScale = [size, size, size]
        if !light { closet[id + "\(place)"] = p }
        put(p, id)
    }
    private func put(_ p: Person, _ id: String) {
        if let s = self_ {
            p.follow(s)
            s.root.removeFromParentNode()
        }
        self_ = p
        shown = id
        root.addChildNode(p.root)
    }
    /// Where the head is, for a hat or a bottle.
    var crown: SCNNode? { self_?.crown }
    var headSize: Float { grown.head }
    func tick(_ dt: Float) {
        self_?.gaze = gaze
        self_?.play(clip)
        self_?.tick(dt, ground: speed * dt / size)
    }
}
