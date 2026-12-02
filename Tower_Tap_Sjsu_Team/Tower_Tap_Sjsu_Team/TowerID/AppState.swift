//
//  AppState.swift
//  TowerID
//
//  Shared app data: who is signed in, their card and balances,
//  which tab is showing and which issue pop-up is open.
//
//  Sign-in uses Okta (see OktaAuth.swift). Any student who has an
//  account in the Okta org and is assigned to the app can sign in,
//  and the card shows THEIR name from Okta.
//

import SwiftUI
import Observation

@Observable
@MainActor
final class AppState {
    enum Tab { case home, report }

    var isSignedIn = false
    /// True while the app checks the saved Okta login at launch.
    var isRestoring = true
    var tab: Tab = .home
    var activeIssue: IssueKind?

    var student: Student?
    var balances: Balances?

    /// Shown on the Launch screen if sign-in fails or access was revoked.
    var signInMessage: String?

    /// Who signed in with Okta (name, and ID/role if Okta sends them).
    private var profile: OktaProfile?

    /// Where data comes from: demo data, or CBORD when CBORD.plist is added
    /// (see TowerIDService.swift).
    /// Later: SupabaseTowerIDService. No screen has to change.
    let service: any TowerIDService

    init(service: any TowerIDService = TowerIDServices.make()) {
        self.service = service
        Task { await restoreSession() }
    }

    // MARK: - Okta

    /// "Sign in with SJSU": opens Okta, then loads the card.
    func signIn() async {
        signInMessage = nil
        do {
            profile = try await OktaAuth.signIn()
            await refresh()
            isSignedIn = true
        } catch OktaAuthError.cancelled {
            // Closing the Okta page isn't an error worth showing.
        } catch {
            signInMessage = error.localizedDescription
        }
    }

    /// Long-press the blue header on Home → Sign out.
    func signOut() async {
        await OktaAuth.signOut()
        clear()
    }

    /// Called each time the app comes back to the screen.
    /// If the user was deactivated in Okta, they're signed out.
    func checkAccess() async {
        guard isSignedIn, !isRestoring else { return }
        if await !OktaAuth.isStillValid() {
            clear()
            signInMessage = "Your Tower ID access has been turned off. Contact the SJSU IT Service Desk at 408-924-1530."
        }
    }

    private func restoreSession() async {
        defer { isRestoring = false }
        guard let saved = await OktaAuth.restore() else { return }
        profile = saved
        await refresh()
        isSignedIn = true
    }

    private func clear() {
        isSignedIn = false
        profile = nil
        student = nil
        balances = nil
        tab = .home
        activeIssue = nil
    }

    // MARK: - Data

    /// Loads the card and balances, using the signed-in student's Okta name.
    func refresh() async {
        // Short pause so the refresh spinner is visible (the demo data loads instantly).
        if isSignedIn { try? await Task.sleep(for: .seconds(0.8)) }
        var loaded = try? await service.loadStudent()
        if let p = profile, loaded != nil {
            if let first = p.firstName { loaded?.firstName = first }
            if let last = p.lastName { loaded?.lastName = last }
            if let id = p.sjsuID { loaded?.sjsuID = id }
            if let role = p.role { loaded?.role = role }
        }
        student = loaded
        // Balances belong to whoever is signed in.
        if let id = loaded?.sjsuID {
            balances = try? await service.loadBalances(for: id)
        } else {
            balances = nil
        }
    }
}
