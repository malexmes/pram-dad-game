import AVFoundation
import UIKit

/// The sounds are made here, from sums. The music is four small files, given to everybody by the person who wrote them (docs/ASSET_LICENSING.md).
/// iOS reads the music from the disk a little at a time, so a tune never sits in memory. Everything is played by AVAudioPlayer, which says no
/// when it cannot play. An audio engine stops the whole app instead, for instance when a call comes in at the wrong moment.
final class Sound: NSObject, AVAudioPlayerDelegate {
    static let shared = Sound()
    enum Cue: String, CaseIterable {
        case tap, pop, good, poor, coo, giggle, cry, rumble, step, shutter, chime, coffee, honk, ring, buzz, prr, woof, fanfare,
            note, cheer
    }
    /// Everything to do with sound happens here, one thing at a time, so that a slow sound service never holds up the game.
    private let desk = DispatchQueue(label: "sound", qos: .userInitiated)
    private var band: AVAudioPlayer?
    private static let level: Float = 0.42, walks = ["road", "walk", "together"]
    private var next = 0, loud: Float = Sound.level
    private let rate = 22050.0
    private var clips: [Cue: [AVAudioPlayer]] = [:]  // two of each, so that one can start before the last has finished
    private var playing = "", built = false, awake = false
    private var opened = false  // only used by the screens
    var on = true
    var music = true {
        didSet {
            desk.async { [music] in
                self.loud = music ? Sound.level : 0
                self.band?.volume = self.loud
            }
        }
    }

    /// The app has come to the front. The first time, the sound waits until the title picture is up.
    func start() {
        let first = music
        desk.async { self.awake = true }
        desk.asyncAfter(deadline: .now() + (opened ? 0.2 : 2)) {
            guard self.awake else { return }
            if !self.built { self.build(first) }
            self.run()
        }
        opened = true
    }
    func pause() {
        desk.async {
            self.awake = false
            guard self.built else { return }
            self.clips.values.joined().forEach { $0.stop() }
            self.band?.pause()
        }
    }
    func play(_ c: Cue, _ v: Float = 1) {
        guard on else { return }
        desk.async {
            guard self.built, self.awake, let two = self.clips[c], let p = two.first(where: { !$0.isPlaying }) ?? two.first else {
                return
            }
            p.currentTime = 0
            p.volume = v
            p.play()
        }
    }
    func tune(_ n: String) {
        desk.async {
            guard n != self.playing else {
                if let b = self.band, !b.isPlaying, b.currentTime == 0 { self.strike() }  // it came to its end
                return
            }
            self.playing = n
            self.strike()
        }
    }

    // MARK: only on the desk

    private func build(_ music: Bool) {
        built = true
        loud = music ? Sound.level : 0
        load()
        let news = NotificationCenter.default
        _ = news.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: nil) { [self] n in
            if (n.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt) == AVAudioSession.InterruptionType.ended.rawValue {
                desk.async { self.run() }
            }
        }
        // very rarely iOS starts its whole sound service again, and every player has to be made afresh
        _ = news.addObserver(forName: AVAudioSession.mediaServicesWereResetNotification, object: nil, queue: nil) { [self] _ in
            desk.async {
                self.band = nil
                self.load()
                self.run()
            }
        }
    }
    private func load() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: .mixWithOthers)
        for q in Cue.allCases {
            let d = make(q)
            clips[q] = (0..<2).compactMap { _ in try? AVAudioPlayer(data: d, fileTypeHint: AVFileType.wav.rawValue) }
        }
    }
    private func run() {
        guard built, awake else { return }
        try? AVAudioSession.sharedInstance().setActive(true)
        if let band, !band.isPlaying { band.play() } else if band == nil { strike() }
    }
    /// Starts whatever should be playing. On the street, that is the next of three walking tunes.
    private func strike() {
        guard built, awake else { return }
        band?.delegate = nil
        band?.stop()
        band = nil
        guard !playing.isEmpty else { return }
        let name = playing == "lullaby" ? "lullaby" : Sound.walks[next % Sound.walks.count]
        if playing != "lullaby" { next += 1 }
        guard let u = Bundle.main.url(forResource: name, withExtension: "m4a"), let p = try? AVAudioPlayer(contentsOf: u) else {
            return
        }
        p.volume = loud
        p.numberOfLoops = playing == "lullaby" ? -1 : 0
        p.delegate = self
        band = p
        p.play()
    }
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) { desk.async { self.strike() } }

    /// A sound in memory, as a small WAV file: 16 bits, one channel.
    private func buffer(_ s: [Float]) -> Data {
        var d = Data()
        func put(_ t: String) { d.append(contentsOf: t.utf8) }
        func long(_ n: Int) { for k in 0..<4 { d.append(UInt8(truncatingIfNeeded: n >> (8 * k))) } }
        func short(_ n: Int) { for k in 0..<2 { d.append(UInt8(truncatingIfNeeded: n >> (8 * k))) } }
        put("RIFF")
        long(36 + s.count * 2)
        put("WAVEfmt ")
        long(16)
        short(1)
        short(1)
        long(Int(rate))
        long(Int(rate) * 2)
        short(2)
        short(16)
        put("data")
        long(s.count * 2)
        for v in s { short(Int(max(-1, min(1, v.isFinite ? v : 0)) * 32767)) }
        return d
    }
    private func wave(_ secs: Double, _ f: (Double) -> Double) -> [Float] {
        let n = Int(secs * rate)
        return (0..<n).map { i in
            let t = Double(i) / rate
            return Float(f(t) * min(1, t * 300) * min(1, (secs - t) * 60))
        }
    }
    private func make(_ c: Cue) -> Data {
        let tau = 2 * Double.pi
        func s(_ x: Double) -> Double { sin(tau * x) }
        var noise = Dice(7)
        var low = 0.0
        func n() -> Double { noise.unit() * 2 - 1 }
        switch c {
        case .tap: return buffer(wave(0.06) { t in s(620 * t) * exp(-t * 60) * 0.5 })
        case .pop: return buffer(wave(0.14) { t in s((300 + 900 * t * 6) * t) * exp(-t * 22) * 0.6 })
        case .good:
            return buffer(
                wave(0.7) { t in
                    [523.25, 659.25, 783.99, 1046.5].enumerated().reduce(0) { a, q in
                        let u = t - Double(q.offset) * 0.09
                        return u < 0 ? a : a + s(q.element * u) * exp(-u * 6) * 0.26
                    }
                })
        case .poor:
            return buffer(
                wave(0.6) { t in
                    let f = 233 - 70 * t
                    return (s(f * t) + 0.4 * s(2 * f * t)) * exp(-t * 3.5) * 0.35 * (1 + 0.3 * s(7 * t))
                })
        case .coo:
            return buffer(
                wave(0.5) { t in
                    let f = 420 + 160 * sin(t * 6.3)
                    return (s(f * t) + 0.25 * s(2 * f * t)) * sin(.pi * t / 0.5) * 0.35
                })
        case .giggle:  // six little "heh"s, each a bit lower than the last, with some breath in them
            return buffer(
                wave(1.15) { t in
                    let k = floor(t / 0.17)
                    let u = t - k * 0.17
                    if k > 5 || u > 0.13 { return 0 }
                    let f = 610 - 34 * k + 150 * sin(.pi * u / 0.13)
                    low += (n() - low) * 0.4
                    let voice = s(f * t) + 0.45 * s(2 * f * t) + 0.2 * s(3 * f * t) + 0.35 * low
                    return voice * pow(sin(.pi * u / 0.13), 0.8) * (0.34 - 0.035 * k)
                })
        case .cry:
            return buffer(
                wave(1.5) { t in
                    let u = t.truncatingRemainder(dividingBy: 0.75)
                    let f = 470 + 90 * sin(.pi * min(1, u / 0.6)) + 9 * s(6 * t)
                    return u > 0.62 ? 0 : (s(f * t) * 0.5 + s(2 * f * t) * 0.3 + s(3 * f * t) * 0.18) * sin(.pi * u / 0.62) * 0.30
                })
        case .rumble:
            return buffer(
                wave(1.2) { t in
                    low += (n() - low) * 0.05
                    return (low * 3 + s((58 - 14 * t) * t) * 0.6) * (0.4 + 0.6 * abs(s(5.5 * t))) * sin(.pi * t / 1.2) * 0.7
                })
        case .step:
            return buffer(
                wave(0.07) { t in
                    low += (n() - low) * 0.3
                    return low * exp(-t * 70) * 0.5
                })
        case .shutter: return buffer(wave(0.16) { t in n() * (exp(-t * 90) + (t > 0.08 ? exp(-(t - 0.08) * 90) : 0)) * 0.35 })
        case .chime:
            return buffer(
                wave(1.4) { t in
                    [392.0, 523.25, 440].enumerated().reduce(0) { a, q in
                        let u = t - Double(q.offset) * 0.26
                        return u < 0 ? a : a + (s(q.element * u) + 0.3 * s(q.element * 2.01 * u)) * exp(-u * 3) * 0.22
                    }
                })
        case .coffee:
            return buffer(
                wave(0.9) { t in
                    low += (n() - low) * 0.5
                    return (low * 0.5 + s(180 * t) * 0.05) * sin(.pi * t / 0.9) * 0.5
                })
        case .ring:  // home: two warm notes, twice
            return buffer(
                wave(1.1) { t in
                    [659.25, 830.6, 659.25, 987.8].enumerated().reduce(0) { a, q in
                        let u = t - Double(q.offset) * 0.16
                        return u < 0 ? a : a + (s(q.element * u) + 0.25 * s(q.element * 2 * u)) * exp(-u * 7) * 0.26
                    }
                })
        case .buzz:  // work: a phone against a set of keys
            return buffer(
                wave(0.7) { t in (t.truncatingRemainder(dividingBy: 0.36) < 0.24 ? 1 : 0) * (s(145 * t) + 0.5 * s(290 * t)) * 0.2
                })
        case .prr:  // a pigeon, or Dad being one
            return buffer(
                wave(0.95) { t in
                    let u = t < 0.42 ? t / 0.42 : (t - 0.42) / 0.53
                    let f = (t < 0.42 ? 330 : 390) + 46 * sin(.pi * u)
                    return (s(f * t) + 0.3 * s(2 * f * t)) * sin(.pi * min(1, u)) * (0.62 + 0.38 * s(23 * t)) * 0.34
                })
        case .woof:
            return buffer(
                wave(0.5) { t in
                    let u = t.truncatingRemainder(dividingBy: 0.25)
                    low += (n() - low) * 0.35
                    let f = 260 - 520 * u
                    return u > 0.15 ? 0 : (s(f * u) + 0.5 * s(2 * f * u) + low * 0.8) * sin(.pi * u / 0.15) * 0.4
                })
        case .fanfare:  // our own four notes, on a cheap trumpet
            return buffer(
                wave(1.9) { t in
                    [(0.0, 392.0, 0.16), (0.18, 392, 0.16), (0.36, 523.25, 0.3), (0.7, 659.25, 1.15)].reduce(0) { a, q in
                        let u = t - q.0
                        guard u > 0, u < q.2 else { return a }
                        let f = q.1 * (1 + 0.006 * s(5.5 * u) * min(1, u * 3))
                        let v = (1...6).reduce(0.0) { $0 + s(f * Double($1) * u) / pow(Double($1), 0.8) }
                        return a + v * min(1, u * 40) * min(1, (q.2 - u) * 14) * 0.13
                    }
                })
        case .note:
            return buffer(wave(0.3) { t in (s(523.25 * t) + 0.4 * s(1046.5 * t) + 0.25 * s(1569.75 * t)) * exp(-t * 7) * 0.32 })
        case .cheer:  // a coach party, a little way off
            return buffer(
                wave(1.8) { t in
                    low += (n() - low) * 0.22
                    let clap = pow(abs(s(4.3 * t + 0.1 * s(1.7 * t))), 6) * n() * 0.5
                    let voices = [310.0, 370, 415, 520].reduce(0.0) { $0 + s(($1 + 26 * s(0.7 * t)) * t) } * 0.07
                    return (low * 0.7 + clap + voices) * sin(.pi * min(1, t / 1.8)) * 0.42
                })
        case .honk: return buffer(wave(0.35) { t in (s(311 * t) + s(392 * t) + 0.4 * s(622 * t)) * 0.16 })
        }
    }
}

/// Small taps you can feel.
enum Buzz {
    static var on = true
    static func tap() { if on { UIImpactFeedbackGenerator(style: .light).impactOccurred() } }
    static func thud() { if on { UIImpactFeedbackGenerator(style: .heavy).impactOccurred() } }
    static func good() { if on { UINotificationFeedbackGenerator().notificationOccurred(.success) } }
    static func bad() { if on { UINotificationFeedbackGenerator().notificationOccurred(.warning) } }
}
