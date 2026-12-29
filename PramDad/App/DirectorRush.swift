import SwiftUI

/// Runs All at Once. The rules are in `Rush`. This joins them to the street, the sounds and the screens.
extension Director {
    func startRush() {
        tap()
        close()
        day = nil
        result = nil  // so that the baby is shown at eight months, whatever was played before
        episode = 3
        bubble = nil
        sheet = nil
        let r = Rush(seed: UInt64.random(in: 1...UInt64.max))
        rush = r
        tell { $0.note { $0.began("all at once") } }
        guard let p = Places.all.stops[r.place] else { return leave() }
        screen = .wander
        let w = open()
        w.shop = true
        w.weather(.cloud)
        w.go(to: Spot(p.sx, p.sz), goal: Spot(p.x, p.z))
        left = 999
    }

    // MARK: on the way

    /// Four times a second, once the street is ready.
    func rushTick(_ w: World, _ beat: Int) {
        guard sheet == nil, var r = rush, let way = w.trail?.left(w.at) else { return }
        let new = r.walk(part: 1 - way / max(1, w.total), seconds: 0.25)
        rush = r
        w.baby.mood =
            r.open.contains(.cry) ? .crying : giggling ? .happy : r.open.contains(.rain) ? .amazed : r.calm > 70 ? .happy : .calm
        w.dad.happy = Float(r.calm / 100)
        for m in new { began(m, w) }
        guard sheet == nil else { return }
        if new.isEmpty {
            if beat % 9 == 0, let p = r.phone {
                Sound.shared.play(p == .home ? .ring : .buzz, 0.55)
                Buzz.tap()
            }
            if beat % 22 == 11, r.open.contains(.cry) { Sound.shared.play(.cry, 0.4) }
            if beat % 26 == 0 {
                say("Dad", fresh(r.open.last.flatMap { Rush.mutters[$0] } ?? Rush.quiet))
            }
        }
    }
    private func began(_ m: Rush.Moment, _ w: World) {
        w.dad.startled = 1
        switch m {
        case .home: Sound.shared.play(.ring, 0.6)
        case .work: Sound.shared.play(.buzz, 0.6)
        case .cry: Sound.shared.play(.cry, 0.45)
        case .rain:
            w.weather(.rain)
            w.pram.cover.isHidden = true
            Sound.shared.play(.pop)
        case .pile:
            Buzz.thud()
            pile()
            return
        }
        Buzz.tap()
        if let l = Rush.mutters[m] { say("Dad", fresh(l)) }
    }
    private func pile() {
        guard sheet == nil else { return }
        if across({ [weak self] in self?.pile() }) { return }
        sheet = .moment(.pile)
    }
    func answer(_ m: Rush.Moment) {
        guard sheet == nil, rush?.open.contains(m) == true else { return }
        if across({ [weak self] in self?.answer(m) }) { return }
        tap()
        bubble = nil
        sheet = .moment(m)
    }

    // MARK: dealing with it

    /// What each button on a moment's card does. The first choice is 0.
    func deal(_ m: Rush.Moment, choice i: Int) {
        guard let r = rush else { return }
        tap()
        switch m {
        case .home:
            let honest = i % 2 == 1
            settle(m, honest ? 1 : 0.8, "Home", r.reply(honest: honest))
        case .cry:
            let s = Rush.soothing[i % Rush.soothing.count]
            trial(s.game, s.label) { [weak self] q in
                self?.settle(m, s.cause == r.cause ? q : q * 0.6, "There, there", r.soothed(s.cause, quality: q))
            }
        case .rain:
            trial(.grip, "Cover on, umbrella up") { [weak self] q in
                self?.world?.pram.cover.isHidden = false
                self?.settle(m, q, "Covered", r.covered(q))
            }
        case .work:
            if i % 2 == 1 { return settle(m, 0.7, "Back tomorrow", Rush.later) }
            trial(.mute, "The work call") { [weak self] q in
                self?.settle(m, q, "Call over", r.worked(q, self?.me.look.babyName ?? ""))
            }
        case .pile: trial(.plates, "All at once") { [weak self] q in self?.settle(m, q, "And breathe", r.piled(q)) }
        }
    }
    private func trial(_ g: Game, _ title: String, _ end: @escaping (Double) -> Void) {
        sheet = .play(Trial(game: g, title: title, rush: rush, done: end))
    }
    private func settle(_ m: Rush.Moment, _ q: Double, _ title: String, _ line: String) {
        rush?.settle(m, quality: q)
        over(title, line, q > 0.4) { [weak self] in if self?.rush?.arrived == true { self?.nextInShop() } }
    }

    // MARK: the shop

    func rushArrived() {
        guard sheet == nil else { return }
        Buzz.good()
        Sound.shared.play(.chime, 0.6)
        bubble = nil
        rush?.arrived = true
        nextInShop()
    }
    /// Anything still waiting is dealt with under the awning. Then the shopping.
    private func nextInShop() {
        guard let r = rush else { return }
        if let m = r.phone ?? r.pram ?? r.open.first {
            sheet = .moment(m)
        } else {
            trial(.basket, "What did she ask for?") { [weak self] q in
                guard let self else { return }
                self.rush?.shop(quality: q)
                let t = self.rush?.total ?? 0
                self.me.rush = max(self.me.rush ?? 0, t)
                self.save()
                Sound.shared.play(.good)
                Buzz.good()
                self.world?.baby.mood = .happy
                self.tell { $0.note { $0.finished(t) } }
                self.sheet = .rushed
            }
        }
    }
}
