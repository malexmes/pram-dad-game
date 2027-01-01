import SceneKit
import UIKit
import os

/// Listens to the phone: how much memory is left, how hot it is and whether it is saving its battery. The street follows (Core/Ease.swift).
final class Comfort {
    static let shared = Comfort()
    private(set) var ease = Ease(level: 0)
    /// Only for tests: holds one level, so that every level is walked through before a player meets it.
    var held: Int? { didSet { check(0) } }
    private var easing = Easing(), strain = Strain(), warned = 0.0, cut = false
    private let mark: URL

    private init() {
        mark = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0].appendingPathComponent("out")
        // The mark is there while the game is on the screen. If it is there already, the game was cut off last time.
        cut = FileManager.default.fileExists(atPath: mark.path)
        _ = NotificationCenter.default.addObserver(
            forName: UIApplication.didReceiveMemoryWarningNotification, object: nil, queue: .main
        ) { [weak self] _ in
            self?.warned = 90
            self?.check(0)
        }
        check(0)
    }
    func opened() { FileManager.default.createFile(atPath: mark.path, contents: nil) }
    func closed() { try? FileManager.default.removeItem(at: mark) }

    /// How many pictures a second the street really managed. Test computers are always slow, so there it is not listened to.
    func drew(_ rate: Double) {
        #if !targetEnvironment(simulator) && !targetEnvironment(macCatalyst)
            strain.feel(drawn: rate, wanted: ease.frames)
        #endif
    }

    /// Asked every couple of seconds on the street, and before each new picture.
    func check(_ seconds: Double) {
        let phone = ProcessInfo.processInfo
        warned = max(0, warned - seconds)
        let left = Double(os_proc_available_memory()) / 1_048_576
        let heat = [ProcessInfo.ThermalState.nominal: 0, .fair: 1, .serious: 2, .critical: 3][phone.thermalState] ?? 0
        easing.feel(
            Ease.level(
                gigabytes: Double(phone.physicalMemory) / 1_073_741_824, free: left > 0 ? left : nil, heat: heat,
                warned: warned > 0, cut: cut), after: seconds)
        ease = Ease(level: held ?? max(easing.level, strain.level), saving: phone.isLowPowerModeEnabled)
    }
}

extension SCNView {
    /// Draws no more dots than the phone can manage comfortably. Said twice, because joining a window puts the number back.
    func sharpen() {
        let set = { [weak self] in
            guard let self else { return }
            self.contentScaleFactor = min(self.window?.screen.scale ?? UIScreen.main.scale, Comfort.shared.ease.sharp)
        }
        set()
        DispatchQueue.main.async(execute: set)
    }
}
