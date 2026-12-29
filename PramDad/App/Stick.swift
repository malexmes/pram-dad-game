import SwiftUI

struct Stick: View {  // put a thumb down anywhere in the lower half
    let world: World
    @State private var from: CGPoint? = nil
    @State private var now = CGPoint.zero
    var body: some View {
        ZStack {
            Color.clear.contentShape(Rectangle())
            if let f = from {
                Circle().fill(Ink.paper.opacity(0.35)).overlay(Circle().stroke(Ink.paper, lineWidth: 3)).frame(
                    width: 122, height: 122
                ).position(f)
                Circle().fill(Ink.yellow).overlay(Circle().stroke(Ink.ink, lineWidth: 3)).frame(width: 58, height: 58).position(
                    x: f.x + now.x, y: f.y + now.y)
            }
        }
        .gesture(
            DragGesture(minimumDistance: 0).onChanged { v in
                let f = from ?? v.startLocation
                from = f
                var d = CGPoint(x: v.location.x - f.x, y: v.location.y - f.y)
                let l = hypot(d.x, d.y)
                if l > 56 {
                    d.x *= 56 / l
                    d.y *= 56 / l
                }
                now = d
                world.stick = CGPoint(x: d.x / 56, y: d.y / 56)
            }.onEnded { _ in
                from = nil
                world.stick = .zero
            }
        )
        .accessibilityElement().accessibilityLabel("Push the pram").accessibilityHint("Touch and drag to walk")
    }
}
