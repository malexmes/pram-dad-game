import SwiftUI
import UIKit

/// On a Mac, or with a keyboard plugged in, the keys do what the thumb does. The thumb, or the mouse, always works as well.
enum Key: Hashable {
    case up, down, left, right, run, go, pause, baby
    case number(Int)

    static func of(_ c: UIKeyboardHIDUsage) -> Key? {
        switch c {
        case .keyboardUpArrow, .keyboardW: .up
        case .keyboardDownArrow, .keyboardS: .down
        case .keyboardLeftArrow, .keyboardA: .left
        case .keyboardRightArrow, .keyboardD: .right
        case .keyboardLeftShift, .keyboardRightShift: .run
        case .keyboardSpacebar, .keyboardReturnOrEnter, .keypadEnter: .go
        case .keyboardEscape, .keyboardP: .pause
        case .keyboardB: .baby
        case .keyboard1: .number(0)
        case .keyboard2: .number(1)
        case .keyboard3: .number(2)
        case .keyboard4: .number(3)
        case .keyboard5: .number(4)
        default: nil
        }
    }
    /// True where there is a keyboard for certain, so that the hints can talk about it.
    static var desk: Bool {
        #if targetEnvironment(macCatalyst)
            true
        #else
            ProcessInfo.processInfo.isiOSAppOnMac
        #endif
    }
}

/// Listens while it is on the screen. Nothing can be left held down: going away, a pause or another window lets go of every key.
struct Keys: UIViewRepresentable {
    /// A key has just gone down.
    var press: (Key) -> Void = { _ in }
    /// What is held has changed.
    var held: (Set<Key>) -> Void = { _ in }
    /// Every frame while something is held.
    var tick: ((Set<Key>, Double) -> Void)?

    final class Listener: UIView {
        var keys: Keys?
        private var down: Set<Key> = [], link: CADisplayLink?
        override var canBecomeFirstResponder: Bool { true }
        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard window != nil else { return letGo() }
            // after the page before has finished going away
            DispatchQueue.main.async { [weak self] in if self?.window != nil { _ = self?.becomeFirstResponder() } }
        }
        override func resignFirstResponder() -> Bool {
            letGo()
            return super.resignFirstResponder()
        }
        override func pressesBegan(_ p: Set<UIPress>, with e: UIPressesEvent?) {
            let new = p.compactMap { $0.key.flatMap { Key.of($0.keyCode) } }
            guard !new.isEmpty else { return super.pressesBegan(p, with: e) }
            for k in new where !down.contains(k) { keys?.press(k) }
            change(down.union(new))
        }
        override func pressesEnded(_ p: Set<UIPress>, with e: UIPressesEvent?) {
            let old = p.compactMap { $0.key.flatMap { Key.of($0.keyCode) } }
            guard !old.isEmpty else { return super.pressesEnded(p, with: e) }
            change(down.subtracting(old))
        }
        override func pressesCancelled(_ p: Set<UIPress>, with e: UIPressesEvent?) {
            letGo()
            super.pressesCancelled(p, with: e)
        }
        func letGo() { if !down.isEmpty { change([]) } }
        private func change(_ n: Set<Key>) {
            guard n != down else { return }
            down = n
            keys?.held(n)
            if n.isEmpty || keys?.tick == nil {
                link?.invalidate()
                link = nil
            } else if link == nil {
                let l = CADisplayLink(target: self, selector: #selector(step))
                l.add(to: .main, forMode: .common)
                link = l
            }
        }
        @objc private func step(_ l: CADisplayLink) { keys?.tick?(down, min(0.05, l.targetTimestamp - l.timestamp)) }
    }
    func makeCoordinator() -> Listener { Listener() }
    func makeUIView(context c: Context) -> Listener {
        let v = c.coordinator
        v.keys = self
        v.isUserInteractionEnabled = false
        v.isAccessibilityElement = false
        NotificationCenter.default.addObserver(
            v, selector: #selector(Listener.away), name: UIApplication.willResignActiveNotification, object: nil)
        return v
    }
    func updateUIView(_ v: Listener, context: Context) { v.keys = self }
    static func dismantleUIView(_ v: Listener, coordinator: Listener) {
        v.letGo()
        v.keys = nil
    }
}
extension Keys.Listener {
    @objc func away() { letGo() }
}

/// The street and the playground: push, turn, reverse and run.
struct WalkKeys: View {
    let world: any Steered
    var go: () -> Void = {}
    var baby: () -> Void = {}
    let pause: () -> Void
    @State private var ran = false
    var body: some View {
        Keys(
            press: { k in
                if k == .pause { pause() }
                if k == .go { go() }
                if k == .baby { baby() }
            },
            held: { k in
                let x: CGFloat = (k.contains(.right) ? 1 : 0) - (k.contains(.left) ? 1 : 0)
                let y: CGFloat = (k.contains(.down) ? 1 : 0) - (k.contains(.up) ? 1 : 0)
                let l = max(1, hypot(x, y))
                world.stick = CGPoint(x: x / l, y: y / l)
                // only what the keys started, the keys stop
                if k.contains(.run) != ran {
                    ran.toggle()
                    world.dash = ran
                }
            }
        ).accessibilityHidden(true)
    }
}
