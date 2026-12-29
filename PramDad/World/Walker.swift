import SceneKit
import UIKit

/// Somebody else having a day in London.
final class Walker {
    struct Folk: Decodable { let speed: Float, dyes: [[[Float]]] }
    static let folk: [String: Folk] = Places.read("crowd", [String: Folk].self) ?? [:],
        names = folk.keys.filter { !["builder", "sweeper", "dad", "chore_man"].contains($0) }.sorted()
    let root = SCNNode(), person: Person?
    var at = SIMD2<Float>(0, 0), way: Float = 0, pace: Float = 1.2, stop: Float = 0, turn: Float = 0, said: Float = 0,
        act: String?
    private var skip: Float = 0, n = 0
    init(_ seed: Int, close: Bool = false) {
        let id = Walker.names.isEmpty ? "" : Walker.names[(seed * 7 + 3) % Walker.names.count]
        let f = Walker.folk[id]
        let d = f.map { $0.dyes[seed % max(1, $0.dyes.count)] } ?? []
        person = Person(
            id, dyes: d.map { $0.count > 2 ? SIMD3($0[0], $0[1], $0[2]) : SIMD3(1, 1, 1) }, part: close ? .whole : .half,
            start: "idle")
        n = seed
        pace = f?.speed ?? 1.2
        if let person {
            root.addChildNode(person.root)
            let s = 0.95 + Float(seed * 37 % 10) * 0.01
            person.root.simdScale = [s, s, s]
        }
    }
    var far = false
    func tick(_ dt: Float) {
        root.simdPosition = [at.x, root.simdPosition.y, at.y]
        root.simdEulerAngles.y = way
        move(dt)
    }
    func move(_ dt: Float) {
        skip += dt
        n += 1
        if far && n % 3 != 0 { return }
        person?.play(act ?? (stop > 0 ? "idle" : "walk"))
        person?.tick(skip, ground: pace * skip)
        skip = 0
    }
}
