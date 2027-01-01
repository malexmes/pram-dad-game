import SceneKit
import SwiftUI

@main struct PramDadApp: App {
    @StateObject private var game = Director()
    @Environment(\.scenePhase) private var phase
    /// On a Mac the window stays the shape of a phone, whatever its size.
    private static func window() {
        #if targetEnvironment(macCatalyst)
            for case let s as UIWindowScene in UIApplication.shared.connectedScenes {
                s.sizeRestrictions?.minimumSize = CGSize(width: 375, height: 667)
                s.sizeRestrictions?.maximumSize = CGSize(width: 520, height: 1120)
                s.title = "Pram Dad"
            }
        #endif
    }
    var body: some Scene {
        WindowGroup {
            Root().environmentObject(game).preferredColorScheme(.light).statusBarHidden().persistentSystemOverlays(.hidden)
                .onAppear { PramDadApp.window() }
        }
        .onChange(of: phase) { _, p in if p == .active { game.wake() } else { game.sleep() } }
    }
}
