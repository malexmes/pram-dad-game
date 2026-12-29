import AVFoundation
import UIKit

/// All sound is made here, from sums. Nothing is recorded and nothing is borrowed.
final class Sound {
    static let shared = Sound()
    enum Cue: String, CaseIterable { case tap, pop, good, poor, coo, cry, rumble, step, shutter, chime, coffee, honk, ring, buzz }
    /// Everything to do with the engine happens here, one thing at a time, so that a slow sound service never holds up the game.
    private let desk = DispatchQueue(label: "sound", qos: .userInitiated)
    private lazy var engine = AVAudioEngine()
    private lazy var band = AVAudioPlayerNode()
    private let rate = 22050.0
    private let format = AVAudioFormat(standardFormatWithSampleRate: 22050, channels: 1)!
    private var voices: [AVAudioPlayerNode] = [], clips: [Cue: AVAudioPCMBuffer] = [:], tunes: [String: AVAudioPCMBuffer] = [:]
    private var turn = 0, playing = "", built = false, awake = false
    private var opened = false  // only used by the screens
    var on = true
    var music = true { didSet { desk.async { [music] in self.band.volume = music ? 0.34 : 0 } } }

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
            self.voices.forEach { $0.stop() }
            self.band.stop()
            self.engine.pause()
        }
    }
    func play(_ c: Cue, _ v: Float = 1) {
        guard on else { return }
        desk.async {
            guard self.built, self.engine.isRunning, let b = self.clips[c] else { return }
            self.turn = (self.turn + 1) % self.voices.count
            let p = self.voices[self.turn]
            p.stop()
            p.volume = v
            p.scheduleBuffer(b)
            p.play()
        }
    }
    func tune(_ n: String) {
        desk.async {
            guard n != self.playing else { return }
            self.playing = n
            self.strike()
        }
    }

    // MARK: only on the desk

    private func build(_ music: Bool) {
        built = true
        try? AVAudioSession.sharedInstance().setCategory(.ambient, options: .mixWithOthers)
        for _ in 0..<5 {
            let v = AVAudioPlayerNode()
            engine.attach(v)
            engine.connect(v, to: engine.mainMixerNode, format: format)
            voices.append(v)
        }
        engine.attach(band)
        engine.connect(band, to: engine.mainMixerNode, format: format)
        band.volume = music ? 0.34 : 0
        for q in Cue.allCases { clips[q] = make(q) }
        tunes["street"] = buffer(Tunes.walk(rate: rate))
        tunes["lullaby"] = buffer(Tunes.lullaby(rate: rate))
        let news = NotificationCenter.default
        _ = news.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: nil) { [self] n in
            if (n.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt) == AVAudioSession.InterruptionType.ended.rawValue {
                desk.async { self.run() }
            }
        }
        _ = news.addObserver(forName: .AVAudioEngineConfigurationChange, object: engine, queue: nil) { [self] _ in
            desk.async { self.run() }
        }
    }
    private func run() {
        guard built, awake else { return }
        try? AVAudioSession.sharedInstance().setActive(true)
        if !engine.isRunning {
            engine.prepare()
            do { try engine.start() } catch { return }
        }
        if !band.isPlaying { strike() }
    }
    private func strike() {
        guard built, engine.isRunning else { return }
        band.stop()
        guard let b = tunes[playing] else { return }
        band.scheduleBuffer(b, at: nil, options: .loops)
        band.play()
    }

    private func buffer(_ s: [Float]) -> AVAudioPCMBuffer? {
        guard let b = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(s.count)) else { return nil }
        b.frameLength = b.frameCapacity
        for (i, v) in s.enumerated() { b.floatChannelData![0][i] = max(-1, min(1, v)) }
        return b
    }
    private func wave(_ secs: Double, _ f: (Double) -> Double) -> [Float] {
        let n = Int(secs * rate)
        return (0..<n).map { i in
            let t = Double(i) / rate
            return Float(f(t) * min(1, t * 300) * min(1, (secs - t) * 60))
        }
    }
    private func make(_ c: Cue) -> AVAudioPCMBuffer? {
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
