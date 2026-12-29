import SwiftUI
import SceneKit

enum Screen: Equatable { case title, homes, dress, episodes, brief(Int), bag, board, train(Bool), plan(Int), stride(Int), street(Int), extra, result, notebook, settings, credits, pick, wander }
struct Trial { let game: Game, title: String; var easy = false; let done: (Double) -> Void }
enum Sheet { case hint(Spanner), spanner(Spanner), outcome(String, String, Bool), play(Trial), again(Trial, Double), care, cafe(String), pause, job(Int) }
struct Bubble: Equatable { let who: String, text: String, id = UUID(); static func == (a: Bubble, b: Bubble) -> Bool { a.id == b.id } }

/// Runs the day: which screen is up, what has gone wrong, and what is saved.
final class Director: ObservableObject {
    @Published var screen = Screen.title { didSet { if screen != oldValue { sheet = nil; bubble = nil } } }
    @Published var sheet: Sheet? { didSet { world?.paused = sheet != nil; world?.stick = .zero; world?.close = close(sheet) } }
    @Published var me = Profile(); @Published var day: Day?; @Published var bubble: Bubble?; @Published var loading = false; @Published var result: Result?; @Published var badges: [Badge] = []; @Published var route: Route?; @Published var left = 0.0; @Published var episode = 1
    private(set) var world: World?; private let store: Store, disk = DispatchQueue(label: "save"), clock = Timer.publish(every: 0.25, on: .main, in: .common).autoconnect(); private var bag: Any?, beat = 0, sinceTalk = 0, after: (() -> Void)?, dice = Dice(UInt64.random(in: 1...UInt64.max))
    var bot: Bot?
    let args = ProcessInfo.processInfo.arguments

    init() {
        let test = args.contains("-bot"); let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent(test ? "bot" : "pramdad"); if test { try? FileManager.default.removeItem(at: base) }
        store = Store(base); me = store.load(); apply(); bag = clock.sink { [weak self] _ in self?.tick() }; if test { bot = Bot(self) }
    }
    private func close(_ s: Sheet?) -> Bool { switch s { case .none, .pause, .cafe: false; default: true } }
    func apply() { Sound.shared.on = me.settings.sound; Sound.shared.music = me.settings.music; Buzz.on = me.settings.haptics }
    func save() { me.today = day; let p = me, s = store; disk.async { s.save(p) } }
    func wake() { Sound.shared.start(); if screen == .title { Sound.shared.tune("street") }; world?.run() }
    func sleep() { if case .street = screen, sheet == nil { sheet = .pause }; flush(); save(); world?.stop(); Sound.shared.pause() }
    func tap() { Sound.shared.play(.tap, 0.5); Buzz.tap() }
    func go(_ s: Screen) { tap(); screen = s }

    // MARK: a day
    func begin(_ n: Int) { tap(); episode = n; day = Day(episode: n, home: me.home ?? Railway.homes[0].name, seed: dice.next(), gentle: me.settings.gentle, help: me.help(n)); route = nil; result = nil; save(); screen = .bag }
    func pack(_ i: [Item]) { day?.pack(i); save(); go(.board) }
    func board(_ d: Departure, home: Bool) { tap(); _ = day?.train(home: home, on: d); save(); Sound.shared.play(.rumble, 0.4); screen = .train(home) }
    /// Called by the train once it has been moving for a moment.
    func trainTrouble() { if let s = day?.pending { spring(s) } }
    func alight(home: Bool) { guard sheet == nil else { return }; if home { finish() } else { go(.plan(0)) } }
    func routes(_ n: Int) -> [Route] { guard let d = day else { return [] }; let a = place(n - 1), b = place(n), s = Places.station(a), e = Places.station(b); return d.routes(to: n, stepsOnLine: Places.steps(a, b), liftKnown: s?.stepFree == "yes" && e?.stepFree == "yes") }
    /// Where a stop is. Before the first one, that is the station the train came into.
    func place(_ n: Int) -> Spot { guard let d = day else { return Spot(0, 0) }; if n < 0 { let k = d.story.arrival.replacingOccurrences(of: "London ", with: ""); if let h = Places.all.stations.first(where: { $0.name.contains(k) || k.contains($0.name) }) { return Spot(h.x, h.z) }; return ["Farringdon": Spot(1570, -1360), "City Thameslink": Spot(1700, -660), "St Pancras International": Spot(170, -2300)][d.story.arrival] ?? Spot(1720, -390) }; let q = Places.all.stops[d.story.stops[n].id]; return Spot(q?.x ?? 0, q?.z ?? 0) }
    func take(_ r: Route, _ n: Int) { tap(); day?.take(r, to: n); route = r; save(); screen = .stride(n) }
    func strideTrouble() { if let s = day?.pending { spring(s) } }
    func arrive(_ n: Int) { guard sheet == nil else { return }; day?.reachStreet(n); save(); street(n) }

    func street(_ n: Int, resume: Bool = false) {
        guard let d = day, let s = Places.all.stops[d.story.stops[n].id] else { return }; screen = .street(n); let w = open(); w.weather(d.weather); w.pram.cover.isHidden = !(d.weather == .rain && d.has(.rainCover))
        let start = d.x.map { Spot($0, d.z ?? 0) } ?? Spot(s.sx, s.sz); w.go(to: start, goal: Spot(s.x, s.z)); w.troubled = d.met; if resume, let p = d.pending { after = { [weak self] in self?.sheet = .spanner(p) } }
    }
    private func open() -> World { loading = true; world?.letGo(); let w = World(look: me.look, episode: day?.episode ?? min(6, max(1, episode)), stains: day?.stains ?? []); w.onEvent = { [weak self] in self?.hear($0) }; world = w; w.run(); objectWillChange.send(); return w }
    func close() { world?.letGo(); world = nil }
    func roam(_ s: Spot, face: Spot? = nil) { tap(); day = nil; episode = 1; screen = .wander; let w = open(); w.hint = false; w.go(to: s, goal: nil, face: face) }

    private func hear(_ e: StreetEvent) {
        switch e {
        case .ready: loading = false; after?(); after = nil
        case .trouble: guard case .street(let n) = screen, var d = day, sheet == nil, let w = world else { return }; let t = Places.table(from: w.at).map { Int($0.far(w.at) * 1.3) } ?? 900; let s = d.streetTrouble(n, table: max(120, t / 10 * 10)); day = d; if let s { if s.id == "shower" { w.weather(.rain); w.pram.cover.isHidden = true }; spring(s) }
        case .arrived: guard case .street(let n) = screen, sheet == nil else { return }; flush(); Buzz.good(); Sound.shared.play(.good); sheet = .job(n)
        case .cafe(let name): if day != nil, sheet == nil { flush(); Sound.shared.play(.chime, 0.6); sheet = .cafe(name) }
        case .sight: day?.sight(); Sound.shared.play(.pop); Buzz.tap(); say("Dad", dice.pick(Words.sights))
        case .bump: day?.bump(); Sound.shared.play(.poor, 0.25); Buzz.thud(); say("Dad", dice.pick(Words.bumpInto))
        case .person: say("Dad", dice.pick(Words.bumpInto))
        case .mark(let m): if let i = Places.marks.firstIndex(where: { $0.id == m.id }) { let new = me.found.insert(i).inserted; if new { Sound.shared.play(.chime, 0.5); save() }; say(new ? "New in the notebook" : "Dad", new ? m.name : "\(m.name). Still there.") }
        }
    }
    func say(_ who: String, _ t: String) { guard me.settings.captions || who != "Dad" else { return }; let b = Bubble(who: who, text: t); bubble = b; sinceTalk = 0; DispatchQueue.main.asyncAfter(deadline: .now() + 3.4) { [weak self] in if self?.bubble == b { self?.bubble = nil } } }

    // MARK: trouble
    func spring(_ s: Spanner) { flush(); day?.hit(s); save(); sheet = .hint(s); Sound.shared.play(s.id == "poo" ? .rumble : .pop); s.id == "poo" ? Buzz.thud() : Buzz.tap(); world?.baby.mood = s.id == "poo" ? .proud : .amazed; world?.dad.startled = 2; DispatchQueue.main.asyncAfter(deadline: .now() + 1.7) { [weak self] in if case .hint(let q) = self?.sheet, q.id == s.id { self?.sheet = .spanner(s) } } }
    func text(_ s: Spanner) -> String { s.id == "delay" ? Railway.hiccups[(day?.episode ?? 1) % Railway.hiccups.count] : s.text }
    func choose(_ s: Spanner, _ c: Choice) {
        tap(); let end = { [weak self] (q: Double) in guard let self, var d = self.day else { return }; let line = d.settle(s, c, quality: q); self.day = d; self.world?.dad.mark(d.stains); if c.id == "cover" { self.world?.pram.cover.isHidden = false }; self.save(); self.over(s.id == "poo" ? "Dealt with" : s.title, line, q > 0.45) }
        if let g = c.game { sheet = .play(Trial(game: g, title: c.label, done: end)) } else { end(1) }
    }
    /// The end of a little game. A bad one can be tried once more, and the second go is easier.
    func scored(_ t: Trial, _ q: Double) { if q < 0.4 && !t.easy { sheet = .again(t, q) } else { t.done(q) } }
    func over(_ title: String, _ line: String, _ good: Bool, then: (() -> Void)? = nil) { after = then; Sound.shared.play(good ? .good : .poor); good ? Buzz.good() : Buzz.bad(); sheet = .outcome(title, line, good); world?.baby.mood = good ? .happy : .calm }
    func dismiss() { tap(); sheet = nil; let a = after; after = nil; a?() }

    // MARK: looking after everybody
    func openCare() { flush(); tap(); sheet = .care }
    func care(_ c: Care) {
        let seated = world?.nearBench ?? true; tap()
        let end = { [weak self] (q: Double) in guard let self, var d = self.day else { return }; let l = d.care(c, quality: q, seated: seated); self.day = d; self.world?.dad.mark(d.stains); self.save(); self.over(c.title, l, q > 0.45) }
        if let g = c.game { sheet = .play(Trial(game: g, title: c == .change && !seated ? "Change, with no table" : c.title, done: end)) } else { end(1) }
    }
    func order(_ i: Int) { tap(); Sound.shared.play(.coffee); guard var d = day else { return }; let l = d.coffee(i); day = d; save(); over(Words.orders[i].name, l, true) }
    func job(_ n: Int) { guard let s = day?.story.stops[n] else { return }; tap(); sheet = .play(Trial(game: s.game, title: s.job) { [weak self] q in guard let self, var d = self.day else { return }; let l = d.job(n, quality: q); self.day = d; self.save(); self.over("Done", l, true) { self.close(); self.screen = n < 2 ? .plan(n + 1) : .extra } }) }
    func lap(_ km: Double) { tap(); day?.lap(km); save(); Sound.shared.play(.good, 0.5) }
    func headHome() { go(.board) }
    func finish() { guard var d = day else { return }; let r = d.finish(); badges = me.record(r, d); result = r; day = nil; episode = r.episode; save(); Sound.shared.tune("lullaby"); Sound.shared.play(.good); Buzz.good(); screen = .result }
    func leave() { flush(); save(); close(); tap(); Sound.shared.tune("street"); screen = .title }
    var goingHome: Bool { day?.phase == .extra }
    func resume() {
        guard let d = me.today else { return }; tap(); day = d; episode = d.episode
        switch d.phase { case .bag: screen = .bag; case .trainOut: screen = .board; case .hop(let n): screen = .plan(n); if let p = d.pending { sheet = .spanner(p) }; case .stride(let n): screen = .stride(n); case .street(let n), .job(let n): street(n, resume: true); case .extra: screen = .extra; case .trainHome: screen = .train(true); case .done: day = nil; screen = .episodes }
    }

    // MARK: the clock
    /// Takes what has happened in the street since last time and puts it in the day.
    func flush() { guard let w = world, var d = day, case .street = screen else { return }; let m = w.metres, s = w.seconds; if s > 0 { w.metres = 0; w.seconds = 0; walkedHere += m; d.street(metres: m, seconds: s); d.x = w.at.x; d.z = w.at.z; day = d } }
    private var walkedHere = 0.0
    private func tick() {
        bot?.tick(); guard let w = world, w.ready else { return }; beat += 1; sinceTalk += 1; left = w.trail.flatMap { $0.left(w.at) } ?? left
        if sheet == nil, let was = day { flush(); guard let d = day else { return }; if d.asleep && !was.asleep { say("Dad", d.last); Sound.shared.play(.coo, 0.5) }; Sound.shared.tune(d.asleep ? "lullaby" : "street"); w.baby.mood = d.mood; w.dad.tired = Float(1 - d.energy / 100); w.dad.happy = Float(d.morale / 100); if d.crying && beat % 22 == 0 { Sound.shared.play(.cry, 0.45); if beat % 44 == 0 { say("Dad", clue(d.worst)) } }; if beat % 20 == 0 { save() } }
        if sheet == nil && sinceTalk > 34 { let d = day, p = dice.unit(); if p < 0.3 { say(me.look.babyName, dice.pick(Words.baby[(d?.episode ?? 1) - 1])); Sound.shared.play(.coo, 0.4) } else { say("Dad", dice.pick((d?.wired ?? 0) > 20 ? Words.wired : (d?.energy ?? 80) < 35 ? Words.tired : p < 0.45 ? Words.anxious : Words.pushing)) } }
    }
    func clue(_ n: Need) -> String { [.food: "Chewing a fist. Hers, then mine.", .cleanliness: "There is a smell. It has weight.", .rest: "Rubbing her eyes. Angry with the sky.", .fun: "She has stared at that wall for a while. The wall is losing.", .happiness: "She wants a song and a silly face. My speciality.", .warmth: "Cold nose. Colder look.", .comfort: "Arching like a small bridge. Something is not comfy."][n]! }
}

/// Plays the game by itself, as a person would, so that every build can be watched and measured. It only runs when a test asks for it.
final class Bot {
    unowned let g: Director; private var wait = 8, log: FileHandle?, peak = 0.0, beats = 0; let only: [Int], fast: Bool; private var stage = "", next = 0
    init(_ d: Director) {
        g = d; func arg(_ k: String) -> String? { d.args.firstIndex(of: k).flatMap { $0 + 1 < d.args.count ? d.args[$0 + 1] : nil } }; only = (arg("-eps") ?? "1").split(separator: ",").compactMap { Int($0) }; fast = d.args.contains("-fast")
        let u = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("bot.log"); FileManager.default.createFile(atPath: u.path, contents: nil); log = try? FileHandle(forWritingTo: u); note("start eps \(only)")
    }
    static func memory() -> Double { var i = task_vm_info_data_t(), c = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<natural_t>.size); let k = withUnsafeMutablePointer(to: &i) { $0.withMemoryRebound(to: integer_t.self, capacity: Int(c)) { task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &c) } }; return k == KERN_SUCCESS ? Double(i.phys_footprint) / 1_048_576 : 0 }
    func note(_ s: String) { let l = String(format: "%.1f ", ProcessInfo.processInfo.systemUptime) + s + "\n"; log?.write(l.data(using: .utf8)!); print("BOT", l, terminator: "") }
    func tick() {
        beats += 1; let m = Bot.memory(); peak = max(peak, m); if beats % 20 == 0 { note(String(format: "memory %.0f peak %.0f tiles %d frames %d slow %d screen %@", m, peak, g.world?.tilesHeld ?? 0, g.world?.frames ?? 0, g.world?.slowFrames ?? 0, "\(g.screen)")) }
        if case .street = g.screen, g.sheet == nil, let w = g.world, w.ready { w.steer(); if w.speed < 0.3 { next += 1; if next > 24 { note("STUCK at \(w.at.x) \(w.at.z)"); next = 0; w.stick = CGPoint(x: 1, y: 0.3) } } else { next = 0 }; if let d = g.day, d.needs[d.worst]! < 34, d.can(cure(d.worst)) == nil { w.stick = .zero; g.openCare(); wait = 8 }; return }
        wait -= 1; if wait > 0 { return }; wait = fast ? 4 : 11; act()
    }
    private func cure(_ n: Need) -> Care { [.food: .feed, .cleanliness: .change, .rest: .rock, .fun: .play, .happiness: .play, .warmth: .layers, .comfort: .rock][n]! }
    private func act() {
        if let s = g.sheet { switch s {
            case .hint, .play: wait = 1; case .spanner(let q): let ok = q.choices.filter { g.day?.has($0.needs) ?? true }; g.choose(q, ok.first { $0.game != nil } ?? ok[0]); case .outcome: g.dismiss(); case .again(let t, _): var e = t; e.easy = true; g.sheet = .play(e)
            case .care: if let d = g.day { g.care(cure(d.worst)) }; case .cafe: g.order(0); case .pause: g.sheet = nil; case .job(let n): g.job(n) }; return }
        switch g.screen {
        case .title: if stage == "" { stage = "a"; g.go(.homes) } else if g.me.best.count < only.count { g.go(.episodes) } else { note("ALL DONE peak \(Int(peak))"); g.me.found.formUnion([1, 4, 9]); g.go(.notebook) }
        case .homes: g.me.home = Railway.homes[0].name; g.go(.dress); case .dress: g.go(.episodes)
        case .episodes: if let n = only.first(where: { g.me.best[$0] == nil }) { g.go(.brief(n)) } else { g.go(.title) }
        case .brief(let n): note("EPISODE \(n)"); g.begin(n); case .bag: g.pack([.nappies, .wipes, .milk, .snack, .spareClothes, .blanket]); case .board: if let d = g.day { g.board(d.departures()[1], home: g.goingHome) }
        case .train(let h): wait = 4; g.alight(home: h); case .plan(let n): g.take(g.routes(n)[n == 0 ? 0 : 1], n); case .stride: wait = 1
        case .extra: if (g.day?.walked ?? 10) < 9.2 { g.lap(1) } else { g.headHome() }; case .result: note("RESULT \(g.result?.medal.title ?? "") \(g.result?.total ?? 0)"); g.screen = .title
        case .notebook: g.go(.settings); case .settings: g.go(.credits); case .credits: g.go(.pick); case .pick: let s = Places.all.stops["towerbridge"]!; g.roam(Spot(s.sx, s.sz), face: Spot(s.x, s.z)); case .wander: wait = 1; g.world?.stick = CGPoint(x: 0, y: -1); if beats % 200 == 0 { note("FINISHED") }
        case .street: break }
    }
}
