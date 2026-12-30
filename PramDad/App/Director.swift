import SceneKit
import SwiftUI

enum Screen: Equatable {
    case title, homes, dress, episodes
    case brief(Int)
    case bag, board
    case platform(Bool)
    case train(Bool)
    case plan(Int)
    case stride(Int)
    case street(Int)
    case extra, result, notebook, settings, join, credits, pick, wander, rush, green
}
struct Trial {
    let game: Game, title: String
    var easy = false, carry = false, rush: Rush?
    let done: (Double) -> Void
}
enum Sheet {
    case hint(Spanner)
    case spanner(Spanner)
    case outcome(String, String, Bool)
    case play(Trial)
    case again(Trial, Double)
    case care
    case cafe
    case errand(Stop)
    case pause
    case job(Int)
    case moment(Rush.Moment)
    case rushed
}
struct Bubble: Equatable {
    let who: String, text: String, id = UUID()
    static func == (a: Bubble, b: Bubble) -> Bool { a.id == b.id }
}

/// Runs the day: which screen is up, what has gone wrong, and what is saved.
final class Director: ObservableObject {
    @Published var screen = Screen.title {
        didSet {
            if screen != oldValue {
                sheet = nil
                bubble = nil
            }
        }
    }
    @Published var sheet: Sheet? {
        didSet {
            world?.paused = sheet != nil
            world?.stick = .zero
            world?.dash = false
            world?.close = close(sheet)
            green?.scene?.paused = sheet != nil
            green?.scene?.stick = .zero
            green?.scene?.dash = false
        }
    }
    @Published var me = Profile()
    @Published var day: Day?
    @Published var bubble: Bubble?
    private var heard: [String] = []
    @Published var loading = false
    @Published var result: Result?
    @Published var badges: [Badge] = []
    @Published var route: Route?
    @Published var left = 0.0
    @Published var episode = 1
    private(set) var world: World?
    private let store: Store, disk = DispatchQueue(label: "save"),
        clock = Timer.publish(every: 0.25, on: .main, in: .common).autoconnect()
    private var held = Date.distantPast
    var dice = Dice(UInt64.random(in: 1...UInt64.max))
    /// Something to stop for, kept until the pram is off the road.
    var later: (what: () -> Void, since: Date)?
    private var bag: Any?, beat = 0, sinceTalk = 0, after: (() -> Void)?
    private var waiting: Departure?
    @Published var errand: Stop?
    @Published var giggling = false
    var riding = false  // the player has put the older baby in the pram
    @Published var rush: Rush?  // All at Once, while it is being played
    @Published var green: GreenPlay?  // the playground of the last day
    var bot: Bot?
    let args = ProcessInfo.processInfo.arguments

    init() {
        let test = args.contains("-bot")
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent(
            test ? "bot" : "pramdad")
        if test { try? FileManager.default.removeItem(at: base) }
        store = Store(base)
        me = store.load()
        apply()
        bag = clock.sink { [weak self] _ in self?.tick() }
        #if targetEnvironment(simulator)
            if test { bot = Bot(self) }
        #endif
    }
    private func close(_ s: Sheet?) -> Bool {
        switch s {
        case .none, .pause, .cafe: false
        default: true
        }
    }
    func apply() {
        Sound.shared.on = me.settings.sound
        Sound.shared.music = me.settings.music
        Buzz.on = me.settings.haptics
        // always called on the main thread: from a screen, or when the street opens
        let still = MainActor.assumeIsolated { UIAccessibility.isReduceMotionEnabled }
        world?.chase.calm = me.settings.calmMotion || still
    }
    func save() {
        me.today = day
        let p = me
        let s = store
        disk.async { s.save(p) }
    }
    func wake() {
        Comfort.shared.opened()
        Sound.shared.start()
        tell { $0.woke() }
        if screen == .title { Sound.shared.tune("street") }
        world?.run()
        if green?.seen == true { green?.scene?.run() }
    }
    func sleep() {
        if case .street = screen, sheet == nil { sheet = .pause }
        if screen == .green, sheet == nil { sheet = .pause }
        flush()
        save()
        world?.stop()
        green?.scene?.stop()
        Comfort.shared.closed()
        tell { $0.slept() }
        Sound.shared.pause()
    }
    func tap() {
        Sound.shared.play(.tap, 0.5)
        Buzz.tap()
    }
    /// The account takes no notice of any of this unless the player has joined in.
    func tell(_ f: @escaping @MainActor (Account) -> Void) {
        guard Account.offered else { return }
        Task { @MainActor in f(Account.shared) }
    }
    func go(_ s: Screen) {
        tap()
        screen = s
    }

    // MARK: a day
    func begin(_ n: Int) {
        tap()
        episode = n
        day = Day(
            episode: n, home: me.home ?? Railway.homes[0].name, seed: dice.next(), gentle: me.settings.gentle, help: me.help(n))
        route = nil
        result = nil
        save()
        tell { $0.note { $0.began("day \(n)") } }
        screen = .bag
    }
    func pack(_ i: [Item]) {
        day?.pack(i)
        save()
        go(.board)
    }
    func board(_ d: Departure, home: Bool) {
        tap()
        waiting = d
        Sound.shared.play(.rumble, 0.4)
        screen = .platform(home)
    }
    /// On, with a whole second to spare.
    func caught(home: Bool) {
        guard case .platform = screen else { return }
        _ = day?.train(home: home, on: waiting)
        save()
        Buzz.good()
        Sound.shared.play(.good, 0.6)
        screen = .train(home)
    }
    func missed() {
        day?.miss()
        save()
        Buzz.bad()
        Sound.shared.play(.poor, 0.5)
    }
    /// The baby as she is on this day out.
    var older: Bool { Story.episode(day?.episode ?? result?.episode ?? min(Story.episodes.count, max(1, episode))).months >= 10 }
    /// Called by the train once it has been moving for a moment.
    func trainTrouble() { if let s = day?.pending { spring(s) } }
    func alight(home: Bool) {
        guard sheet == nil else { return }
        if home { finish() } else { go(.plan(0)) }
    }
    func routes(_ n: Int) -> [Route] {
        guard let d = day else { return [] }
        let a = place(n - 1)
        let b = place(n)
        let s = Places.station(a)
        let e = Places.station(b)
        return d.routes(
            to: n, stepsOnLine: Places.steps(a, b), liftKnown: s?.stepFree == "yes" && e?.stepFree == "yes",
            stairs: [s, e].compactMap { $0 }.first { $0.stepFree == "no" }?.name)
    }
    /// Where a stop is. Before the first one, that is the station the train came into.
    func place(_ n: Int) -> Spot {
        guard let d = day else { return Spot(0, 0) }
        if n < 0 {
            let k = d.arrival.replacingOccurrences(of: "London ", with: "")
            if let h = Places.all.stations.first(where: { $0.name.contains(k) || (k + " ").contains($0.name + " ") }) {
                return Spot(h.x, h.z)
            }
            return ["Farringdon": Spot(1570, -1360), "St Pancras International": Spot(170, -2300)][d.arrival]
                ?? Spot(1720, -390)
        }
        let q = Places.all.stops[d.story.stops[n].id]
        return Spot(q?.x ?? 0, q?.z ?? 0)
    }
    func take(_ r: Route, _ n: Int) {
        tap()
        day?.take(r, to: n)
        route = r
        save()
        screen = .stride(n)
    }
    func strideTrouble() { if let s = day?.pending { spring(s) } }
    func arrive(_ n: Int) {
        guard sheet == nil else { return }
        day?.reachStreet(n)
        save()
        street(n)
    }

    func street(_ n: Int, resume: Bool = false) {
        guard let d = day, let s = Places.all.stops[d.story.stops[n].id] else { return }
        screen = .street(n)
        let w = open()
        w.weather(d.weather, late: d.minutesLeft < 150)
        w.pram.cover.isHidden = !(d.weather == .rain && d.has(.rainCover))
        let start = d.x.map { Spot($0, d.z ?? 0) } ?? Spot(s.sx, s.sz)
        riding = false
        w.works = d.x == nil && (d.episode == 5 && n != 1 || d.episode == 6 && n == 1)  // not twice on one walk
        w.go(to: start, goal: Spot(s.x, s.z))
        w.troubled = d.met
        if resume, let p = d.pending { after = { [weak self] in self?.sheet = .spanner(p) } }
    }
    func open() -> World {
        loading = true
        world?.letGo()
        let w = World(
            look: me.look, episode: day?.episode ?? min(Story.episodes.count, max(1, episode)), stains: day?.stains ?? [])
        w.onEvent = { [weak self] in self?.hear($0) }
        world = w
        apply()
        w.run()
        objectWillChange.send()
        return w
    }
    /// The next screen comes first. The old street is cleared away behind it.
    func close() {
        later = nil
        guard let old = world else { return }
        old.stop()
        world = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { old.letGo() }
    }
    private func hear(_ e: StreetEvent) {
        switch e {
        case .ready:
            loading = false
            after?()
            after = nil
        case .trouble:
            guard case .street(let n) = screen, var d = day, sheet == nil, let w = world else { return }
            let t = Places.table(from: w.at).map { Int($0.far(w.at) * 1.3) } ?? 900
            let s = d.streetTrouble(n, table: max(120, t / 10 * 10))
            day = d
            if let s {
                if s.id == "shower" {
                    w.weather(.rain)
                    w.pram.cover.isHidden = true
                }
                spring(s)
            }
        case .arrived:
            if rush != nil { return rushArrived() }
            if let e = errand, sheet == nil {
                Buzz.good()
                sheet = .errand(e)
            }
            guard case .street(let n) = screen, sheet == nil else { return }
            flush()
            Buzz.good()
            Sound.shared.play(.good)
            sheet = .job(n)
        case .cafe:
            if day != nil, sheet == nil {
                flush()
                Sound.shared.play(.chime, 0.6)
                sheet = .cafe
            }
        case .sight(let kind):
            day?.sight()
            Sound.shared.play(.pop)
            Buzz.tap()
            say("Dad", fresh(Words.sights[abs(kind) % Words.sights.count]))
        case .bump:
            day?.bump()
            Sound.shared.play(.poor, 0.25)
            Buzz.thud()
            say("Dad", fresh(Words.bumpInto))
        case .road: say("Dad", fresh(Words.crossing))
        case .whee, .legs, .works, .race, .hop, .pond: moved(e)
        case .nearly(let prize):
            me.nigel = (me.nigel ?? 0) + 1
            bot?.saw("NIGEL \(prize)")
            Sound.shared.play(.honk, 0.35)
            Buzz.tap()
            say("Dad", Words.goes(me.nigel ?? 0) ?? fresh(Words.nearly[min(prize, Words.nearly.count - 1)]), hold: 3.2)
        case .eased(let n): bot?.saw("EASE \(n)")
        case .puzzled: say("Nearly Nigel", fresh(Words.nigel), hold: 2.8)
        case .fundraiser:
            bot?.saw("FUNDRAISER")
            Sound.shared.play(.pop, 0.6)
            if let d = day, sheet == nil, d.pending == nil, !d.chatted, rush == nil {
                day?.chatted = true
                spring(Trouble.clipboard)
            } else {
                say("Charity fundraiser", fresh(Words.fundraiser), hold: 2.8)
            }
        case .person: say("Dad", fresh(Words.bumpInto))
        case .mark(let m):
            if let i = Places.marks.firstIndex(where: { $0.id == m.id }) {
                let new = me.found.insert(i).inserted
                if new {
                    Sound.shared.play(.chime, 0.5)
                    save()
                }
                say(new ? "New in the notebook" : "Dad", new ? m.name : "\(m.name). Still there.")
            }
        }
    }
    /// A line that has not been heard lately.
    func fresh(_ list: [String]) -> String {
        let new = list.filter { !heard.contains($0) }
        let line = dice.pick(new.isEmpty ? list : new)
        heard.append(line)
        if heard.count > 24 { heard.removeFirst() }
        return line
    }
    /// A joke with a second half holds the bubble, so that nothing talks over it.
    func say(_ who: String, _ t: String, hold: Double = 0) {
        guard me.settings.captions || who != "Dad", hold > 0 || Date() > held else { return }
        held = Date().addingTimeInterval(hold)
        let b = Bubble(who: who, text: t)
        bubble = b
        sinceTalk = 0
        DispatchQueue.main.asyncAfter(deadline: .now() + 3.4) { [weak self] in if self?.bubble == b { self?.bubble = nil } }
    }

    // MARK: trouble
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
            self.over(s.id == "poo" ? "Dealt with" : s.title, line, q > 0.45)
        }
        if let g = c.game {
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

    func job(_ n: Int) {
        guard let s = day?.story.stops[n] else { return }
        if s.id == "green" { return enterGreen() }
        tap()
        sheet = .play(
            Trial(game: s.game, title: s.job) { [weak self] q in
                guard let self, var d = self.day else { return }
                let l = d.job(n, quality: q)
                self.day = d
                self.save()
                self.over("Done", l, true) {
                    self.close()
                    self.screen = n < 2 ? .plan(n + 1) : .extra
                }
            })
    }
    func lap(_ km: Double) {
        tap()
        day?.lap(km)
        save()
        Sound.shared.play(.good, 0.5)
    }
    func headHome() { go(.board) }
    func finish() {
        guard var d = day else { return }
        let r = d.finish()
        badges = me.record(r, d)
        result = r
        day = nil
        episode = r.episode
        save()
        tell { $0.note { $0.finished(r.total) } }
        Sound.shared.tune("lullaby")
        Sound.shared.play(.good)
        Buzz.good()
        screen = .result
    }
    func leave() {
        errand = nil
        rush = nil
        shutGreen()
        flush()
        save()
        close()
        tap()
        Sound.shared.tune("street")
        screen = .title
    }
    var goingHome: Bool { day?.phase == .extra }
    func resume() {
        guard let d = me.today else { return }
        tap()
        day = d
        episode = d.episode
        switch d.phase {
        case .bag: screen = .bag
        case .trainOut: screen = .board
        case .hop(let n):
            screen = .plan(n)
            if let p = d.pending { sheet = .spanner(p) }
        case .stride(let n): screen = .stride(n)
        case .street(let n), .job(let n): street(n, resume: true)
        case .extra: screen = .extra
        case .trainHome: screen = .train(true)
        case .done:
            day = nil
            screen = .episodes
        }
    }

    // MARK: the clock
    /// Takes what has happened in the street since last time and puts it in the day.
    func flush() {
        guard let w = world, var d = day, case .street = screen else { return }
        let m = w.metres
        let s = w.seconds
        if s > 0 {
            w.metres = 0
            w.seconds = 0
            walkedHere += m
            d.street(metres: m, seconds: s)
            d.x = w.at.x
            d.z = w.at.z
            day = d
        }
    }
    private var walkedHere = 0.0
    private func tick() {
        bot?.tick()
        greenTick()
        guard let w = world, w.ready else { return }
        beat += 1
        if later != nil { offTheRoad() }
        sinceTalk += 1
        if beat % 40 == 0 { tell { $0.note { $0.spent(10) } } }
        left = w.trail.flatMap { $0.left(w.at) } ?? left
        if rush != nil { return rushTick(w, beat) }
        if sheet == nil, let was = day {
            flush()
            guard let d = day else { return }
            if d.asleep && !was.asleep {
                say("Dad", d.last)
                Sound.shared.play(.coo, 0.5)
            }
            Sound.shared.tune(d.asleep ? "lullaby" : "street")
            w.baby.mood = giggling ? .happy : d.mood
            w.dad.tired = Float(1 - d.energy / 100)
            w.dad.happy = Float(d.morale / 100)
            if beat % 24 == 0 { stretch(w, d) }
            if d.crying && beat % 22 == 0 {
                Sound.shared.play(.cry, 0.45)
                if beat % 44 == 0 { say("Dad", clue(d.worst)) }
            }
            if beat % 20 == 0 { save() }
        }
        if sheet == nil && sinceTalk > 34 {
            let d = day
            let p = dice.unit()
            if p < 0.3 {
                say(me.look.babyName, fresh(Words.baby[min(Words.baby.count - 1, max(0, (d?.episode ?? 1) - 1))]))
                Sound.shared.play(.coo, 0.4)
            } else {
                say(
                    "Dad",
                    fresh(
                        (d?.wired ?? 0) > 20
                            ? Words.wired : (d?.energy ?? 80) < 35 ? Words.tired : p < 0.45 ? Words.anxious : Words.pushing))
            }
        }
    }
}
