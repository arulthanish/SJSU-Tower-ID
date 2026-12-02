//
//  TowerIDApp.swift
//  TowerID
//
//  App start. Shows the Launch screen until the student signs in,
//  then the main app with the bottom tab bar.
//

import SwiftUI

@main
struct TowerIDApp: App {
    @State private var app = AppState()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            Group {
                if app.isRestoring {
                    // Checking the saved login: don't flash the sign-in page.
                    ZStack {
                        Color.white.ignoresSafeArea()
                        ProgressView()
                            .controlSize(.large)
                            .tint(Theme.cardBlue)
                    }
                } else if app.isSignedIn {
                    MainTabView()
                } else {
                    LaunchView()
                }
            }
            .environment(app)
            .preferredColorScheme(.light)
            // Re-check with Okta every time the app comes back,
            // so a revoked user is signed out right away.
            .onChange(of: scenePhase) { _, phase in
                if phase == .active {
                    Task { await app.checkAccess() }
                }
            }
            .alert("Tower ID",
                   isPresented: Binding(
                       get: { app.signInMessage != nil },
                       set: { if !$0 { app.signInMessage = nil } })) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(app.signInMessage ?? "")
            }
        }
    }
}
