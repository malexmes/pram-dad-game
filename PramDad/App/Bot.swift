import SceneKit
import SwiftUI

#if targetEnvironment(simulator) || targetEnvironment(macCatalyst)

    /// Plays the game by itself, as a person would, so that every build can be watched and measured. It only runs when a test asks for it.
    final class Bot {
        unowned let g: Director
        private let born = Date()
        private var wait = 8, log: FileHandle?, peak = 0.0, beats = 0
        let only: [Int], fast: Bool, tour: Bool, rush: Bool, races: Bool, keys: Bool
        private let rounds: Int  // of All at Once
        private var stage = "", over = 0, rest = 0, next = 0, later = 0, rushes = 0, blank = 0
        init(_ d: Director) {
            g = d
            func arg(_ k: String) -> String? { d.args.firstIndex(of: k).flatMap { $0 + 1 < d.args.count ? d.args[$0 + 1] : nil } }
            let asked = (arg("-eps") ?? "1").split(separator: ",").compactMap { Int($0) }
            only = asked.filter { $0 <= 6 } + (asked.contains(12) ? [7] : [])  // 12 is the last day, at the playground
            tour = asked.contains(7)  // the notebook, the settings and two side missions
            rush = asked.contains(9) || asked.contains(10)  // All at Once, twice
            rounds = asked.contains(10) ? 8 : 2  // or eight times, on every setting from the richest street to the lightest
            races = asked.contains(11)  // walking races, one after another, for a film
            if races { Racer.soon = 3 }
            keys = d.args.contains("-keys")  // somebody outside is going to use the keyboard
            fast = d.args.contains("-fast")
            let u = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0].appendingPathComponent("bot.log")
            FileManager.default.createFile(atPath: u.path, contents: nil)
            log = try? FileHandle(forWritingTo: u)
            note("start eps \(only) at \(Date().formatted(date: .omitted, time: .standard))")
            watch(FileManager.default.temporaryDirectory.appendingPathComponent("HANG"))
        }
        /// Notices from outside when the game stands still, and says whether the game was busy or the whole computer was.
        private var alive = Date().timeIntervalSinceReferenceDate
        private func watch(_ flag: URL) {
            func now() -> Double { Date().timeIntervalSinceReferenceDate }
            func work() -> Double { Double(clock()) / Double(CLOCKS_PER_SEC) }
            Thread.detachNewThread { [weak self] in
                var (last, late, used, still) = (now(), 0.0, work(), false)
                while true {
                    Thread.sleep(forTimeInterval: 0.1)
                    let t = now()
                    if still { late += max(0, t - last - 0.15) }
                    last = t
                    guard let me = self else { return }
                    if t - me.alive > 1.2 {
                        if !still { FileManager.default.createFile(atPath: flag.path, contents: nil) }
                        still = true
                    } else if still {
                        me.note(String(format: "HANG over, our work %.1f s, computer away %.1f s", work() - used, late))
                        try? FileManager.default.removeItem(at: flag)
                        still = false
                    } else {
                        (used, late) = (work(), 0)
                    }
                }
            }
        }
        static func memory() -> Double {
            var i = task_vm_info_data_t()
            var c = mach_msg_type_number_t(MemoryLayout<task_vm_info_data_t>.size / MemoryLayout<natural_t>.size)
            let k = withUnsafeMutablePointer(to: &i) {
                $0.withMemoryRebound(to: integer_t.self, capacity: Int(c)) {
                    task_info(mach_task_self_, task_flavor_t(TASK_VM_INFO), $0, &c)
                }
            }
            return k == KERN_SUCCESS ? Double(i.phys_footprint) / 1_048_576 : 0
        }
        func note(_ s: String) {
            let l = String(format: "%.1f ", Date().timeIntervalSince(born)) + s + "\n"
            log?.write(l.data(using: .utf8)!)
            print("BOT", l, terminator: "")
        }
        func saw(_ s: String) {
            note("SAW \(s)")
            count[s.split(separator: " ").first.map(String.init) ?? s, default: 0] += 1
            if s.hasPrefix("RACE 2") { rest = 30 }  // stop and watch the winner
        }
        /// What has turned up today. A joke that nobody ever sees is a fault, so the test fails without it.
        private var count: [String: Int] = [:]
        private func check(_ n: Int) {
            func want(_ k: String, _ least: Int, _ most: Int, _ what: String) {
                let c = count[k, default: 0]
                note("\(c >= least && c <= most ? "PRESENT" : "FAILED") day \(n) \(what): \(c)")
            }
            want("TROUBLE", 3, 9, "something happens in every street")
            want("BIG", 1, 1, "the big one, once")
            if [2, 3, 4, 5, 6].contains(n) { want("STAR", 1, 1, "Gary or Nigel, as promised") }
            want("ACT", n == 7 ? 6 : 8, 20, "scenes, and their endings")
            want("TURN", 2, 24, "scenes for what goes wrong, and their endings")
            want("NIGEL", 0, 2, "Nearly Nigel, twice at most")
            want("RACE", 0, 3, "one race at most")
            if n == 7 { want("TEAPOT", 1, 1, "she sees the teapot first") }
            count = [:]
        }
        private var walking: Bool {
            if g.play != nil { return false }
            if case .street = g.screen { return true }
            return g.screen == .wander && (g.errand != nil || g.rush != nil)
        }
        func tick() {
            beats += 1
            let t = Date().timeIntervalSinceReferenceDate
            if t - alive > 1.2 { note(String(format: "HANG %.1f s on %@", t - alive, "\(g.screen)")) }
            alive = t
            // the surprise nobody has met yet, so that each of them is played by somebody before it is played by you
            let wanted = [1: "awake", 2: "phone", 3: "shower", 4: "strap", 5: "toy", 6: "pigeon", 7: "phone"]
            if let d = g.day, let w = wanted[d.episode] {
                let star = Trouble.star(d.episode)?.id
                if d.used.isEmpty {
                    g.day?.used = Trouble.pool(.street, episode: d.episode).map(\.id).filter { $0 != w && $0 != star }
                } else if d.used.contains(w), d.used.count > 3 {
                    g.day?.used = d.used.filter { $0 == w || $0 == star }  // that one is met, so the rest can come out again
                }
            }
            if beats % 80 == 0, let w = g.world { weigh(w.scene) }
            let m = Bot.memory()
            peak = max(peak, m)
            if beats % 20 == 0 {
                note(
                    String(
                        format: "memory %.0f peak %.0f tiles %d frames %d slow %d screen %@", m, peak, g.world?.tilesHeld ?? 0,
                        g.world?.frames ?? 0, g.world?.slowFrames ?? 0, "\(g.screen)"))
            }
            if walking, g.sheet == nil, let w = g.world, w.ready {
                if beats % 12 == 0, w.view == nil || w.view?.scene !== w.scene {
                    blank += 1
                    if blank > 2 {
                        note("FAILED the street isn't on the screen")
                        blank = -9999
                    }
                }
                if w.onFeet && w.inRoad { note("FAILED she is on her feet in the road") }
                if w.damp > 3 { note("FAILED she is walking beside the water") }
                if w.inCar { note("FAILED the pram is in a car") }
                if races { return race(w) }
                if keys { return listen(w) }
                w.steer()
                w.dash = beats % 160 > 90  // some of the way at a run
                if beats % 200 < 7 && w.went > 8 { w.stick = CGPoint(x: 0.15, y: 1) }  // and a little in reverse
                if w.speed < 0.3 {
                    next += 1
                    if next > 24 {
                        note("STUCK at \(w.at.x) \(w.at.z)")
                        next = 0
                        w.stick = CGPoint(x: 1, y: 0.3)
                    }
                } else {
                    next = 0
                }
                if let r = g.rush, let m = r.phone ?? r.pram {
                    later += 1
                    if later > (rushes == 0 ? 34 : 14), !w.inRoad || later > 120 {  // slowly the first time, so that they pile up
                        later = 0
                        note("RUSH \(m.rawValue) calm \(Int(r.calm)) open \(r.open.count)")
                        w.stick = .zero
                        wait = 8
                        return g.answer(m)
                    }
                }
                if let d = g.day, d.needs[d.worst, default: 50] < 34, d.can(cure(d.worst)) == nil, !w.inRoad {
                    w.stick = .zero
                    g.openCare()
                    wait = 8
                }
                return
            }
            if g.play != nil {
                acting += 1
                if acting == 400 { note("FAILED a scene has not ended") }
            } else {
                acting = 0
            }
            if g.screen == .green, g.sheet == nil, let s = g.green?.scene, g.green?.seen == true { return play(s) }
            wait -= 1
            if wait > 0 { return }
            wait = fast ? 4 : 11
            act()
        }
        /// Follows her round the playground, and helps when the button comes up.
        private var helped = 0, acting = 0
        private func play(_ s: GreenScene) {
            let q = s.green
            for f in q.faults { note("FAILED \(f) at \(q.turn.thing) \(q.k)") }
            s.steer()
            s.dash = beats % 80 > 50
            if stage != "\(q.turn.thing) \(q.k)" {
                (stage, next) = ("\(q.turn.thing) \(q.k)", 0)
                note("GREEN \(stage) \(g.me.best.count)")
            }
            next += 1
            if next == 240 { note("STUCK at \(stage) \(q.mode) \(q.dad.x) \(q.dad.z)") }
            if next > 480 { note("FAILED the playground stopped at \(stage)") }
            helped = q.near ? helped + 1 : 0
            if helped > 4 {
                helped = 0
                s.help()
            }
        }
        /// Walks until the race is over and the laughing has stopped, and then goes to the next place.
        private func race(_ w: World) {
            later += 1
            w.steer()
            w.dash = w.racing
            if rest > 0 {
                rest -= 1
                w.stick = .zero
            }
            if w.racing { over = 1 } else if over > 0 { over += 1 }
            if over > 14 || later > 420 {
                note(over > 0 ? "RACED" : "NO RACE")
                over = 0
                g.errand = nil
                wait = 6
            }
        }
        /// Keeps its hands off and says what the keyboard is doing. It is happy once every key has worked.
        private var felt: Set<String> = []
        private func listen(_ w: World) {
            if beats % 8 == 0 {
                note(String(format: "KEYS ready, %.1f m, turned %.2f, %.1f a second", w.went, w.heading, w.speed))
            }
            if w.stick.y < -0.5, w.speed > 0.5 { felt.insert("walk") }
            if w.stick.y > 0.5, w.speed < -0.1 { felt.insert("back") }
            if w.stick.x < -0.5 { felt.insert("left") }
            if w.stick.x > 0.5 { felt.insert("right") }
            if w.dash { felt.insert("run") }
            if felt.contains("walk"), w.stick == .zero, !w.dash, w.speed == 0 { felt.insert("let go") }
            if felt.count != next {
                next = felt.count
                note("KEYS felt " + felt.sorted().joined(separator: ", "))
            }
        }
        private func weigh(_ s: SCNScene) {
            var geo: [ObjectIdentifier: (String, Int)] = [:], pic: [ObjectIdentifier: (String, Int)] = [:], mats = Set<ObjectIdentifier>(), nodes = 0
            func top(_ n: SCNNode) -> String { var q = n; var names: [String] = []; while let p = q.parent, p.parent != nil { names.append(q.name ?? ""); q = p }; return names.filter { !$0.isEmpty }.last ?? "?" }
            func image(_ c: Any?, _ o: String) {
                guard let c else { return }
                let i: CGImage
                if let u = c as? UIImage { guard let g = u.cgImage else { return }; i = g } else if CFGetTypeID(c as CFTypeRef) == CGImage.typeID { i = c as! CGImage } else { return }
                pic[ObjectIdentifier(i)] = ("\(o) \(i.width)x\(i.height)", i.width * i.height * 4 * 4 / 3)
            }
            image(s.background.contents, "sky"); image(s.lightingEnvironment.contents, "light")
            s.rootNode.enumerateHierarchy { n, _ in
                nodes += 1
                guard let g = n.geometry else { return }
                let o = top(n)
                var b = 0; for q in g.sources { b += q.vectorCount * q.componentsPerVector * q.bytesPerComponent }; for e in g.elements { b += e.data.count }
                if let k = n.skinner { b += k.boneWeights.data.count + k.boneIndices.data.count }
                if let m = n.morpher { for t in m.targets { for q in t.sources { b += q.vectorCount * q.componentsPerVector * q.bytesPerComponent } } }
                geo[ObjectIdentifier(g)] = (o, b)
                for m in g.materials { mats.insert(ObjectIdentifier(m)); for p in [m.diffuse, m.normal, m.roughness, m.metalness, m.emission, m.multiply, m.ambientOcclusion, m.transparent] { image(p.contents, o) } }
            }
            func list(_ d: [ObjectIdentifier: (String, Int)]) -> String { var t: [String: (Int, Int)] = [:]; for v in d.values { t[v.0, default: (0, 0)].0 += v.1; t[v.0, default: (0, 0)].1 += 1 }; return t.sorted { $0.value.0 > $1.value.0 }.prefix(14).map { "\($0.key) n\($0.value.1) \(String(format: "%.1f", Double($0.value.0) / 1e6))" }.joined(separator: " | ") }
            note("WEIGHT nodes \(nodes) materials \(mats.count) shapes \(geo.values.reduce(0) { $0 + $1.1 } / 1_000_000) MB: " + list(geo))
            note("WEIGHT pictures \(pic.values.reduce(0) { $0 + $1.1 } / 1_000_000) MB: " + list(pic))
        }
        private func cure(_ n: Need) -> Care {
            [
                .food: .feed, .cleanliness: .change, .rest: .rock, .fun: .play, .happiness: .play, .warmth: .layers,
                .comfort: .rock
            ][n]!
        }
        private func act() {
            if let s = g.sheet {
                switch s {
                case .hint, .play: wait = 1
                case .spanner(let q):
                    let ok = q.choices.filter { g.day?.has($0.needs) ?? true }
                    // a different way out each time, so that every scene is seen sooner or later
                    let fun = ok.filter { $0.game != nil && g.acted("\(q.id).\($0.id)") }
                    g.choose(q, fun.isEmpty ? ok.first { $0.game != nil } ?? ok[0] : fun[(only.first ?? 0) % fun.count])
                case .outcome: g.dismiss()
                case .again(let t, _):
                    var e = t
                    e.easy = true
                    g.sheet = .play(e)
                case .encore(_, let enough): enough()
                case .care:
                    if keys { note("KEYS felt baby") }
                    if let d = g.day { g.care(cure(d.worst)) }
                case .cafe: g.order(0)
                case .pause:
                    if keys { note("KEYS felt pause") }
                    g.sheet = nil
                case .job(let n): g.job(n)
                case .errand(let e): g.play(e)
                case .moment(let m): g.deal(m, choice: rushes)
                case .rushed:
                    note("RUSHED \(g.rush?.title ?? "") \(g.rush?.total ?? 0)")
                    rushes += 1
                    if rounds > 2 {
                        Comfort.shared.held = rushes % 4
                        NotificationCenter.default.post(name: UIApplication.didReceiveMemoryWarningNotification, object: nil)
                    }
                    if rushes < rounds { g.startRush() } else { g.leave() }
                }
                return
            }
            switch g.screen {
            case .title:
                if stage == "" {
                    stage = "a"
                    g.go(.homes)
                } else if stage == "end" {
                    wait = 9999
                } else if g.me.best.count < only.count {
                    g.go(.episodes)
                } else {
                    note("ALL DONE peak \(Int(peak))")
                    if tour || races {
                        g.go(.notebook)
                    } else if rush && rushes < rounds {
                        g.go(.rush)
                    } else {
                        note("FINISHED")
                        stage = "end"
                    }
                }
            case .homes:
                g.me.home = Railway.homes[0].name
                g.go(.dress)
            case .dress: g.go(.episodes)
            case .episodes: if let n = only.first(where: { g.me.best[$0] == nil }) { g.go(.brief(n)) } else { g.go(.title) }
            case .brief(let n):
                note("EPISODE \(n)")
                count = [:]
                g.begin(n)
            case .bag: g.pack([.nappies, .wipes, .milk, .snack, .spareClothes, .blanket])
            case .board: if let d = g.day { g.board(d.departures()[1], home: g.goingHome) }
            case .platform: wait = 1
            case .train(let h):
                wait = 4
                g.alight(home: h)
            case .plan(let n): g.take(g.routes(n)[n == 0 ? 0 : g.day?.episode == 2 && n == 1 ? 5 : 1], n)
            case .stride: wait = 1
            case .extra: if (g.day?.walked ?? 10) < 9.2 { g.lap(1) } else { g.headHome() }
            case .act: wait = 1
            case .result:
                check(g.result?.episode ?? 0)
                note("RESULT \(g.result?.medal.title ?? "") \(g.result?.total ?? 0)")
                g.screen = .title
            case .notebook: g.go(races ? .pick : .settings)
            case .rush: g.startRush()
            case .settings: g.go(Account.offered ? .join : .credits)
            case .join: g.go(.credits)
            case .credits: g.go(.pick)
            case .pick where races:
                guard next < 6 else {
                    note("FINISHED")
                    stage = "end"
                    return g.go(.title)
                }
                let e = Story.errands.filter {
                    ["southbank", "serpentine", "embankment", "potters", "lincolns", "towerbridge"].contains($0.id)
                }
                note("RACE at \(e[next % e.count].id)")
                later = 0
                g.run(e[next % e.count], age: [4, 5, 3][next % 3])
                next += 1
            case .pick:
                if let e = Story.errands.first(where: { !g.me.errands.contains($0.id) }), g.me.errands.count < 2 {
                    note("ERRAND \(e.id)")
                    g.run(e)
                } else {
                    note("FINISHED")
                    g.go(.title)
                    stage = "end"
                }
            case .wander:
                if g.errand == nil && g.rush == nil {
                    g.leave()
                    g.go(.pick)
                }
            case .street, .green: break
            }
        }
    }
#else
    /// There is no test player in the game that people install.
    final class Bot {
        func tick() {}
        func saw(_ s: String) {}
    }
#endif
