import SwiftUI

/// Going fast, and going at the speed of very small feet.
extension Director {
    // MARK: never stop in the road

    /// Nothing is dealt with while the pram is in the road. It waits, a few steps, for the pavement. True when it has to wait.
    func across(_ what: @escaping () -> Void) -> Bool {
        guard let w = world, w.inRoad, later.map({ Date().timeIntervalSince($0.since) < 20 }) ?? true else { return false }
        if later == nil {  // the first to ask is the first in the queue
            later = (what, Date())
            say("Dad", fresh(Words.across), hold: 2)
        }
        return true
    }
    /// Four times a second while something waits. After twenty seconds the map is wrong about the road, and it stops waiting.
    func offTheRoad() {
        guard let l = later else { return }
        let age = Date().timeIntervalSince(l.since)
        guard let w = world, age < 30 else {
            later = nil
            return
        }
        guard sheet == nil, !w.paused, !w.inRoad || age > 20 else { return }
        l.what()
        later = nil
    }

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
    func run(_ s: Stop, age: Int = 1) {
        guard let p = Places.all.stops[s.id] else { return }
        tap()
        day = nil
        episode = age
        errand = s
        tell { $0.note { $0.began("mission \(s.id)") } }
        screen = .wander
        open().go(to: Spot(p.sx, p.sz), goal: Spot(p.x, p.z))
    }
    func play(_ s: Stop) {
        tap()
        let scene = acted(s.id)
        let end = { [weak self] (_: Double) in
            guard let self else { return }
            self.me.errands.insert(s.id)
            self.save()
            self.errand = nil
            self.tell { $0.note { $0.finished(100) } }
            self.over("Stamped in the notebook", s.done, true) {
                guard scene else { return }
                self.shutAct()
                self.screen = .pick
            }
        }
        if scene { return act(s.id, title: s.job, done: end) }
        sheet = .play(Trial(game: s.game, title: s.job, carry: s.game == .ask, done: end))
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
        case .hop:
            bot?.saw("HOP")
            say("Dad", fresh(Words.roadAhead), hold: 2.6)
        case .pond(let both):
            bot?.saw(both ? "POND rides" : "POND swaps")
            say("Dad", fresh(both ? Words.waterBoth : Words.waterSide), hold: 2.6)
        default: break
        }
    }
    /// Doreen and Ron always win, and they always say something about it.
    private func race(_ who: String, _ n: Int) {
        bot?.saw("RACE \(n) \(who)")
        switch n {
        case 0:
            world?.walks(false)  // she races from her seat, strapped in
            Sound.shared.play(.honk, 0.3)
            Buzz.tap()
            say(who, fresh(Words.challenge), hold: 2.6)
        case 1:
            say(who, fresh(Words.racing), hold: 2.6)
            laugh()
        default:
            me.raced = (me.raced ?? 0) + 1
            day?.whee()
            Sound.shared.play(.chime, 0.5)
            Buzz.good()
            say(who, fresh(Words.won), hold: 3)
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.9) { [weak self] in self?.photoFinish() }
        }
    }
    /// A look at the two of them from the front. She thinks it is the funniest thing that has ever happened.
    private func photoFinish() {
        guard sheet == nil, rush == nil, let w = world, !w.paused else { return }
        w.stick = .zero
        w.paused = true
        w.cut(close: true)
        laugh()
        say("Dad", fresh(Words.lost), hold: 3)
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.6) { [weak self, weak w] in
            guard let self, let w, self.world === w, self.sheet == nil else { return }
            w.cut(close: false)
            w.paused = false
        }
    }
    /// She has said something, so everybody looks at her for two seconds. Never in the road, never when she is upset and not all day long.
    func funny(_ line: String) {
        say(me.look.babyName, line, hold: 2.2)
        guard rush == nil, sheet == nil, let w = world, w.ready, !w.paused, !w.inRoad, !w.racing, day?.asleep != true,
            day?.crying != true,
            Date().timeIntervalSince(peeked) > 40
        else { return }
        peeked = Date()
        bot?.saw("PEEK")
        w.stick = .zero
        w.paused = true
        giggling = true
        w.baby.mood = .happy
        w.peek(true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self, weak w] in
            guard let w else { return }
            w.peek(false)
            self?.giggling = false
            if let self, self.world === w, self.sheet == nil { w.paused = false }
        }
    }
    /// A real laugh comes at about four months. Until then, it is a coo.
    private func laugh() {
        guard let w = world, day?.asleep != true, day?.crying != true, rush?.open.contains(.cry) != true else { return }
        Sound.shared.play(w.baby.months < 4 ? .coo : .giggle, 0.6)
        giggling = true
        w.baby.mood = .happy
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) { [weak self] in self?.giggling = false }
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
        guard !w.racing, w.walks(!riding && !d.asleep && !d.crying && d.fuss < 70) else { return }
        if !was {
            say(me.look.babyName, fresh(Words.down))
            Sound.shared.play(.coo, 0.4)
        }
    }
    /// The button on her card: into the pram, or out for a walk.
    func swap() {
        guard let w = world, day != nil else { return }
        tap()
        sheet = nil
        if !w.onFeet && w.roadside {  // she may, as soon as there is no road
            riding = false
            return say("Dad", fresh(Words.notHere), hold: 2.6)
        }
        if !w.onFeet && w.narrow { return say("Dad", fresh(Words.waterBoth), hold: 2.6) }
        riding = w.onFeet
        w.walks(!riding)
        say(riding ? "Dad" : me.look.babyName, fresh(riding ? Words.upYouCome : Words.down))
    }
}
