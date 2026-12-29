import SwiftUI

struct Homes: View {
    @EnvironmentObject var g: Director
    var body: some View {
        Page(title: "Where do you live?", note: "All real stops, north to south. Change it any time.", back: { g.go(.title) }) {
            Card {
                VStack(spacing: 0) {
                    ForEach(Array(Railway.homes.enumerated()), id: \.element.id) { i, s in
                        let on = g.me.home == s.name
                        Button {
                            g.me.home = s.name
                            g.tap()
                            g.save()
                        } label: {
                            HStack(spacing: 14) {
                                ZStack {
                                    Rectangle().fill(Ink.red).frame(width: 6).padding(.top, i == 0 ? 30 : 0).padding(
                                        .bottom, i == 8 ? 30 : 0)
                                    Circle().fill(on ? Ink.red : Ink.paper).frame(width: 22, height: 22).overlay(
                                        Circle().stroke(Ink.ink, lineWidth: 3))
                                }.frame(width: 26)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(s.name).font(.text(18, bold: true))
                                    Text(s.quip).font(.text(14)).foregroundStyle(Ink.grey).fixedSize(
                                        horizontal: false, vertical: true)
                                }.multilineTextAlignment(.leading)
                                Spacer(minLength: 0)
                                if on { Text("home").font(.biro(18)).foregroundStyle(Ink.biro) }
                            }.frame(minHeight: 64).contentShape(Rectangle())
                        }.buttonStyle(.plain).accessibilityAddTraits(on ? .isSelected : [])
                    }
                }.padding(.top, 8)
            }
            Text("Journey times in the game are simulated. Pram Dad isn't connected with any railway company.").font(.text(13))
                .foregroundStyle(Ink.grey).multilineTextAlignment(.center)
        } foot: {
            Button("This is home") { g.go(.dress) }.buttonStyle(BigButton()).disabled(g.me.home == nil).opacity(
                g.me.home == nil ? 0.45 : 1)
        }
    }
}

struct Swatches: View {
    let label: String, colours: [Int]
    @Binding var pick: Int
    var body: some View {
        HStack {
            Text(label).font(.text(16, bold: true)).frame(width: 56, alignment: .leading)
            ForEach(colours.indices, id: \.self) { i in
                Button {
                    pick = i
                    Buzz.tap()
                } label: {
                    Circle().fill(Color(hex: colours[i])).frame(width: 32, height: 32).overlay(
                        Circle().stroke(Ink.ink, lineWidth: pick == i ? 4 : 1.5))
                }.buttonStyle(.plain).frame(maxWidth: .infinity, minHeight: 44).accessibilityLabel("\(label) \(i + 1)")
                    .accessibilityAddTraits(pick == i ? .isSelected : [])
            }
        }
    }
}

struct Dress: View {
    @EnvironmentObject var g: Director
    var body: some View {
        Page(
            title: "Who's going out?", note: "Take your time. She's not dressed yet.",
            back: { g.go(g.me.best.isEmpty ? .homes : .settings) }
        ) {
            Set3D { Stage(.home, look: g.me.look, episode: 1) }.id("\(g.me.look)").frame(height: 290).clipShape(
                RoundedRectangle(cornerRadius: 18)
            ).overlay(RoundedRectangle(cornerRadius: 18).stroke(Ink.ink, lineWidth: 3)).accessibilityLabel(
                "Dad, the pram and the baby in the hall")
            Card(hole: false) {
                VStack(alignment: .leading, spacing: 8) {
                    faces("Dad", picked: g.me.look.dad, face: { DadFace(family: $0) }) { g.me.look.choose(dad: $0) }
                    faces("Baby", picked: g.me.look.baby, face: { BabyFace(mood: .happy, look: baby($0)) }) {
                        g.me.look.choose(baby: $0)
                    }
                }
            }
            Card {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Name").font(.text(16, bold: true)).frame(width: 92, alignment: .leading)
                        TextField(
                            "Name",
                            text: Binding(get: { g.me.look.babyName }, set: { g.me.look.babyName = String($0.prefix(12)) })
                        ).font(.biro(24)).foregroundStyle(Ink.biro).autocorrectionDisabled().submitLabel(.done)
                    }
                    Swatches(label: "Hat", colours: [Family.at(g.me.look.baby).hat] + Palette.hats, pick: $g.me.look.hat)
                    Swatches(label: "Pram", colours: [Family.at(g.me.look.dad).pram] + Palette.prams, pick: $g.me.look.pram)
                    Swatches(label: "Gilet", colours: [Family.at(g.me.look.dad).gilet] + Palette.gilets, pick: $g.me.look.gilet)
                    Picker("The baby faces", selection: $g.me.look.ahead) {
                        Text("Facing Dad").tag(false)
                        Text("Facing London").tag(true)
                    }.pickerStyle(.segmented)
                }.padding(.top, 10)
            }
        } foot: {
            Button("Out we go") {
                if g.me.look.babyName.trimmingCharacters(in: .whitespaces).isEmpty { g.me.look.babyName = "Bea" }
                g.save()
                g.go(.episodes)
            }.buttonStyle(BigButton())
        }
    }
    private func baby(_ i: Int) -> Look {
        var l = Look()
        l.baby = i
        return l
    }
    /// Six portraits in a row. The picture is the choice; there are no labels to put anybody in.
    private func faces<F: View>(_ who: String, picked: Int, face: @escaping (Int) -> F, choose: @escaping (Int) -> Void)
        -> some View
    {
        VStack(alignment: .leading, spacing: 4) {
            Text(who).font(.text(16, bold: true))
            HStack(spacing: 6) {
                ForEach(0..<6, id: \.self) { i in
                    Button {
                        choose(i)
                        Buzz.tap()
                    } label: {
                        face(i).overlay(
                            Circle().stroke(picked == i ? Ink.red : Ink.ink.opacity(0.35), lineWidth: picked == i ? 4 : 1.5))
                    }.buttonStyle(.plain).frame(maxWidth: .infinity, minHeight: 48).accessibilityElement(children: .ignore)
                        .accessibilityLabel("\(who), portrait \(i + 1) of 6").accessibilityAddTraits(
                            picked == i ? [.isButton, .isSelected] : .isButton)
                }
            }
        }
    }
}
