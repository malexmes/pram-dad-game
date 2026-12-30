import SwiftUI

/// What the screen needs to know about the playground.
final class GreenPlay: ObservableObject {
    @Published var scene: GreenScene?
    @Published var label: String?  // on the big button, when Dad is close enough
    @Published var hint = ""
    @Published var done = 0
    @Published var metres = 0
    @Published var seen = false
}

extension Director {
    /// In through the gate. With a day it is the last stop. Without one it is just a play.
    func enterGreen() {
        tap()
        close()
        let p = GreenPlay()
        green = p
        screen = .green
        Sound.shared.tune("together")
        let look = me.look
        let seed = dice.next()
        // the loading page is drawn first; the lawn is built behind it
        DispatchQueue.global(qos: .userInitiated).async {
            let s = GreenScene(look: look, seed: seed)
            DispatchQueue.main.async { [weak self, weak p] in
                guard let self, let p, self.green === p else { return }
                let still = MainActor.assumeIsolated { UIAccessibility.isReduceMotionEnabled }
                s.calm = self.me.settings.calmMotion || still
                s.paused = self.sheet != nil
                s.onEvents = { [weak self] in self?.heard($0) }
                p.scene = s
            }
        }
    }
    private func heard(_ all: [Green.Event]) {
        for e in all {
            switch e {
            case .say(let who, let text): say(who == "baby" ? me.look.babyName : who, text, hold: 2.6)
            case .pop:
                Sound.shared.play(.pop, 0.6)
                Buzz.tap()
            case .giggle: Sound.shared.play(.giggle, 0.6)
            case .good:
                Sound.shared.play(.good, 0.5)
                Buzz.good()
            case .over: greenOver()
            }
        }
    }
    /// Four times a second.
    func greenTick() {
        guard let p = green, let s = p.scene else { return }
        let g = s.green
        let label = g.near ? g.step.label : nil
        if p.label != label { p.label = label }
        if p.hint != g.turn.hint { p.hint = g.turn.hint }
        if p.done != g.done { p.done = g.done }
        let m = Int(g.dad.spot.far(g.target))
        if p.metres != m { p.metres = m }
    }
    private func greenOver() {
        guard let s = green?.scene else { return }
        let last = Story.episode(7).stops[2]
        if var d = day {
            let l = d.job(2, quality: s.green.quality)
            day = d
            save()
            over("Teapot Green", l, true) { [weak self] in
                self?.shutGreen()
                self?.screen = .extra
            }
        } else {
            over("Teapot Green", last.done, true) { [weak self] in
                self?.shutGreen()
                self?.screen = .pick
            }
        }
    }
    func shutGreen() {
        green?.scene?.stop()
        green = nil
        Sound.shared.tune("street")
    }
}
