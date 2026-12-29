import SwiftUI

struct Title: View {
    @EnvironmentObject var g: Director
    /// The first picture is up before the park is built, so the app opens at once even on a slow phone.
    @State private var open = false
    var body: some View {
        ZStack {
            Ink.yellow.ignoresSafeArea()
            if open {
                Set3D { Stage(.cover, look: g.me.look, episode: 3) }.ignoresSafeArea().accessibilityHidden(true)
            }
            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    SoundButton()
                }.padding(.horizontal, 18).frame(height: 0, alignment: .top).padding(.top, 6)
                VStack(spacing: -14) {
                    ForEach(["PRAM", "DAD"], id: \.self) { w in
                        ZStack {
                            Text(w).foregroundStyle(Ink.ink).offset(x: 4, y: 5)
                            Text(w).foregroundStyle(w == "DAD" ? Ink.red : Ink.paper)
                        }.font(.loud(70))
                    }
                }.rotationEffect(.degrees(-3)).padding(.top, 14).accessibilityElement().accessibilityLabel("Pram Dad")
                Text("London is hard enough.\nTry doing it with a baby.").font(.biro(23)).foregroundStyle(Ink.paper)
                    .shadow(color: Ink.ink, radius: 3, y: 1).shadow(color: Ink.ink.opacity(0.6), radius: 9)
                    .multilineTextAlignment(.center).padding(.top, 2)
                Spacer()
                VStack(spacing: 14) {
                    if g.me.today != nil { Button("Carry on") { g.resume() }.buttonStyle(BigButton()) }
                    Button(g.me.home == nil ? "Let's go out" : "Days out") { g.go(g.me.home == nil ? .homes : .episodes) }
                        .buttonStyle(BigButton(fill: g.me.today == nil ? Ink.red : Ink.green))
                    Button("All at Once") { g.go(.rush) }.buttonStyle(BigButton(fill: Ink.yellow, ink: Ink.ink))
                    HStack(spacing: 12) {
                        Button("Wander London") { g.go(.pick) }.buttonStyle(BigButton(fill: Ink.paper, ink: Ink.ink))
                        Button {
                            g.go(.notebook)
                        } label: {
                            Image(systemName: "book.closed.fill").font(.system(size: 20))
                        }.buttonStyle(Round()).accessibilityLabel("Notebook")
                        Button {
                            g.go(.settings)
                        } label: {
                            Image(systemName: "gearshape.fill").font(.system(size: 20))
                        }.buttonStyle(Round()).accessibilityLabel("Settings")
                    }
                }.padding(.horizontal, 24).padding(.bottom, 18)
            }
        }.onAppear { Sound.shared.tune("street") }.task {
            try? await Task.sleep(for: .milliseconds(120))
            open = true
        }
    }
}
