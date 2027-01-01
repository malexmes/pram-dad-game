import SwiftUI

/// Put a thumb down anywhere in the lower half. Push to walk, lean to turn, pull back to reverse.
struct Stick: View {
    let world: any Steered
    private let reach: CGFloat = 56
    @State private var from: CGPoint? = nil
    @State private var now = CGPoint.zero
    @GestureState private var down = false  // iOS always puts this back, even when a phone call takes the thumb away
    var body: some View {
        ZStack {
            Color.clear.contentShape(Rectangle())
            if let f = from {
                Circle().fill(Ink.paper.opacity(0.35)).overlay(Circle().stroke(Ink.paper, lineWidth: 3)).frame(
                    width: 122, height: 122
                ).position(f)
                Circle().fill(Ink.yellow).overlay(Circle().stroke(Ink.ink, lineWidth: 3)).frame(width: 58, height: 58).position(
                    x: f.x + now.x, y: f.y + now.y)
            } else if !world.stirred {
                Tip().allowsHitTesting(false)
            }
        }
        .gesture(DragGesture(minimumDistance: 0).updating($down) { _, s, _ in s = true }.onChanged { push($0) })
        .onChange(of: down) { _, on in if !on { release() } }
        .onDisappear { release() }
        .accessibilityElement().accessibilityLabel("Push the pram").accessibilityHint(
            "Touch and drag. Up walks, left and right turn, down goes backwards")
    }
    /// The ring follows a thumb that goes past its edge, so changing direction never means starting again.
    private func push(_ v: DragGesture.Value) {
        var f = from ?? v.startLocation
        var d = CGPoint(x: v.location.x - f.x, y: v.location.y - f.y)
        let l = hypot(d.x, d.y)
        if l > reach {
            let k = reach / l
            d = CGPoint(x: d.x * k, y: d.y * k)
            f = CGPoint(x: v.location.x - d.x, y: v.location.y - d.y)
        }
        (from, now) = (f, d)
        world.stick = CGPoint(x: d.x / reach, y: d.y / reach)
    }
    private func release() {
        from = nil
        world.stick = .zero
    }
}

/// Shown until the first step.
private struct Tip: View {
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: "arrow.up").font(.system(size: 20, weight: .bold))
            HStack(spacing: 16) {
                Image(systemName: "arrow.turn.up.left").font(.system(size: 20, weight: .bold))
                Circle().fill(Ink.yellow).overlay(Circle().stroke(Ink.ink, lineWidth: 3)).frame(width: 52, height: 52)
                Image(systemName: "arrow.turn.up.right").font(.system(size: 20, weight: .bold))
            }
            Image(systemName: "arrow.down").font(.system(size: 20, weight: .bold))
            Text(
                Key.desk
                    ? "Arrow keys to walk. Shift to hurry. Or drag with the mouse."
                    : "Thumb anywhere. Up to walk, back to reverse."
            ).font(.text(16, bold: true)).multilineTextAlignment(.center)
        }.foregroundStyle(Ink.ink).padding(14).background(RoundedRectangle(cornerRadius: 18).fill(Ink.paper.opacity(0.9))).frame(
            maxWidth: 210)
    }
}

/// Hold it to run, or tap it to keep running and tap again to stop.
struct RunButton: View {
    let world: any Steered, tiny: Bool
    @State private var on = false
    @State private var before = false
    @State private var since = Date.distantPast
    @GestureState private var down = false
    var body: some View {
        let lit = on || world.dash
        VStack(spacing: 3) {
            Image(systemName: tiny ? "figure.walk.motion" : "figure.run")
                .font(.system(size: 28, weight: .bold)).foregroundStyle(
                    lit ? .white : Ink.ink
                ).frame(
                    width: 74, height: 74
                ).background(Circle().fill(lit ? Ink.green : Ink.paper)).overlay(Circle().stroke(Ink.ink, lineWidth: 2.5))
                .scaleEffect(
                    down ? 0.93 : 1)
            TimelineView(.periodic(from: .now, by: 0.4)) { _ in
                Text(tiny || world.walkOnly ? "Quick" : "Run").font(.text(14, bold: true)).padding(.horizontal, 9).padding(
                    .vertical, 2
                )
                .background(Capsule().fill(Ink.paper))
            }
        }.contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0).updating($down) { _, s, _ in s = true })
            .onChange(of: down) { _, d in
                if d {
                    (before, since) = (on, Date())
                    set(true)
                } else {
                    set(Date().timeIntervalSince(since) < 0.3 ? !before : false)
                }
            }
            .onDisappear { set(false) }
            .accessibilityElement().accessibilityLabel(tiny ? "Walk quickly" : "Run").accessibilityAddTraits(.isButton)
            .accessibilityAction { set(!on) }
    }
    private func set(_ v: Bool) {
        on = v
        world.dash = v
    }
}
