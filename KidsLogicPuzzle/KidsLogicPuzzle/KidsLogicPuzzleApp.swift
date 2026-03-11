import SwiftUI

@main
struct KidsLogicPuzzleApp: App {
    @StateObject private var viewModel = PuzzleViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
                .statusBarHidden(true)
                .persistentSystemOverlays(.hidden)
        }
    }
}
