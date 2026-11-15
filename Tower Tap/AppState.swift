import SwiftUI
import Observation
import Foundation

nonisolated enum AppTab: Hashable {
    case home, reportIssue
}

/// Shared data and actions for the whole app. Screens read it with
/// `@Environment(AppState.self) private var app`.
@MainActor
@Observable
final class AppState {
    // MARK: Session
    var isSignedIn = false
    var showSignIn = false

    // MARK: Navigation
    var selectedTab: AppTab = .home
    var showQRCode = false
    var showWallet = false
    var activeIssue: IssueKind?

    // MARK: Tower ID
    /// Demo account for the prototype.
    static let demoID = "012345678"
    static let demoPassword = "password123"

    let student = Student(firstName: "Spartan", lastName: "Student",
                          studentID: AppState.demoID, role: "Student")
    var status: TowerIDStatus = .active
    var isInWallet = false
    private(set) var tickets: [SupportTicket] = []
    private static let firstTicketNumber = 1024

    /// Text inside the barcode and QR code. It never changes,
    /// so both codes stay the same every time.
    var barcodeValue: String { student.studentID }
    var qrPayload: String { "TOWERID|\(student.studentID)" }

    // MARK: Actions

    /// Sign-in step 1: check the demo ID number and password.
    func checkCredentials(id: String, password: String) throws {
        let id = id.trimmingCharacters(in: .whitespaces)
        guard !id.isEmpty, !password.isEmpty else { throw SignInError.missingFields }
        guard id == Self.demoID, password == Self.demoPassword else { throw SignInError.wrongCredentials }
    }

    /// Sign-in step 2 finished: open the app on Home.
    func finishSignIn() {
        selectedTab = .home
        showSignIn = false
        isSignedIn = true
    }

    /// Saves an "Other Issue" ticket and returns it with its number (#TID-1024, #TID-1025, ...).
    func submitTicket(type: IssueType, details: String) -> SupportTicket {
        let ticket = SupportTicket(number: Self.firstTicketNumber + tickets.count,
                                   type: type, details: details)
        tickets.append(ticket)
        return ticket
    }
}
