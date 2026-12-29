import SwiftUI

extension Director {
    // MARK: looking after everybody
    func openCare() {
        if across({ [weak self] in self?.openCare() }) { return }
        flush()
        tap()
        sheet = .care
    }
    func care(_ c: Care) {
        let seated = world?.nearBench ?? true
        tap()
        let end = { [weak self] (q: Double) in
            guard let self, var d = self.day else { return }
            let l = d.care(c, quality: q, seated: seated)
            self.day = d
            self.world?.dad.mark(d.stains)
            self.save()
            self.over(c.title, l, q > 0.45)
        }
        if let g = c.game {
            sheet = .play(Trial(game: g, title: c == .change && !seated ? "Change, with no table" : c.title, done: end))
        } else {
            end(1)
        }
    }
    func order(_ i: Int) {
        tap()
        Sound.shared.play(.coffee)
        guard var d = day else { return }
        let l = d.coffee(i)
        day = d
        save()
        over(Words.orders[i].name, l, true)
    }
    func clue(_ n: Need) -> String {
        [
            .food: "She's eating her own fist. Now she's eating mine. It's a clue.",
            .cleanliness: "There's a whiff. A man just moved seats, and we're outdoors.",
            .rest: "She's rubbing her eyes. I'm rubbing mine. Only one of us gets a nap.",
            .fun: "She's staring at a wall. It's a nice wall, but I can do better.",
            .happiness: "She'd like a silly face. I've only got the one. She loves it.",
            .warmth: "Chilly nose. She can have my scarf. Oh. She's got my scarf.",
            .comfort: "She's gone the shape of a bridge. Something isn't comfy."
        ][n] ?? "She'd like something. We'll work it out together."
    }
}
