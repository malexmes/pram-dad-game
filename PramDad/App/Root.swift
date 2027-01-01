import SwiftUI

struct Root: View {
    @EnvironmentObject var g: Director
    var body: some View {
        ZStack {
            switch g.screen {
            case .title: Title()
            case .homes: Homes()
            case .dress: Dress()
            case .episodes: Episodes()
            case .brief(let n): Brief(e: Story.episode(n))
            case .bag: Bag()
            case .board: Board()
            case .platform(let h): Platform(home: h)
            case .train(let h): Train(home: h).id(h)
            case .plan(let n): Plan(n: n).id(n)
            case .stride(let n): Stride(n: n).id(n)
            case .street, .wander: StreetView()
            case .extra: Extra()
            case .result: Results()
            case .notebook: Notebook()
            case .settings: SettingsView()
            case .join: Join()
            case .credits: Credits()
            case .pick: Pick()
            case .rush: RushIntro()
            case .act: if let p = g.play { ActScreen(p: p).id(ObjectIdentifier(p)) }
            case .green: if let p = g.green { GreenScreen(p: p) }
            }
            // something has gone wrong in the street, which is waiting underneath
            if case .street = g.screen, let p = g.play { ActScreen(p: p).id(ObjectIdentifier(p)) }
            SheetView()
        }.background(Ink.sand.ignoresSafeArea()).foregroundStyle(Ink.ink).dynamicTypeSize(...DynamicTypeSize.xLarge)
    }
}

/// A page with a title, scrolling paper and a button at the bottom.
struct Page<C: View, F: View>: View {
    let title: String
    var note = "", back: (() -> Void)?
    @ViewBuilder var content: C
    @ViewBuilder var foot: F
    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                if let back {
                    Button(action: back) { Image(systemName: "chevron.left").font(.system(size: 20, weight: .black)) }
                        .buttonStyle(Round()).accessibilityLabel("Back")
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.loud(27)).lineLimit(2).minimumScaleFactor(0.7)
                    if !note.isEmpty { Text(note).font(.biro(18)).foregroundStyle(Ink.biro) }
                }.padding(.top, 6)
                Spacer(minLength: 0)
            }.padding(.horizontal, 18).padding(.vertical, 10)
            ScrollView { VStack(spacing: 14) { content }.padding(.horizontal, 16).padding(.bottom, 22).padding(.top, 4) }
                .scrollIndicators(.hidden)
            VStack(spacing: 10) { foot }.padding(.horizontal, 20).padding(.bottom, 14).padding(.top, 8)
        }
    }
}
