import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var g: Director
    @State private var sure = false
    var body: some View {
        Page(title: "Settings", back: { g.go(.title) }) {
            Card {
                VStack(spacing: 14) {
                    Toggle("Sound", isOn: $g.me.settings.sound)
                    Toggle("Music", isOn: $g.me.settings.music)
                    Toggle("Taps and rumbles", isOn: $g.me.settings.haptics)
                    Toggle("Dad's running commentary", isOn: $g.me.settings.captions)
                    Toggle(isOn: $g.me.settings.calmMotion) {
                        VStack(alignment: .leading) {
                            Text("Steadier camera")
                            Text("The view changes without swinging about.").font(.text(14)).foregroundStyle(Ink.grey)
                        }
                    }
                    Toggle(isOn: $g.me.settings.gentle) {
                        VStack(alignment: .leading) {
                            Text("Gentle mode")
                            Text("A calmer baby and a bit more time. We'd all like this setting.").font(.text(14))
                                .foregroundStyle(Ink.grey)
                        }
                    }
                }.font(.text(18, bold: true)).tint(Ink.green).padding(.top, 10)
            }.onChange(of: g.me.settings) {
                g.apply()
                g.save()
            }
            Button("Change Dad, baby or pram") { g.go(.dress) }.buttonStyle(BigButton(fill: Ink.paper, ink: Ink.ink))
            Button("Move house") { g.go(.homes) }.buttonStyle(BigButton(fill: Ink.paper, ink: Ink.ink))
            Button("Credits and licences") { g.go(.credits) }.buttonStyle(BigButton(fill: Ink.paper, ink: Ink.ink))
            if Account.offered {
                Button(Account.shared.member == nil ? "Sign in (only if you'd like to)" : "My account") {
                    g.go(.join)
                }
                .buttonStyle(BigButton(fill: Ink.green))
            }
            Card(hole: false) {
                Text(
                    Account.offered
                        ? "Privacy: no adverts, no tracking and no location. Everything stays on this device, unless you choose to sign in."
                        : "Privacy: everything stays on this device. No account, no adverts, no tracking and no location. Pram Dad never goes online."
                ).font(.text(16)).fixedSize(horizontal: false, vertical: true)
            }
            Button("Start all over again") { sure = true }.font(.text(16, bold: true)).foregroundStyle(Ink.red).frame(
                minHeight: 44
            ).confirmationDialog("Every medal, badge and landmark will go.", isPresented: $sure, titleVisibility: .visible) {
                Button("Start again", role: .destructive) {
                    g.me = Profile()
                    g.day = nil
                    g.save()
                    g.go(.title)
                }
            }
        } foot: {
            EmptyView()
        }
    }
}

struct Credits: View {
    @EnvironmentObject var g: Director
    private let list: [(String, String)] = [
        (
            "Made by",
            "Andrew Jude Rajanathan. Built with the help of AI coding tools. The words, the pram and the sounds are original."
        ),
        (
            "A work of fiction",
            "The people, trains, times and events are made up, and so is Teapot Green. Real places appear because the game is set in London. Pram Dad is not connected with, endorsed by or paid for by any transport body, railway company, business, charity or place shown."
        ),
        (
            "The map of London",
            "Streets, buildings, steps, lifts, stations, playgrounds and changing tables © OpenStreetMap contributors, Open Database Licence 1.0. openstreetmap.org/copyright. The shaped map files are offered under the same licence in the public code. Building outlines and heights include data from Overture Maps Foundation, under the same licence. Maps can be out of date, so please check before you set off."
        ),
        (
            "Building heights and trees",
            "Contains public sector information licensed under the Open Government Licence v3.0: Environment Agency and Greater London Authority."
        ),
        (
            "People and surfaces",
            "Bodies, hair and clothes began as MakeHuman community assets, CC0. Brick, stone, grass and cloth pictures are CC0. They ask for no credit. Thank you anyway."
        ),
        (
            "City models and map tools",
            "Adapted from Boris Bikes, © altantutar and Terminum Labs, MIT licence."
        ),
        (
            "Music",
            "\"On the road, looking at your feet\" by Monplaisir. \"Time for the walk of the day\", \"Together to play !\" and \"Sleepy time, good night !\" by Komiku. All given to the world under CC0. Thank you, Rrrrrose. loyaltyfreakmusic.com"
        ),
        ("Lettering", "Bowlby One, Cabin Condensed and Patrick Hand, SIL Open Font Licence 1.1."),
        (
            "Not advice",
            "This is a gentle joke with a map. For real help with a real baby, ask your health visitor, or see the NHS website."
        ),
        (
            "MIT licence",
            "Permission is hereby granted, free of charge, to any person obtaining a copy of this software and associated documentation files (the \"Software\"), to deal in the Software without restriction, including without limitation the rights to use, copy, modify, merge, publish, distribute, sublicense, and/or sell copies of the Software, and to permit persons to whom the Software is furnished to do so, subject to the following conditions: The above copyright notice and this permission notice shall be included in all copies or substantial portions of the Software. THE SOFTWARE IS PROVIDED \"AS IS\", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE."
        )
    ]
    var body: some View {
        Page(title: "Credits", back: { g.go(.settings) }) {
            ForEach(list, id: \.0) { q in
                Card(hole: false) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(q.0).font(.loud(17))
                        Text(q.1).font(.text(16)).fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        } foot: {
            EmptyView()
        }
    }
}
