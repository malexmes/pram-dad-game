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
            .food: "Chewing a fist. Hers, then mine.", .cleanliness: "There is a smell. It has weight.",
            .rest: "Rubbing her eyes. Angry with the sky.", .fun: "She has stared at that wall for a while. The wall is losing.",
            .happiness: "She wants a song and a silly face. My speciality.", .warmth: "Cold nose. Colder look.",
            .comfort: "Arching like a small bridge. Something is not comfy."
        ][n]!
    }
}
