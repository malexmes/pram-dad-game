import SwiftUI

extension Director {
    // MARK: looking after everybody
    func openCare() {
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
            .food: "She's chewing her fist. Now she's chewing mine.",
            .cleanliness: "There's a bit of a whiff. I'm learning to spot these.",
            .rest: "She's rubbing her eyes. I know this one now.",
            .fun: "She's been looking at that wall for a while. She'd love a game.",
            .happiness: "She'd like a song and a silly face. I can do that!", .warmth: "Chilly nose. Time for another layer.",
            .comfort: "She's wriggling. Something isn't comfy."
        ][n]!
    }
}
