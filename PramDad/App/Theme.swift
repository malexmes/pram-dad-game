import SwiftUI

/// Everything looks like Dad's laminated plan: bold print, biro notes, the odd coffee ring.
enum Ink {
    static let ink = Color(hex: 0x1b2430), paper = Color(hex: 0xfffdf7), yellow = Color(hex: 0xffc931),
        red = Color(hex: 0xd63d2f), green = Color(hex: 0x1f5f58), sky = Color(hex: 0x6fb7cf), biro = Color(hex: 0x2447a8),
        sand = Color(hex: 0xf3e7cf), grey = Color(hex: 0x5c6672), pink = Color(hex: 0xf3a7a0)
}
extension Color {
    init(hex h: Int) {
        self.init(.sRGB, red: Double(h >> 16 & 255) / 255, green: Double(h >> 8 & 255) / 255, blue: Double(h & 255) / 255)
    }
}
extension Font {
    static func loud(_ s: CGFloat) -> Font { .custom("BowlbyOne-Regular", size: s, relativeTo: .title) }
    static func biro(_ s: CGFloat) -> Font { .custom("PatrickHand-Regular", size: s, relativeTo: .body) }
    static func text(_ s: CGFloat, bold: Bool = false) -> Font {
        .custom(bold ? "CabinCondensed-Bold" : "CabinCondensed-Medium", size: s, relativeTo: .body)
    }
}

struct BigButton: ButtonStyle {
    var fill = Ink.red, ink = Color.white, wide = true
    func makeBody(configuration c: Configuration) -> some View {
        c.label.font(.text(20, bold: true)).foregroundStyle(ink).multilineTextAlignment(.center).padding(.horizontal, 20).padding(
            .vertical, 15
        ).frame(maxWidth: wide ? .infinity : nil, minHeight: 54)
            .background(RoundedRectangle(cornerRadius: 16).fill(fill)).background(
                RoundedRectangle(cornerRadius: 16).fill(Ink.ink).offset(y: c.isPressed ? 1 : 5)
            ).offset(y: c.isPressed ? 4 : 0).animation(.easeOut(duration: 0.08), value: c.isPressed)
    }
}
struct Round: ButtonStyle {
    var fill = Ink.paper
    func makeBody(configuration c: Configuration) -> some View {
        c.label.foregroundStyle(Ink.ink).frame(width: 52, height: 52).background(Circle().fill(fill)).overlay(
            Circle().stroke(Ink.ink, lineWidth: 2.5)
        ).scaleEffect(c.isPressed ? 0.92 : 1)
    }
}

/// A laminated card: square-cut paper inside a shiny plastic edge, with a hole punched in the top.
struct Card<C: View>: View {
    var tilt: Double = 0, hole = true
    @ViewBuilder var content: C
    var body: some View {
        content.padding(20).frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: 10).fill(Ink.paper)).padding(7)
            .background(
                RoundedRectangle(cornerRadius: 18).fill(.white.opacity(0.55)).overlay(
                    RoundedRectangle(cornerRadius: 18).stroke(.white.opacity(0.9), lineWidth: 1.5)
                ).shadow(color: Ink.ink.opacity(0.28), radius: 12, y: 7)
            )
            .overlay(alignment: .top) {
                if hole { Capsule().fill(Ink.ink.opacity(0.75)).frame(width: 40, height: 9).offset(y: 14) }
            }.rotationEffect(.degrees(tilt))
    }
}
struct CoffeeRing: View {
    var body: some View {
        ZStack {
            Circle().trim(from: 0.04, to: 0.86).stroke(
                Color(hex: 0x9b6a3f).opacity(0.30), style: StrokeStyle(lineWidth: 7, lineCap: .round))
            Circle().trim(from: 0.30, to: 0.55).stroke(
                Color(hex: 0x7a4b2c).opacity(0.25), style: StrokeStyle(lineWidth: 11, lineCap: .round))
        }.frame(width: 92, height: 92).allowsHitTesting(false).accessibilityHidden(true)
    }
}
struct Bar: View {
    let value: Double, tint: Color
    var height: CGFloat = 12
    var body: some View {
        GeometryReader { g in
            ZStack(alignment: .leading) {
                Capsule().fill(Ink.ink.opacity(0.14))
                Capsule().fill(tint).frame(width: max(height, g.size.width * min(1, max(0, value))))
            }
        }.frame(height: height)
    }
}

extension Day { var mood: BabyMood { asleep ? .asleep : crying ? .crying : fuss > 55 ? .sad : fuss < 26 ? .happy : .calm } }

/// One tap for silence, and one tap to have it all back. Settings can still turn off only the music.
struct SoundButton: View {
    @EnvironmentObject var g: Director
    var body: some View {
        let on = g.me.settings.sound || g.me.settings.music
        Button {
            (g.me.settings.sound, g.me.settings.music) = (!on, !on)
            g.apply()
            g.save()
        } label: {
            Image(systemName: on ? "speaker.wave.2.fill" : "speaker.slash.fill").font(.system(size: 19))
        }.buttonStyle(Round()).accessibilityLabel(on ? "Turn sound off" : "Turn sound on")
    }
}
