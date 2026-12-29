import SwiftUI

/// Everything in the little games is drawn here, with a pen-and-paper line round it.
enum Draw {
    static let ink = Ink.ink
    static func shape(_ c: GraphicsContext, _ p: Path, _ f: Color, _ w: CGFloat = 2.5) {
        c.fill(p, with: .color(f))
        c.stroke(p, with: .color(ink), style: StrokeStyle(lineWidth: w, lineCap: .round, lineJoin: .round))
    }
    static func oval(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> Path {
        Path(ellipseIn: CGRect(x: x - w / 2, y: y - h / 2, width: w, height: h))
    }
    static func box(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat, _ r: CGFloat = 6) -> Path {
        Path(roundedRect: CGRect(x: x - w / 2, y: y - h / 2, width: w, height: h), cornerRadius: r)
    }
    static func line(_ c: GraphicsContext, _ pts: [CGPoint], _ w: CGFloat = 2.5, _ col: Color = ink) {
        var p = Path()
        p.addLines(pts)
        c.stroke(p, with: .color(col), style: StrokeStyle(lineWidth: w, lineCap: .round, lineJoin: .round))
    }

    static func bottle(_ c: GraphicsContext, _ s: CGSize, tip: Double, want: Double, near: Bool, fill: Double) {
        var g = c
        g.translateBy(x: s.width * 0.73, y: s.height * 0.60 - (tip - 0.5) * s.height * 0.42)
        g.rotate(by: .degrees(-12))
        shape(g, box(18, 0, 116, 54, 14), .white.opacity(0.75))
        g.fill(box(18 + 52 * (1 - fill), 0, max(6, 104 * fill), 44, 10), with: .color(Color(hex: 0xfff6df)))
        for i in 0..<4 {
            line(g, [CGPoint(x: -14 + CGFloat(i) * 22, y: 24), CGPoint(x: -14 + CGFloat(i) * 22, y: 14)], 2, ink.opacity(0.5))
        }
        shape(g, box(-46, 0, 18, 58, 5), Ink.yellow)
        shape(g, oval(-64, 0, 24, 28), Color(hex: 0xf3ead8))
        shape(g, oval(-77, 0, 13, 13), Color(hex: 0xf3ead8))
        if near {
            for i in 0..<3 {
                c.fill(
                    oval(s.width * 0.47, s.height * 0.2 + CGFloat(i) * 13, 7, 7),
                    with: .color(Ink.red.opacity(0.8 - Double(i) * 0.2)))
            }
        }
    }
    static func kit(_ c: GraphicsContext, _ s: CGSize, _ k: Int) {
        let x = s.width / 2
        let y = s.height / 2
        func nappy(_ f: Color) {
            var p = Path()
            p.move(to: CGPoint(x: x - 22, y: y - 15))
            p.addLine(to: CGPoint(x: x + 22, y: y - 15))
            p.addLine(to: CGPoint(x: x + 22, y: y - 4))
            p.addQuadCurve(to: CGPoint(x: x + 8, y: y + 16), control: CGPoint(x: x + 9, y: y))
            p.addLine(to: CGPoint(x: x - 8, y: y + 16))
            p.addQuadCurve(to: CGPoint(x: x - 22, y: y - 4), control: CGPoint(x: x - 9, y: y))
            p.closeSubpath()
            shape(c, p, f)
        }
        switch k {
        case 0:
            nappy(Color(hex: 0xd9c08a))
            for i in 0..<3 {
                var q = Path()
                let a = x - 12 + CGFloat(i) * 12
                q.move(to: CGPoint(x: a, y: 5))
                q.addQuadCurve(to: CGPoint(x: a, y: 0), control: CGPoint(x: a + 5, y: 3))
                c.stroke(q, with: .color(Ink.green), lineWidth: 2)
            }
        case 1, 2:
            shape(c, box(x, y + 6, 40, 22, 5), Ink.sky)
            var p = Path()
            p.move(to: CGPoint(x: x - 11, y: y - 2))
            p.addQuadCurve(to: CGPoint(x: x + 9, y: y - 2), control: CGPoint(x: x - 8, y: y - 26))
            p.closeSubpath()
            shape(c, p, .white)
            if k == 2 { shape(c, oval(x + 17, y - 9, 13, 13), Ink.yellow, 2) }
        case 3:
            nappy(.white)
            c.fill(oval(x, y - 6, 8, 8), with: .color(Ink.pink))
        default:
            shape(c, box(x, y, 40, 30, 8), Ink.pink)
            for i in 0..<3 { shape(c, oval(x - 12 + CGFloat(i) * 12, y, 7, 7), .white, 1.8) }
        }
    }
    static func night(_ c: GraphicsContext, _ s: CGSize, swing: Double, glow: Double) {
        for i in 0..<18 {
            let x = CGFloat((i * 71) % 100) / 100 * s.width
            let y = CGFloat((i * 37) % 60) / 100 * s.height
            c.fill(oval(x, y, 3, 3), with: .color(.white.opacity(0.55)))
        }
        for q in [0.14, 0.86] {
            c.stroke(
                oval(s.width * q, s.height * 0.24, 54, 54), with: .color(.white.opacity(0.65)),
                style: StrokeStyle(lineWidth: 2.5, dash: [5, 5]))
        }
        let x = s.width * (0.5 + 0.36 * swing)
        let y = s.height * (0.24 + 0.05 * (1 - swing * swing))
        c.fill(oval(x, y, 44 + glow * 16, 44 + glow * 16), with: .color(Ink.yellow.opacity(0.25 + glow * 0.3)))
        c.fill(oval(x, y, 40, 40), with: .color(Ink.yellow))
        c.fill(oval(x + 9, y - 5, 33, 33), with: .color(Color(hex: 0x24405f)))
        var p = Path()
        p.addArc(
            center: CGPoint(x: s.width / 2, y: s.height * 0.60), radius: 84, startAngle: .degrees(22 + swing * 8),
            endAngle: .degrees(158 + swing * 8), clockwise: false)
        p.closeSubpath()
        shape(c, p, Ink.green)
    }
    static func toy(_ c: GraphicsContext, _ p: CGPoint, _ k: Int, spin: Double) {
        var g = c
        g.translateBy(x: p.x, y: p.y)
        g.rotate(by: .radians(spin))
        switch k {
        case 0:
            shape(g, oval(0, 0, 30, 30), .clear, 7)
            g.stroke(oval(0, 0, 30, 30), with: .color(Ink.red), lineWidth: 4)
            shape(g, oval(0, -16, 14, 14), Ink.yellow, 2)
        case 1:
            var q = Path()
            q.addLines([CGPoint(x: -20, y: -8), CGPoint(x: 20, y: 0), CGPoint(x: -20, y: 8)])
            q.closeSubpath()
            shape(g, q, Color(hex: 0xe8762c))
            line(g, [CGPoint(x: -20, y: 0), CGPoint(x: -31, y: -7)], 4, Ink.green)
            line(g, [CGPoint(x: -20, y: 0), CGPoint(x: -31, y: 6)], 4, Ink.green)
        case 2:
            shape(g, box(0, 0, 14, 34, 7), Color(hex: 0xc79a6b))
            shape(g, oval(0, -18, 22, 26), Color(hex: 0xc79a6b))
        default:
            shape(g, oval(0, 5, 28, 24), Color(hex: 0x9fb2c4))
            shape(g, oval(0, -11, 22, 20), Color(hex: 0x9fb2c4))
            shape(g, oval(-10, -20, 9, 9), Color(hex: 0x9fb2c4))
            shape(g, oval(10, -20, 9, 9), Color(hex: 0x9fb2c4))
            g.fill(oval(-4, -12, 3, 3), with: .color(ink))
            g.fill(oval(4, -12, 3, 3), with: .color(ink))
        }
    }
    static func hat(_ c: GraphicsContext, _ p: CGPoint, _ r: CGFloat, glow: Double) {
        var q = Path()
        q.move(to: CGPoint(x: p.x - r, y: p.y - 12))
        q.addQuadCurve(to: CGPoint(x: p.x + r, y: p.y - 12), control: CGPoint(x: p.x, y: p.y + 58 + glow * 8))
        q.closeSubpath()
        shape(c, q, Color(hex: 0x27406b), 3)
        shape(c, oval(p.x, p.y - 12, r * 2, 14), Color(hex: 0x16294a), 3)
        shape(c, oval(p.x, p.y + 27, 14, 14), Ink.yellow, 2)
    }
    static func view(_ c: GraphicsContext, _ s: CGSize) {
        c.fill(Path(CGRect(x: 0, y: s.height * 0.72, width: s.width, height: s.height)), with: .color(Color(hex: 0xb9c59a)))
        let x = s.width * 0.5
        let b = s.height * 0.74
        for (q, w, h) in [(0.12, 70.0, 74.0), (0.30, 54, 96), (0.72, 74, 84), (0.90, 60, 66)] {
            c.fill(Path(CGRect(x: s.width * q - w / 2, y: b - h, width: w, height: h)), with: .color(Color(hex: 0xd9b98d)))
            for i in 0..<6 {
                c.fill(
                    Path(
                        CGRect(
                            x: s.width * q - w / 2 + 10 + CGFloat(i % 3) * w / 3.4, y: b - h + 14 + CGFloat(i / 3) * 26, width: 9,
                            height: 14)), with: .color(Color(hex: 0x7b93a3)))
            }
        }
        shape(c, Path(CGRect(x: x - 17, y: b - 146, width: 34, height: 146)), Color(hex: 0xe5c98f), 2)
        shape(c, box(x, b - 138, 42, 42, 2), Color(hex: 0xe5c98f), 2)
        shape(c, oval(x, b - 138, 32, 32), .white, 2)
        line(c, [CGPoint(x: x, y: b - 138), CGPoint(x: x, y: b - 150)], 2)
        line(c, [CGPoint(x: x, y: b - 138), CGPoint(x: x + 8, y: b - 134)], 2)
        var r = Path()
        r.addLines([CGPoint(x: x - 21, y: b - 159), CGPoint(x: x, y: b - 194), CGPoint(x: x + 21, y: b - 159)])
        r.closeSubpath()
        shape(c, r, Color(hex: 0x6b7f56), 2)
    }
    static func frame(_ c: GraphicsContext, _ s: CGSize, glow: Double) {
        let r = CGRect(x: s.width * 0.22, y: 12, width: s.width * 0.56, height: s.height - 24)
        let L: CGFloat = 26
        for (x, y, a, b) in [
            (r.minX, r.minY, 1.0, 1.0), (r.maxX, r.minY, -1, 1), (r.minX, r.maxY, 1, -1), (r.maxX, r.maxY, -1, -1)
        ] { line(c, [CGPoint(x: x + L * a, y: y), CGPoint(x: x, y: y), CGPoint(x: x, y: y + L * b)], 5, .white) }
        if glow > 0 { c.fill(Path(CGRect(origin: .zero, size: s)), with: .color(.white.opacity(glow * 0.8))) }
    }
    static func pram(_ c: GraphicsContext, _ x: CGFloat, _ y: CGFloat, _ col: Color, _ k: CGFloat = 1) {
        var g = c
        g.translateBy(x: x, y: y)
        g.scaleBy(x: k, y: k)
        line(g, [CGPoint(x: -26, y: 14), CGPoint(x: 22, y: 34)], 4)
        line(g, [CGPoint(x: 26, y: 14), CGPoint(x: -22, y: 34)], 4)
        line(g, [CGPoint(x: -34, y: -4), CGPoint(x: -56, y: -24)], 5)
        var b = Path()
        b.move(to: CGPoint(x: -36, y: -8))
        b.addLine(to: CGPoint(x: 36, y: -8))
        b.addQuadCurve(to: CGPoint(x: -36, y: -8), control: CGPoint(x: 0, y: 56))
        b.closeSubpath()
        shape(g, b, col, 3)
        var h = Path()
        h.move(to: CGPoint(x: 4, y: -8))
        h.addArc(center: CGPoint(x: 4, y: -8), radius: 33, startAngle: .degrees(270), endAngle: .degrees(0), clockwise: false)
        h.closeSubpath()
        shape(g, h, col, 3)
        for w in [-22.0, 22] {
            shape(g, oval(w, 38, 26, 26), .white, 5)
            g.fill(oval(w, 38, 6, 6), with: .color(ink))
        }
    }
    static func steps(_ c: GraphicsContext, _ s: CGSize, n: Int, at: Double, pram col: Color) {
        let sw = s.width / 7
        let sh: CGFloat = 22
        let top: CGFloat = 106
        var p = Path()
        p.move(to: CGPoint(x: 0, y: top))
        for i in 0..<7 {
            p.addLine(to: CGPoint(x: sw * CGFloat(i + 1), y: top + sh * CGFloat(i)))
            p.addLine(to: CGPoint(x: sw * CGFloat(i + 1), y: top + sh * CGFloat(i + 1)))
        }
        p.addLine(to: CGPoint(x: s.width, y: s.height))
        p.addLine(to: CGPoint(x: 0, y: s.height))
        p.closeSubpath()
        shape(c, p, Color(hex: 0xc9b79a), 3)
        let k = min(5, n)
        pram(
            c, sw * (CGFloat(k) + 0.55) + sw * 0.8 * at,
            top + sh * CGFloat(k) - 44 + (at > 0.8 ? (at - 0.8) * 60 : -sin(at * .pi) * 3), col, 0.86)
        c.fill(box(s.width / 2, s.height - 24, s.width - 60, 20, 10), with: .color(Ink.paper))
        c.fill(box(30 + (s.width - 60) * 0.80, s.height - 24, (s.width - 60) * 0.17, 20, 8), with: .color(Color(hex: 0x7cc08a)))
        c.stroke(box(s.width / 2, s.height - 24, s.width - 60, 20, 10), with: .color(ink), lineWidth: 2.5)
        shape(c, oval(30 + (s.width - 60) * at, s.height - 24, 24, 24), Ink.red)
    }
    static func gust(_ c: GraphicsContext, _ s: CGSize, at: Double, pull: Double, t: Double) {
        for i in 0..<6 {
            let y = 22 + CGFloat(i) * 36
            let o = CGFloat((t * 190 + Double(i) * 83).truncatingRemainder(dividingBy: Double(s.width) + 90)) - 70
            var p = Path()
            p.move(to: CGPoint(x: o, y: y))
            p.addQuadCurve(to: CGPoint(x: o + 62, y: y), control: CGPoint(x: o + 30, y: y - 13))
            c.stroke(p, with: .color(.white.opacity(0.85)), style: StrokeStyle(lineWidth: 3.5, lineCap: .round))
        }
        c.fill(box(s.width / 2, s.height * 0.5, s.width * 0.48, s.height * 0.78, 14), with: .color(.white.opacity(0.35)))
        c.stroke(
            box(s.width / 2, s.height * 0.5, s.width * 0.48, s.height * 0.78, 14), with: .color(ink.opacity(0.6)),
            style: StrokeStyle(lineWidth: 2.5, dash: [7, 6]))
        let x = s.width * at
        let y = s.height * 0.46 + sin(t * 9) * 4
        let hand = CGPoint(x: s.width * (0.5 + (pull - 0.5) * 0.6), y: s.height * 0.92)
        line(c, [CGPoint(x: x, y: y + 20), hand], 6, Color(hex: 0x7a5a3a))
        var u = Path()
        u.addArc(center: CGPoint(x: x, y: y + 14), radius: 58, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false)
        u.closeSubpath()
        shape(c, u, Ink.red, 3)
        for q in [-0.33, 0.33] {
            var r = Path()
            r.move(to: CGPoint(x: x, y: y - 44))
            r.addQuadCurve(to: CGPoint(x: x + 58 * q, y: y + 14), control: CGPoint(x: x + 66 * q, y: y - 24))
            c.stroke(r, with: .color(ink), lineWidth: 2.5)
        }
        line(c, [CGPoint(x: x, y: y - 44), CGPoint(x: x, y: y - 54)], 4)
        shape(c, oval(hand.x, hand.y, 36, 30), Color(hex: 0x4d5a4e), 3)  // a mitten
    }
    static func pavement(
        _ c: GraphicsContext, _ s: CGSize, _ things: [Play.Thing], lane: Int, t: Double, glow: Double, pram col: Color
    ) {
        let off = CGFloat((t * 150).truncatingRemainder(dividingBy: 54))
        for i in -1..<8 {
            line(
                c, [CGPoint(x: 0, y: CGFloat(i) * 54 + off), CGPoint(x: s.width, y: CGFloat(i) * 54 + off)], 1.5,
                ink.opacity(0.18))
        }
        for q in [0.35, 0.65] {
            line(c, [CGPoint(x: s.width * q, y: 0), CGPoint(x: s.width * q, y: s.height)], 1.5, ink.opacity(0.18))
        }
        for o in things {
            let x = s.width * (0.2 + 0.3 * o.x)
            let y = o.y * s.height
            switch o.kind {
            case 0:
                c.fill(oval(x, y, 74, 34), with: .color(Color(hex: 0x7fb2cc)))
                c.stroke(oval(x - 6, y - 2, 40, 14), with: .color(.white.opacity(0.7)), lineWidth: 2)
            case 1:
                var p = Path()
                p.addLines([
                    CGPoint(x: x - 19, y: y + 18), CGPoint(x: x - 4, y: y - 26), CGPoint(x: x + 4, y: y - 26),
                    CGPoint(x: x + 19, y: y + 18)
                ])
                p.closeSubpath()
                shape(c, p, Color(hex: 0xe8762c))
                line(c, [CGPoint(x: x - 11, y: y), CGPoint(x: x + 11, y: y)], 7, .white)
            default:
                shape(c, oval(x, y, 44, 26), Color(hex: 0x8d97a3))
                shape(c, oval(x + 19, y - 13, 18, 17), Color(hex: 0x5f7d78))
                c.fill(oval(x + 21, y - 14, 3.5, 3.5), with: .color(ink))
                line(c, [CGPoint(x: x + 28, y: y - 12), CGPoint(x: x + 35, y: y - 10)], 4, Ink.yellow)
            }
        }
        let x = s.width * (0.2 + 0.3 * Double(lane)) + (glow > 0 ? sin(glow * 30) * 5 : 0)
        let y = s.height * 0.80
        for d in [-28.0, 28] {
            shape(c, box(x + d, y + 26, 11, 24, 4), ink, 1)
            shape(c, box(x + d * 0.8, y - 34, 8, 16, 3), ink, 1)
        }
        shape(c, box(x, y - 4, 54, 74, 25), col, 3)
        shape(c, box(x, y - 6, 40, 54, 19), Ink.paper, 2)
    }
}
