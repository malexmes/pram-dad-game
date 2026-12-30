import SwiftUI

/// Days with no bath time: a short errand somewhere good, or just a wander.
struct Pick: View {
    @EnvironmentObject var g: Director
    private var places: [Stop] { Story.episodes.flatMap(\.stops) }

    var body: some View {
        Page(title: "Wander London", note: "No plan and no bath time. He's brought a plan anyway.", back: { g.go(.title) }) {
            heading("Side missions", "\(g.me.errands.count) of \(Story.errands.count) stamped")
            ForEach(Story.errands, id: \.id) { s in
                Button {
                    g.run(s)
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: g.me.errands.contains(s.id) ? "checkmark.seal.fill" : "seal").font(.system(size: 26))
                            .foregroundStyle(g.me.errands.contains(s.id) ? Ink.green : Ink.red)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(name(s)).font(.text(18, bold: true))
                            Text(s.job).font(.text(15)).foregroundStyle(Ink.grey)
                        }.multilineTextAlignment(.leading)
                        Spacer(minLength: 0)
                    }.padding(14).frame(maxWidth: .infinity, minHeight: 64).background(
                        RoundedRectangle(cornerRadius: 14).fill(Ink.paper)
                    )
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Ink.ink, lineWidth: 1.5))
                }.buttonStyle(.plain)
            }
            heading("A made-up playground", "Not on any map")
            Button {
                g.enterGreen()
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "figure.and.child.holdinghands").font(.system(size: 26)).foregroundStyle(Ink.green)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("Teapot Green").font(.text(18, bold: true))
                        Text("Let her run about. Stay close. The gate's shut").font(.text(15)).foregroundStyle(Ink.grey)
                    }.multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                }.padding(14).frame(maxWidth: .infinity, minHeight: 64).background(
                    RoundedRectangle(cornerRadius: 14).fill(Ink.yellow)
                ).overlay(RoundedRectangle(cornerRadius: 14).stroke(Ink.ink, lineWidth: 1.5))
            }.buttonStyle(.plain)
            heading("Just wander", "Pick anywhere and go")
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())], spacing: 12) {
                ForEach(places, id: \.id) { s in
                    Button {
                        if let p = Places.all.stops[s.id] { g.roam(Spot(p.sx, p.sz), face: Spot(p.x, p.z)) }
                    } label: {
                        Text(name(s)).font(.text(17, bold: true)).multilineTextAlignment(.leading).padding(14).frame(
                            maxWidth: .infinity, minHeight: 64, alignment: .leading
                        ).background(RoundedRectangle(cornerRadius: 14).fill(Ink.paper)).overlay(
                            RoundedRectangle(cornerRadius: 14).stroke(Ink.ink, lineWidth: 1.5))
                    }.buttonStyle(.plain)
                }
            }
        } foot: {
            EmptyView()
        }
    }
    private func name(_ s: Stop) -> String { s.name.prefix(1).uppercased() + s.name.dropFirst() }
    private func heading(_ a: String, _ b: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(a).font(.loud(20))
            Spacer()
            Text(b).font(.biro(18)).foregroundStyle(Ink.biro)
        }.padding(.top, 8)
    }
}
