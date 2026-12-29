import SwiftUI

/// Dad's map. The streets are real; his pen line is an artist's impression.
struct MapView: View {
    let a: Spot, b: Spot
    var way: Way?, progress: Double?, look = Look(), stops: [(Spot, String)] = []
    static let image = Bundle.main.url(forResource: "planning-map", withExtension: "jpg").flatMap {
        UIImage(contentsOfFile: $0.path)
    }
    static func bend(_ w: Way) -> Double {
        [.fastest: 0.03, .stepFree: 0.16, .smooth: -0.24, .facilities: 0.28, .bus: -0.10, .under: 0.0][w] ?? 0
    }
    static func curve(_ a: Spot, _ b: Spot, _ w: Way, _ t: Double) -> Spot {
        let k = bend(w)
        let wob = w.walks ? sin(t * 17) * 0.018 + sin(t * 7) * 0.02 : 0
        let s = 4 * t * (1 - t) * k + wob * sin(t * .pi)
        return Spot(a.x + (b.x - a.x) * t - (b.z - a.z) * s, a.z + (b.z - a.z) * t + (b.x - a.x) * s)
    }
    var body: some View {
        Canvas { c, s in
            let span = max(abs(b.x - a.x) * 1.7 / s.width, abs(b.z - a.z) * 1.9 / s.height, 4.2)
            let k = 1 / span
            var cx = (a.x + b.x) / 2
            var cz = (a.z + b.z) / 2
            let hw = s.width / 2 * span
            let hh = s.height / 2 * span
            cx = min(4352 - hw, max(-4352 + hw, cx))
            cz = min(3328 - hh, max(-7424 + hh, cz))
            func q(_ p: Spot) -> CGPoint { CGPoint(x: (p.x - cx) * k + s.width / 2, y: (p.z - cz) * k + s.height / 2) }
            if let i = MapView.image {
                let o = q(Spot(-4352, -7424))
                c.draw(
                    Image(uiImage: i),
                    in: CGRect(x: o.x, y: o.y, width: i.size.width * i.scale * 4 * k, height: i.size.height * i.scale * 4 * k))
            }
            for w in Way.allCases where way == nil || way == w {
                var p = Path()
                for i in 0...60 {
                    let u = q(MapView.curve(a, b, w, Double(i) / 60))
                    i == 0 ? p.move(to: u) : p.addLine(to: u)
                }
                let on = way == w
                c.stroke(
                    p, with: .color(.white.opacity(on ? 0.9 : 0.6)), style: StrokeStyle(lineWidth: on ? 10 : 5, lineCap: .round))
                c.stroke(
                    p, with: .color((w == .bus ? Ink.green : w == .under ? Ink.ink : Ink.biro).opacity(on ? 1 : 0.55)),
                    style: StrokeStyle(lineWidth: on ? 5 : 2.5, lineCap: .round, dash: w.walks ? [] : [9, 8]))
            }
            for (p, n) in [(a, "You"), (b, "There")] {
                let u = q(p)
                Draw.shape(c, Draw.oval(u.x, u.y, 20, 20), n == "You" ? Ink.yellow : Ink.red, 3)
                let t = c.resolve(Text(n).font(.biro(19)).foregroundColor(Ink.ink))
                let z = t.measure(in: s)
                c.fill(
                    Path(roundedRect: CGRect(x: u.x + 11, y: u.y - 27, width: z.width + 10, height: z.height), cornerRadius: 5),
                    with: .color(Ink.paper.opacity(0.92)))
                c.draw(t, at: CGPoint(x: u.x + 16, y: u.y - 27), anchor: .topLeading)
            }
            if let progress, let way {
                let u = q(MapView.curve(a, b, way, progress))
                let n = q(MapView.curve(a, b, way, min(1, progress + 0.02)))
                if way.walks {
                    var g = c
                    g.translateBy(x: u.x, y: u.y - 26 - abs(sin(progress * 90)) * 3)
                    if n.x < u.x { g.scaleBy(x: -1, y: 1) }
                    Draw.pram(g, 0, 0, Color(hex: Palette.pram(look)), 0.72)
                } else {
                    Draw.shape(c, Draw.box(u.x, u.y - 16, 46, 34, 7), way == .bus ? Ink.green : Ink.paper, 3)
                    for i in 0..<3 {
                        c.fill(Draw.box(u.x - 13 + CGFloat(i) * 13, u.y - 20, 9, 10, 2), with: .color(Color(hex: 0xbfe0ee)))
                    }
                }
            }
        }.accessibilityLabel("A map of the streets between here and the next stop")
    }
}
