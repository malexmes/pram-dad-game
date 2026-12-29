import SceneKit
import SwiftUI

@main struct PramDadApp: App {
    @StateObject private var game = Director()
    @Environment(\.scenePhase) private var phase
    var body: some Scene {
        WindowGroup {
            Root().environmentObject(game).preferredColorScheme(.light).statusBarHidden().persistentSystemOverlays(.hidden)
        }
        .onChange(of: phase) { _, p in if p == .active { game.wake() } else { game.sleep() } }
    }
}
