import SwiftUI

/// Things that go wrong, and how they are put right.
extension Director {
    func spring(_ s: Spanner) {
        if across({ [weak self] in self?.spring(s) }) { return }
        flush()
        day?.hit(s)
        save()
        sheet = .hint(s)
        Sound.shared.play(s.id == "poo" ? .rumble : .pop)
        s.id == "poo" ? Buzz.thud() : Buzz.tap()
        world?.baby.mood = s.id == "poo" ? .proud : .amazed
        world?.dad.startled = 2
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.7) { [weak self] in
            if case .hint(let q) = self?.sheet, q.id == s.id { self?.sheet = .spanner(s) }
        }
    }
    func text(_ s: Spanner) -> String { s.id == "delay" ? Railway.hiccups[(day?.episode ?? 1) % Railway.hiccups.count] : s.text }
    func choose(_ s: Spanner, _ c: Choice) {
        tap()
        let end = { [weak self] (q: Double) in
            guard let self, var d = self.day else { return }
            let line = d.settle(s, c, quality: q)
            self.day = d
            self.world?.dad.mark(d.stains)
            if c.id == "cover" { self.world?.pram.cover.isHidden = false }
            self.save()
            if s.id == "works" { self.pastTheWorks(c) }
            self.over(s.id == "poo" ? "Dealt with" : s.title, line, q > 0.45) { [weak self] in self?.backToTheStreet() }
        }
        if case .street = screen, c.game != nil, acted("\(s.id).\(c.id)") {
            muddle("\(s.id).\(c.id)", title: c.label, done: end)
        } else if let g = c.game {
            sheet = .play(Trial(game: g, title: c.label, carry: s.id == "steps" || s.id == "works", done: end))
        } else {
            end(1)
        }
    }
    /// The end of a little game. A bad one can be tried once more, and the second go is easier.
    func scored(_ t: Trial, _ q: Double) { if q < 0.4 && !t.easy { sheet = .again(t, q) } else { t.done(q) } }
    func over(_ title: String, _ line: String, _ good: Bool, then: (() -> Void)? = nil) {
        after = then
        Sound.shared.play(good ? .good : .poor)
        good ? Buzz.good() : Buzz.bad()
        sheet = .outcome(title, line, good)
        world?.baby.mood = good ? .happy : .calm
    }
    func dismiss() {
        tap()
        sheet = nil
        let a = after
        after = nil
        a?()
    }
}
