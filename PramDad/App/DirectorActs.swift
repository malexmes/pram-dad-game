import SceneKit
import SwiftUI

/// What is on the glass in front of an act, changed only when there is something new to show.
final class ActPlay: ObservableObject {
    struct Glass: Equatable {
        var hint = "", buttons: [String] = [], hold: String?, slide = false, meter: Double?, note: String?, white = false,
            spots: [CGPoint] = [], asking: Set<Int>?, lens = false, still = false
    }
    @Published var scene: ActScene?
    @Published var glass = Glass()
    @Published var seen = false
    @Published var x = 0.5  // where the thumb is
    let title: String, line: String, last: Bool  // the last scene of a day has nothing to do in it
    weak var view: SCNView?
    var done: (Double) -> Void = { _ in }
    init(title: String, line: String, last: Bool) { (self.title, self.line, self.last) = (title, line, last) }

    /// Once a frame.
    func refresh() {
        guard let s = scene else { return }
        let p = s.act.panel
        var g = Glass()
        (g.hint, g.buttons, g.hold, g.slide, g.note, g.white, g.lens, g.still) = (
            p.hint, p.buttons, p.hold, p.slide, p.note, p.white, p.lens, p.still
        )
        g.meter = p.meter.map { ($0 * 50).rounded() / 50 }
        g.asking = p.asking
        if let view, !p.targets.isEmpty {
            g.spots = p.targets.map {
                let q = view.projectPoint(SCNVector3($0.x, $0.y, $0.z))
                return CGPoint(x: CGFloat(q.x).rounded(), y: CGFloat(q.y).rounded())
            }
        }
        if g != glass { glass = g }
    }
}

extension Director {
    /// Has this stop got a scene of its own?
    func acted(_ stop: String) -> Bool { Acts.at(stop, months: 5, easy: false, seed: 1) != nil }

    /// A stop puts the street away first, so that there is only ever one big picture in memory. When something goes wrong on the way, the
    /// street stands still underneath instead, and the walk carries on from the same spot.
    func act(
        _ stop: String, title: String, easy: Bool = false, inStreet: Bool = false, done: @escaping (Double) -> Void
    ) {
        let e = min(Story.episodes.count, max(1, day?.episode ?? episode))
        let months = Story.episode(e).months
        guard let a = Acts.at(stop, months: months, easy: easy, seed: dice.next()) else { return done(1) }
        if inStreet { world?.stop() } else { close() }
        let last = stop.hasPrefix("end")
        let p = ActPlay(title: title, line: fresh(last ? Words.quiet : inStreet ? Words.brakes : Words.waits), last: last)
        p.done = { [weak self] q in
            guard let self else { return }
            if q < 0.4 && !easy && !last {
                self.sheet = .encore({ self.act(stop, title: title, easy: true, inStreet: inStreet, done: done) }, { done(q) })
            } else {
                done(q)
            }
        }
        play = p
        if !inStreet { screen = .act }
        sheet = nil
        bubble = nil
        if last { Sound.shared.tune("lullaby") }
        bot?.saw("\(inStreet ? "TURN" : "ACT") \(stop)\(easy ? " again" : "")")
        let look = me.look
        let stains = day?.stains ?? spilt
        let test = bot != nil
        DispatchQueue.global(qos: .userInitiated).async {
            let s = ActScene(a, look: look, episode: e, months: months, stains: stains)
            DispatchQueue.main.async { [weak self, weak p] in
                guard let self, let p, self.play === p else { return }
                s.auto = test
                s.paused = self.sheet != nil
                s.onEvents = { [weak self] in self?.happened($0, months) }
                s.onFrame = { [weak p] in p?.refresh() }
                s.onOver = { [weak self, weak p] in
                    guard let self, let p, self.play === p, let s = p.scene else { return }
                    self.spilt = self.day?.stains ?? []
                    if s.act.frame.stains > 0 {
                        self.day?.stains += [String](repeating: "carrot", count: min(4, s.act.frame.stains))
                    }
                    self.bot?.saw("\(inStreet ? "TURN" : "ACT") over \(stop) \(Int(s.act.quality * 100))")
                    p.done(s.act.quality)
                }
                p.scene = s
                p.refresh()
            }
        }
    }
    func shutAct() {
        play?.scene?.stop()
        play = nil
    }
    /// Something went wrong in the street, and this is how it is put right. The street is waiting where it was left.
    func muddle(_ id: String, title: String, done: @escaping (Double) -> Void) {
        guard case .street = screen, world != nil, acted(id) else { return done(1) }
        act(id, title: title, inStreet: true, done: done)
    }
    func backToTheStreet() {
        guard play != nil, case .street = screen else { return }
        shutAct()
        bubble = nil
        peeked = Date()
        world?.stick = .zero
        world?.run()
    }
    private func happened(_ all: [Acts.Event], _ months: Double) {
        for e in all {
            switch e {
            case .say(let who, let text): say(who == "baby" ? me.look.babyName : who, text, hold: 1.6, always: true)
            case .play(let s): sound(s, months)
            }
        }
    }
    private func sound(_ s: Acts.Sound, _ months: Double) {
        let cue: Sound.Cue
        switch s {
        case .pop: cue = .pop
        case .giggle: cue = months < 4 ? .coo : .giggle  // a real laugh comes at about four months
        case .good: cue = .good
        case .poor: cue = .poor
        case .coo: cue = .coo
        case .cry: cue = .cry
        case .honk: cue = .honk
        case .shutter: cue = .shutter
        case .prr: cue = .prr
        case .woof: cue = .woof
        case .fanfare: cue = .fanfare
        case .note: cue = .note
        case .step: cue = .step
        case .cheer: cue = .cheer
        }
        Sound.shared.play(cue, s == .cry ? 0.4 : s == .honk ? 0.35 : 0.6)
        switch s {
        case .good, .fanfare: Buzz.good()
        case .pop, .shutter, .prr, .note: Buzz.tap()
        case .poor: Buzz.thud()
        default: break
        }
    }
    /// The last thing that happens each day, before anybody mentions a score.
    func finale(_ n: Int) {
        act("end\(n)", title: "") { [weak self] _ in
            guard let self else { return }
            self.shutAct()
            Buzz.good()
            self.screen = .result
        }
    }
}
