import SwiftUI

struct Notebook: View {
    @EnvironmentObject var g: Director
    var body: some View {
        let p = g.me
        Page(title: "The notebook", note: "Proof that you two did all this. On that much sleep!", back: { g.go(.title) }) {
            Card {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                    stat("\(p.days)", "days out")
                    stat(String(format: "%.0f", p.walked), "km walked")
                    stat("\(p.changes)", "nappies")
                    stat("\(p.coffees)", "coffees")
                    stat(String(format: "%.0f", p.ridden), "km ridden")
                    stat("\(p.errands.count)/\(Story.errands.count)", "side missions")
                }.padding(.top, 10)
                if let n = p.nigel, n > 0 {
                    Text("Nearly Nigel has had \(n) \(n == 1 ? "go" : "goes") at your phone. He's got it 0 times.").font(
                        .biro(18)
                    )
                    .foregroundStyle(Ink.biro).fixedSize(horizontal: false, vertical: true)
                }
                if let n = p.raced, n > 0 {
                    Text("Races against walking frames: \(n). Won: 0. Doreen sends her love.").font(.biro(18)).foregroundStyle(
                        Ink.biro
                    ).fixedSize(horizontal: false, vertical: true)
                }
            }
            Card(tilt: 0.4, hole: false) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Badges").font(.loud(19))
                    ForEach(Badge.allCases) { b in
                        let on = p.badges.contains(b)
                        HStack(spacing: 12) {
                            Image(systemName: b.symbol).font(.system(size: 20)).frame(width: 40, height: 40).background(
                                Circle().fill(on ? Ink.yellow : Ink.ink.opacity(0.08)))
                            VStack(alignment: .leading) {
                                Text(b.title).font(.text(17, bold: true))
                                Text(b.how).font(.text(14)).foregroundStyle(Ink.grey)
                            }
                            Spacer()
                            if on { Image(systemName: "checkmark.seal.fill").foregroundStyle(Ink.green) }
                        }.opacity(on ? 1 : 0.6).accessibilityElement(children: .combine)
                    }
                }
            }
            Card(tilt: -0.4, hole: false) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("London, spotted").font(.loud(19))
                    Text("\(p.found.count) of \(Places.marks.count) landmarks spotted. Have a wander to find the rest.").font(
                        .biro(18)
                    )
                    .foregroundStyle(Ink.biro)
                    ForEach(Places.marks.indices, id: \.self) { i in
                        let on = p.found.contains(i)
                        HStack {
                            Image(systemName: on ? "checkmark" : "circle.dotted").foregroundStyle(on ? Ink.green : Ink.grey)
                                .frame(width: 22)
                            Text(Places.marks[i].name).font(.text(16, bold: on)).foregroundStyle(on ? Ink.ink : Ink.grey)
                        }
                    }
                }
            }
        } foot: {
            EmptyView()
        }
    }
    private func stat(_ a: String, _ b: String) -> some View {
        VStack(spacing: 0) {
            Text(a).font(.loud(27)).foregroundStyle(Ink.red)
            Text(b).font(.text(14)).foregroundStyle(Ink.grey)
        }
    }
}
