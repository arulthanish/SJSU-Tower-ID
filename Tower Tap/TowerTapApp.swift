import SwiftUI

@main
struct TowerTapApp: App {
    @State private var app = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(app)
                .preferredColorScheme(.light)
        }
    }
}

/// Shows the launch screen until the student signs in.
struct RootView: View {
    @Environment(AppState.self) private var app

    var body: some View {
        Group {
            if app.isSignedIn {
                MainTabView()
            } else {
                LaunchView()
            }
        }
        .animation(.easeInOut(duration: 0.3), value: app.isSignedIn)
    }
}
