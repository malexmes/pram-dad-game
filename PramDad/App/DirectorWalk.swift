import SwiftUI

/// Going fast, and going at the speed of very small feet.
extension Director {
    // MARK: days with no plan
    func roam(_ s: Spot, face: Spot? = nil) {
        tap()
        day = nil
        episode = 1
        errand = nil
        screen = .wander
        let w = open()
        w.hint = false
        w.go(to: s, goal: nil, face: face)
    }
    /// A side mission: one real place, one little game, one stamp.
    func run(_ s: Stop) {
        guard let p = Places.all.stops[s.id] else { return }
        tap()
        day = nil
        episode = 1
        errand = s
        tell { $0.note { $0.began("mission \(s.id)") } }
        screen = .wander
        open().go(to: Spot(p.sx, p.sz), goal: Spot(p.x, p.z))
    }
    func play(_ s: Stop) {
        tap()
        sheet = .play(
            Trial(game: s.game, title: s.job, carry: s.game == .ask) { [weak self] _ in
                guard let self else { return }
                self.me.errands.insert(s.id)
                self.save()
                self.errand = nil
                self.tell { $0.note { $0.finished(100) } }
                self.over("Stamped in the notebook", s.done, true)
            })
    }

    // MARK: fast and slow
    func moved(_ e: StreetEvent) {
        guard sheet == nil, let w = world else { return }
        switch e {
        case .whee: whee(w)
        case .legs: say("Dad", fresh(Words.legs))
        case .works:
            guard day != nil, rush == nil, day?.pending == nil else { return }
            w.walks(false)
            var walk = 0
            if case .street(let n) = screen { walk = n }
            spring(Trouble.works(episode: episode, walk: walk))
        case .race(let who, let n): race(who, n)
        default: break
        }
    }
    /// Doreen and Ron always win, and they always say something about it.
    private func race(_ who: String, _ n: Int) {
        bot?.saw("RACE \(n) \(who)")
        switch n {
        case 0:
            Sound.shared.play(.honk, 0.3)
            Buzz.tap()
            say(who, fresh(Words.challenge), hold: 2.6)
        case 1: say(who, fresh(Words.racing), hold: 2.6)
        default:
            me.raced = (me.raced ?? 0) + 1
            day?.whee()
            Sound.shared.play(.chime, 0.5)
            Buzz.good()
            say(who, fresh(Words.won), hold: 3)
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.5) { [weak self] in
                guard let self, self.sheet == nil, self.world != nil else { return }
                self.say("Dad", self.fresh(Words.lost), hold: 2)
            }
        }
    }
    /// She laughs because he is running. Not when she is asleep or crying, and only a coo on her very first day out.
    private func whee(_ w: World) {
        if day?.asleep == true { return say("Dad", fresh(Words.hush)) }
        if day?.crying == true || rush?.open.contains(.cry) == true { return }
        day?.whee()
        let first = w.baby.months < 4  // a real laugh comes at about four months
        Sound.shared.play(first ? .coo : .giggle, 0.6)
        Buzz.tap()
        bot?.saw("WHEE")
        giggling = true
        w.baby.mood = .happy
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { [weak self] in self?.giggling = false }
        if dice.unit() < 0.45 { say("Dad", fresh(Words.puffed)) } else if !first { say(me.look.babyName, fresh(Words.whee)) }
    }
    /// After the builders' steps. Going round leaves her on her feet.
    func pastTheWorks(_ c: Choice) {
        guard let w = world else { return }
        w.over()
        if c.id == "round" && !riding { w.walks(true) }
        bot?.saw("WORKS \(c.id)")
    }
    /// She walks when she can, and rides when she is tired, cross or asleep, or when the player says so.
    func stretch(_ w: World, _ d: Day) {
        let was = w.onFeet
        guard w.walks(!riding && !d.asleep && !d.crying && d.fuss < 70) else { return }
        if !was {
            say(me.look.babyName, fresh(Words.down))
            Sound.shared.play(.coo, 0.4)
        }
    }
    /// The button on her card: into the pram, or out for a walk.
    func swap() {
        guard let w = world, let d = day else { return }
        tap()
        riding = w.onFeet
        w.walks(!riding)
        sheet = nil
        say(riding ? "Dad" : me.look.babyName, fresh(riding ? Words.upYouCome : Words.down))
    }
}
