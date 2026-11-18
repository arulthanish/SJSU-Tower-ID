//
//  AppState.swift
//  TowerID
//
//  Shared app data: who is signed in, their card and balances,
//  which tab is showing and which issue pop-up is open.
//
//  Okta is turned OFF for now: "Sign in with SJSU" goes straight in
//  with the sample student. (Okta comes back in Step 2.)
//

import SwiftUI
import Observation

@Observable
@MainActor
final class AppState {
    enum Tab { case home, report }

    var isSignedIn = false
    var tab: Tab = .home
    var activeIssue: IssueKind?

    var student: Student?
    var balances: Balances?

    /// Shown on the Launch screen as an alert (used again with Okta later).
    var signInMessage: String?

    /// Where data comes from. Step 1: sample data (MockTowerIDService).
    /// Step 3: swap in SupabaseTowerIDService. No screen has to change.
    let service: any TowerIDService

    init(service: any TowerIDService = MockTowerIDService()) {
        self.service = service
    }

    /// "Sign in with SJSU": signs straight in with the sample student.
    func signIn() async {
        isSignedIn = true
        await refresh()
    }

    /// Long-press the blue header on Home → Sign out.
    func signOut() async {
        isSignedIn = false
        student = nil
        balances = nil
        tab = .home
        activeIssue = nil
    }

    /// Okta re-check is off for now, so this does nothing.
    func checkAccess() async {}

    /// Reloads the card and balances (pull down on Gold Points to call it).
    func refresh() async {
        // Short pause so the refresh spinner is visible (the demo data loads instantly).
        try? await Task.sleep(for: .seconds(0.8))
        student = try? await service.loadStudent()
        balances = try? await service.loadBalances()
    }
}
