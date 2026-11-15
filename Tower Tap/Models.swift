import Foundation

nonisolated enum TowerIDStatus: String {
    case active = "Active"
    case expired = "Expired"
    case suspended = "Suspended"
}

nonisolated struct Student {
    let firstName: String
    let lastName: String
    let studentID: String
    let role: String

    var fullName: String { "\(firstName) \(lastName)" }
}

/// Shown on the back of the Tower Card.
nonisolated struct EmergencyContact: Identifiable {
    let name: String
    let detail: String
    let url: URL

    var id: String { name }

    static let all = [
        EmergencyContact(name: "988 Suicide & Crisis Lifeline",
                         detail: "Call or text 988",
                         url: URL(string: "tel:988")!),
        EmergencyContact(name: "Crisis Text Line",
                         detail: "Text HOME to 741741",
                         url: URL(string: "sms:741741")!),
        EmergencyContact(name: "University Police Department",
                         detail: "On-campus emergency: 408-924-2222",
                         url: URL(string: "tel:4089242222")!),
    ]
}

/// The four rows on Report an Issue.
nonisolated enum IssueKind: CaseIterable, Identifiable {
    case towerID, wallet, campusAccess, other

    var id: Self { self }

    var title: String {
        switch self {
        case .towerID: "Tower ID Issue"
        case .wallet: "Wallet Issue"
        case .campusAccess: "Campus Access Issue"
        case .other: "Other Issue"
        }
    }

    var subtitle: String {
        switch self {
        case .towerID: "Report a missing Tower ID"
        case .wallet: "Trouble adding or using your ID"
        case .campusAccess: "Trouble accessing approved campus areas"
        case .other: "Get help with another Tower ID issue"
        }
    }

    var icon: String {
        switch self {
        case .towerID: "iphone"
        case .wallet: "wallet.bifold"
        case .campusAccess: "iphone.radiowaves.left.and.right"
        case .other: "questionmark.circle"
        }
    }
}

/// Choices in the Other Issue form.
nonisolated enum IssueType: String, CaseIterable, Identifiable {
    case incorrectInfo = "Incorrect ID Information"
    case photo = "Photo Issue"
    case appDisplay = "App / Display Issue"
    case other = "Other"

    var id: Self { self }
}

nonisolated struct SupportTicket: Identifiable {
    let number: Int
    let type: IssueType
    let details: String

    var id: Int { number }
    var displayID: String { "#TID-\(number)" }
}

nonisolated enum SignInError: LocalizedError {
    case missingFields
    case wrongCredentials

    var errorDescription: String? {
        switch self {
        case .missingFields: "Enter your SJSU ID number and password."
        case .wrongCredentials: "That ID number or password is incorrect."
        }
    }
}
