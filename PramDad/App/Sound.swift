import AVFoundation
import UIKit

/// All sound is made here, from sums. Nothing is recorded and nothing is borrowed.
final class Sound {
    static let shared = Sound()
    enum Cue: String, CaseIterable { case tap, pop, good, poor, coo, cry, rumble, step, shutter, chime, coffee, honk }
    private let engine = AVAudioEngine(), rate = 22050.0
    private var voices: [AVAudioPlayerNode] = [], band = AVAudioPlayerNode(), clips: [Cue: AVAudioPCMBuffer] = [:],
        tunes: [String: AVAudioPCMBuffer] = [:], turn = 0, playing = "", ok = false
    var on = true
    var music = true { didSet { band.volume = music ? 0.34 : 0 } }
    private lazy var format = AVAudioFormat(standardFormatWithSampleRate: rate, channels: 1)!
    func start() {
        guard !ok else {
            resume()
            return
        }
        ok = true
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
        resume()
        NotificationCenter.default.addObserver(forName: AVAudioSession.interruptionNotification, object: nil, queue: .main) {
            [weak self] n in
            if (n.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt) == AVAudioSession.InterruptionType.ended.rawValue {
                self?.resume()
            }
        }
        NotificationCenter.default.addObserver(forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main) {
            [weak self] _ in self?.resume()
        }
        DispatchQueue.global(qos: .utility).async {
            var c: [Cue: AVAudioPCMBuffer] = [:]
            for q in Cue.allCases { c[q] = self.make(q) }
            let t: [String: AVAudioPCMBuffer] = ["street": self.tune(false), "lullaby": self.tune(true)].compactMapValues { $0 }
            DispatchQueue.main.async {
                self.clips = c
                self.tunes = t
                let p = self.playing
                self.playing = ""
                self.tune(p)
            }
        }
    }
    func resume() {
        guard ok else { return }
        try? AVAudioSession.sharedInstance().setActive(true)
        if !engine.isRunning {
            engine.prepare()
            do { try engine.start() } catch { return }
        }
        if !playing.isEmpty, !band.isPlaying {
            let p = playing
            playing = ""
            tune(p)
        }
    }
    func pause() {
        guard ok else { return }
        voices.forEach { $0.stop() }
        band.stop()
        engine.pause()
    }
    func play(_ c: Cue, _ v: Float = 1) {
        guard on, ok, engine.isRunning, let b = clips[c] else { return }
        turn = (turn + 1) % voices.count
        let p = voices[turn]
        p.stop()
        p.volume = v
        p.scheduleBuffer(b)
        p.play()
    }
    func tune(_ n: String) {
        guard n != playing else { return }
        playing = n
        guard ok, engine.isRunning else { return }
        band.stop()
        if let b = tunes[n] {
            band.scheduleBuffer(b, at: nil, options: .loops)
            band.play()
        }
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
        case .honk: return buffer(wave(0.35) { t in (s(311 * t) + s(392 * t) + 0.4 * s(622 * t)) * 0.16 })
        }
    }
    /// Two short original tunes on a plucked string: one for walking, one for falling asleep.
    private func tune(_ slow: Bool) -> AVAudioPCMBuffer? {
        let beat = slow ? 0.62 : 0.34
        let melody: [Int?] =
            slow
            ? [
                67, nil, 64, nil, 65, nil, 62, nil, 64, nil, 60, nil, 62, nil, nil, nil, 67, nil, 69, nil, 65, nil, 62, nil, 64,
                62, 60, nil, 60, nil, nil, nil
            ]
            : [
                72, nil, 76, 74, 72, nil, 67, nil, 69, nil, 72, 71, 69, nil, 64, nil, 65, nil, 69, 67, 65, 64, 62, nil, 67, nil,
                71, nil, 74, nil, nil, nil, 72, 72, 76, nil, 79, nil, 76, nil, 77, nil, 76, 74, 72, nil, 69, nil, 67, nil, 72,
                nil, 76, 74, 71, nil, 72, nil, nil, 67, 72, nil, nil, nil
            ]
        let bass = slow ? [48, 53, 55, 48] : [48, 45, 41, 43, 48, 41, 43, 48]
        let total = Int(Double(melody.count) * beat * rate)
        var o = [Float](repeating: 0, count: total)
        var d = Dice(3)
        func pluck(_ m: Int, _ at: Double, _ v: Float, _ len: Double, _ soft: Float) {
            let f = 440 * pow(2, Double(m - 69) / 12)
            let p = max(2, Int(rate / f))
            var r = (0..<p).map { _ in Float(d.unit() * 2 - 1) }
            for k in 1..<p { r[k] = r[k] * (1 - soft) + r[k - 1] * soft }
            let s0 = Int(at * rate)
            let n = Int(len * rate)
            for i in 0..<n {
                let j = i % p
                let y = r[j]
                r[j] = (r[j] + r[(j + 1) % p]) * 0.4985
                o[(s0 + i) % total] += y * v * min(1, Float(n - i) / 900)
            }
        }
        for (i, m) in melody.enumerated() {
            if let m { pluck(m, Double(i) * beat, slow ? 0.30 : 0.34, slow ? 1.9 : 0.9, slow ? 0.75 : 0.5) }
        }
        let span = Double(melody.count) / Double(bass.count)
        for (i, b) in bass.enumerated() {
            let t = Double(i) * span * beat
            if slow {
                for (k, q) in [0, 7, 12, 16, 12, 7].enumerated() { pluck(b + q, t + Double(k) * beat * 1.33, 0.20, 1.7, 0.8) }
            } else {
                for k in 0..<Int(span / 2) {
                    pluck(b + (k % 2 == 0 ? 0 : 7), t + Double(k) * 2 * beat, 0.42, 0.6, 0.85)
                    for q in [12, 16, 19] { pluck(b + q, t + Double(k) * 2 * beat + beat, 0.10, 0.25, 0.6) }
                }
            }
        }
        return buffer(o)
    }
}
enum Buzz {
    static var on = true
    static func tap() { if on { UIImpactFeedbackGenerator(style: .light).impactOccurred() } }
    static func thud() { if on { UIImpactFeedbackGenerator(style: .heavy).impactOccurred() } }
    static func good() { if on { UINotificationFeedbackGenerator().notificationOccurred(.success) } }
    static func bad() { if on { UINotificationFeedbackGenerator().notificationOccurred(.warning) } }
}
