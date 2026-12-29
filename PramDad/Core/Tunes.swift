import Foundation

/// The band: a ukulele, a small set of bells, a soft bass and a shaker, all worked out in sums.
/// Both tunes were written for this game. There are no recordings and no samples.
public enum Tunes {
    /// Notes as a tune is hummed: MIDI numbers, one for each half beat, with 0 to hold on.
    private static let a = [
        [76, 0, 79, 0, 76, 74, 72, 0], [69, 0, 72, 0, 76, 0, 0, 0], [77, 0, 76, 74, 72, 0, 69, 0], [71, 0, 74, 0, 67, 0, 0, 0],
        [76, 0, 79, 0, 84, 83, 79, 0], [81, 0, 79, 76, 72, 0, 0, 0], [77, 76, 74, 0, 71, 0, 74, 0], [72, 0, 0, 67, 72, 0, 0, 0]
    ]
    private static let b = [
        [81, 0, 81, 79, 77, 0, 72, 0], [79, 0, 0, 76, 72, 0, 0, 0], [81, 0, 79, 81, 84, 0, 81, 0], [79, 0, 0, 0, 76, 0, 0, 0],
        [77, 0, 77, 76, 74, 0, 72, 0], [76, 0, 74, 72, 67, 0, 0, 0], [69, 0, 74, 0, 78, 0, 81, 0], [79, 0, 77, 0, 74, 0, 71, 0]
    ]
    private static let c = [48, 64, 67, 72], am = [45, 64, 69, 72], f = [41, 65, 69, 72], g = [43, 62, 67, 71],
        d7 = [50, 66, 69, 72],
        dm = [50, 65, 69, 74]
    private static let night = [
        [76, 0, 79], [77, 0, 72], [76, 74, 72], [74, 0, 0], [72, 0, 76], [77, 0, 81], [79, 0, 74], [76, 0, 0], [81, 0, 77],
        [79, 0, 76],
        [77, 74, 69], [71, 0, 74], [76, 0, 79], [77, 0, 69], [74, 0, 71], [72, 0, 0]
    ]

    /// A bright walk, about a minute long, that joins up with itself.
    public static func walk(rate: Double) -> [Float] {
        let half = 0.235
        let form = [a, a, b, a]
        let chords = [c, am, f, g, c, am, f, c]
        let bridge = [f, c, f, c, f, c, d7, g]
        var band = Band(seconds: Double(form.count * 8 * 8) * half, rate: rate)
        for (part, bars) in form.enumerated() {
            for (i, bar) in bars.enumerated() {
                let start = Double(part * 64 + i * 8) * half
                let chord = part == 2 ? bridge[i] : i == 6 ? dm : chords[i]
                for (k, n) in bar.enumerated() where n > 0 {
                    let at = start + (Double(k) + (k % 2 == 1 ? 0.16 : 0)) * half
                    if part == 1 { band.pluck(n - 12, at, 0.36, 1.0, 0.45) } else { band.bell(n, at, 0.15) }
                    if part == 3 { band.pluck(n - 12, at, 0.20, 0.8, 0.5) }
                }
                for k in 0..<4 {
                    let at = start + Double(k) * 2 * half
                    band.bass(k % 2 == 0 ? chord[0] : chord[0] + (k == 3 ? 7 : 0), at, k % 2 == 0 ? 0.26 : 0.14)
                    for (s, n) in chord.dropFirst().enumerated() {
                        band.pluck(n, at + half * 1.08 + Double(s) * 0.012, 0.13, 0.35, 0.55)
                    }
                    band.shake(at + half * 1.08, 0.05)
                    band.shake(at, 0.022)
                }
            }
        }
        return band.done()
    }

    /// The same family of notes, slowed to a rocking three.
    public static func lullaby(rate: Double) -> [Float] {
        let beat = 0.70
        let chords = [c, f, c, g, am, f, g, c, f, c, dm, g, c, f, g, c]
        var band = Band(seconds: Double(night.count * 3) * beat, rate: rate)
        for (i, bar) in night.enumerated() {
            let start = Double(i * 3) * beat
            for (k, n) in bar.enumerated() where n > 0 { band.bell(n, start + Double(k) * beat, 0.13, slow: true) }
            band.bass(chords[i][0], start, 0.20)
            for (k, n) in chords[i].dropFirst().enumerated() {
                band.pluck(n - 12, start + Double(k) * beat, 0.20, 1.6, 0.8)
                band.pluck(n, start + (Double(k) + 0.5) * beat, 0.11, 1.4, 0.8)
            }
        }
        return band.done()
    }
}

/// Adds notes to a loop. What rings past the end comes round to the beginning, so nobody hears the join.
struct Band {
    private var out: [Float], dice = Dice(3)
    private let rate: Double
    init(seconds: Double, rate: Double) {
        self.rate = rate
        out = [Float](repeating: 0, count: Int(seconds * rate))
    }
    private func pitch(_ n: Int) -> Double { 440 * pow(2, Double(n - 69) / 12) }
    private mutating func add(_ at: Double, _ seconds: Double, _ f: (Double) -> Double) {
        let from = Int(at * rate)
        let n = Int(seconds * rate)
        for i in 0..<n {
            let fade = min(1, Double(n - i) / 400)
            out[(from + i) % out.count] += Float(f(Double(i) / rate) * fade)
        }
    }
    mutating func bell(_ n: Int, _ at: Double, _ v: Double, slow: Bool = false) {
        let w = 2 * Double.pi * pitch(n)
        let k = slow ? 1.8 : 3.4
        add(at, slow ? 2.2 : 1.3) { t in
            v * min(1, t * 400)
                * (sin(w * t) * exp(-t * k) + 0.30 * sin(w * 2.76 * t) * exp(-t * k * 3) + 0.10 * sin(w * 5.4 * t)
                    * exp(-t * k * 7))
        }
    }
    mutating func bass(_ n: Int, _ at: Double, _ v: Double) {
        let w = 2 * Double.pi * pitch(n)
        add(at, 0.5) { t in v * min(1, t * 120) * exp(-t * 5) * (sin(w * t) + 0.35 * sin(2 * w * t) + 0.12 * sin(3 * w * t)) }
    }
    mutating func shake(_ at: Double, _ v: Double) {
        var last = 0.0
        var d = dice
        add(at, 0.07) { t in
            let n = d.unit() * 2 - 1
            let high = n - last
            last = n
            return v * high * exp(-t * 60)
        }
        dice = d
    }
    /// A string, after Karplus and Strong: a burst of noise going round and round, getting softer.
    mutating func pluck(_ n: Int, _ at: Double, _ v: Double, _ seconds: Double, _ soft: Double) {
        let p = max(2, Int(rate / pitch(n)))
        var ring = (0..<p).map { _ in dice.unit() * 2 - 1 }
        for k in 1..<p { ring[k] = ring[k] * (1 - soft) + ring[k - 1] * soft }
        let mean = ring.reduce(0, +) / Double(p)
        for k in 0..<p { ring[k] -= mean }
        var i = 0
        add(at, seconds) { t in
            let j = i % p
            let y = ring[j]
            ring[j] = (ring[j] + ring[(j + 1) % p]) * 0.4985
            i += 1
            return y * v * min(1, t * 500)
        }
    }
    /// Never louder than full, whatever the band gets up to.
    func done() -> [Float] {
        let top = out.reduce(0) { max($0, abs($1)) }
        return top > 0.85 ? out.map { $0 * 0.85 / top } : out
    }
}
