import SwiftUI

/// Everything looks like Dad's laminated plan: bold print, biro notes, the odd coffee ring.
enum Ink {
    static let ink = Color(hex: 0x1b2430), paper = Color(hex: 0xfffdf7), yellow = Color(hex: 0xffc931), red = Color(hex: 0xd63d2f), green = Color(hex: 0x1f5f58), sky = Color(hex: 0x6fb7cf), biro = Color(hex: 0x2447a8), sand = Color(hex: 0xf3e7cf), grey = Color(hex: 0x5c6672), pink = Color(hex: 0xf3a7a0)
}
extension Color { init(hex h: Int) { self.init(.sRGB, red: Double(h >> 16 & 255) / 255, green: Double(h >> 8 & 255) / 255, blue: Double(h & 255) / 255) } }
extension Font {
    static func loud(_ s: CGFloat) -> Font { .custom("BowlbyOne-Regular", size: s, relativeTo: .title) }
    static func biro(_ s: CGFloat) -> Font { .custom("PatrickHand-Regular", size: s, relativeTo: .body) }
    static func text(_ s: CGFloat, bold: Bool = false) -> Font { .custom(bold ? "CabinCondensed-Bold" : "CabinCondensed-Medium", size: s, relativeTo: .body) }
}

struct BigButton: ButtonStyle {
    var fill = Ink.red, ink = Color.white, wide = true
    func makeBody(configuration c: Configuration) -> some View {
        c.label.font(.text(20, bold: true)).foregroundStyle(ink).multilineTextAlignment(.center).padding(.horizontal, 20).padding(.vertical, 15).frame(maxWidth: wide ? .infinity : nil, minHeight: 54)
            .background(RoundedRectangle(cornerRadius: 16).fill(fill)).background(RoundedRectangle(cornerRadius: 16).fill(Ink.ink).offset(y: c.isPressed ? 1 : 5)).offset(y: c.isPressed ? 4 : 0).animation(.easeOut(duration: 0.08), value: c.isPressed)
    }
}
struct Round: ButtonStyle { var fill = Ink.paper; func makeBody(configuration c: Configuration) -> some View { c.label.foregroundStyle(Ink.ink).frame(width: 52, height: 52).background(Circle().fill(fill)).overlay(Circle().stroke(Ink.ink, lineWidth: 2.5)).scaleEffect(c.isPressed ? 0.92 : 1) } }

/// A laminated card: square-cut paper inside a shiny plastic edge, with a hole punched in the top.
struct Card<C: View>: View {
    var tilt: Double = 0, hole = true; @ViewBuilder var content: C
    var body: some View {
        content.padding(20).frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 10).fill(Ink.paper)).padding(7)
            .background(RoundedRectangle(cornerRadius: 18).fill(.white.opacity(0.55)).overlay(RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.9), lineWidth: 1.5)).shadow(color: Ink.ink.opacity(0.28), radius: 12, y: 7))
            .overlay(alignment: .top) { if hole { Capsule().fill(Ink.ink.opacity(0.75)).frame(width: 40, height: 9).offset(y: 14) } }.rotationEffect(.degrees(tilt))
    }
}
struct CoffeeRing: View { var body: some View { ZStack { Circle().trim(from: 0.04, to: 0.86).stroke(Color(hex: 0x9b6a3f).opacity(0.30), style: StrokeStyle(lineWidth: 7, lineCap: .round)); Circle().trim(from: 0.30, to: 0.55).stroke(Color(hex: 0x7a4b2c).opacity(0.25), style: StrokeStyle(lineWidth: 11, lineCap: .round)) }.frame(width: 92, height: 92).allowsHitTesting(false).accessibilityHidden(true) } }
struct Bar: View { let value: Double, tint: Color; var height: CGFloat = 12; var body: some View { GeometryReader { g in ZStack(alignment: .leading) { Capsule().fill(Ink.ink.opacity(0.14)); Capsule().fill(tint).frame(width: max(height, g.size.width * min(1, max(0, value)))) } }.frame(height: height) } }

/// The baby's face, drawn once and used everywhere.
struct BabyFace: View {
    var mood: BabyMood, look = Look()
    var body: some View {
        Canvas { c, s in
            let k = min(s.width, s.height) / 100, skin = Color(hex: Palette.skin[look.babySkin % 5]), hat = Color(hex: Palette.hats[look.hat % 5]), dark = Color(hex: 0x2a1e1a)
            func e(_ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> Path { Path(ellipseIn: CGRect(x: (x - w / 2) * k, y: (y - h / 2) * k, width: w * k, height: h * k)) }
            func line(_ p: Path, _ w: CGFloat, _ col: Color) { c.stroke(p, with: .color(col), style: StrokeStyle(lineWidth: w * k, lineCap: .round, lineJoin: .round)) }
            func arc(_ x: CGFloat, _ y: CGFloat, _ r: CGFloat, _ up: Bool) -> Path { var p = Path(); p.addArc(center: CGPoint(x: x * k, y: y * k), radius: r * k, startAngle: .degrees(up ? 200 : 20), endAngle: .degrees(up ? 340 : 160), clockwise: false); return p }
            c.fill(e(20, 18, 27, 27), with: .color(hat)); c.fill(e(20, 19, 14, 14), with: .color(Color(hex: 0xf7d9c4))); c.fill(e(82, 25, 26, 21), with: .color(hat)); c.fill(e(50, 40, 82, 66), with: .color(hat))
            c.fill(e(50, 60, 82, 70), with: .color(skin)); c.fill(e(20, 71, 26, 24), with: .color(skin)); c.fill(e(80, 71, 26, 24), with: .color(skin))
            var brim = Path(); brim.move(to: CGPoint(x: 11 * k, y: 45 * k)); brim.addQuadCurve(to: CGPoint(x: 89 * k, y: 45 * k), control: CGPoint(x: 50 * k, y: 25 * k)); line(brim, 13, hat); for i in 0..<9 { let x = 14 + CGFloat(i) * 9, y = 44 - 10.5 * sin(CGFloat(i) / 8 * .pi); var r = Path(); r.move(to: CGPoint(x: x * k, y: (y - 5) * k)); r.addLine(to: CGPoint(x: x * k, y: (y + 5) * k)); line(r, 1.2, .black.opacity(0.13)) }
            c.fill(e(21, 72, 17, 11), with: .color(Color(hex: 0xf08a80).opacity(0.6))); c.fill(e(79, 72, 17, 11), with: .color(Color(hex: 0xf08a80).opacity(0.6))); c.fill(e(50, 66, 6, 4), with: .color(.black.opacity(0.14)))
            for x in [CGFloat(34), 66] { switch mood {
                case .asleep: line(arc(x, 56, 6.5, false), 2.6, dark)
                case .crying: line(Path { p in let q: CGFloat = x < 50 ? 1 : -1; p.move(to: CGPoint(x: (x - 6 * q) * k, y: 55 * k)); p.addLine(to: CGPoint(x: (x + 5 * q) * k, y: 60 * k)); p.addLine(to: CGPoint(x: (x - 6 * q) * k, y: 63 * k)) }, 2.8, dark); c.fill(e(x + (x < 50 ? -7 : 7), 73, 7, 11), with: .color(Color(hex: 0x8fd3ee)))
                case .proud: line(arc(x, 62, 7, true), 2.8, dark)
                default: let big: CGFloat = mood == .amazed ? 1.2 : 1; c.fill(e(x, 59, 13 * big, 16 * big), with: .color(dark)); c.fill(e(x + 2.4, 55, 5, 6), with: .color(.white)); c.fill(e(x - 2.6, 63, 2.6, 3), with: .color(.white)) } }
            switch mood {
            case .happy, .proud: var m = Path(); m.move(to: CGPoint(x: 40 * k, y: 75 * k)); m.addQuadCurve(to: CGPoint(x: 60 * k, y: 75 * k), control: CGPoint(x: 50 * k, y: 93 * k)); m.closeSubpath(); c.fill(m, with: .color(Color(hex: 0x9b3a3d))); c.fill(Path(roundedRect: CGRect(x: 47 * k, y: 75 * k, width: 6 * k, height: 4 * k), cornerRadius: k), with: .color(.white))
            case .crying: c.fill(e(50, 81, 23, 19), with: .color(Color(hex: 0x8b2f35))); c.fill(e(50, 87, 13, 7), with: .color(Color(hex: 0xf09a94)))
            case .sad: line(arc(50, 86, 7, true), 2.8, dark)
            case .amazed: c.fill(e(50, 80, 10, 12), with: .color(Color(hex: 0x9b3a3d)))
            default: line(arc(50, 73, 6, false), 2.6, dark) }
        }.aspectRatio(1, contentMode: .fit).accessibilityLabel("The baby looks \(mood.rawValue)")
    }
}
extension Day { var mood: BabyMood { asleep ? .asleep : crying ? .crying : fuss > 55 ? .sad : fuss < 26 ? .happy : .calm } }
