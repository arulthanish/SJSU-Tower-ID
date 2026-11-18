//
//  Models.swift
//  TowerID
//
//  The data the app works with. These match the Supabase tables in Step 3.
//

import SwiftUI

/// One student's Tower Card details (Supabase table: students).
struct Student: Codable, Equatable, Sendable {
    var sjsuID: String
    var firstName: String
    var lastName: String
    var role: String        // "Student", "Faculty", "Staff"
    var idStatus: String    // "Active", "Inactive", "Locked"

    var fullName: String { "\(firstName) \(lastName)" }
}

/// Gold Points and Dining Dollars (Supabase table: balances).
/// The real numbers would come from SJSU's CBORD system.
struct Balances: Codable, Equatable, Sendable {
    var goldPoints: Decimal
    var diningDollars: Decimal
    var updatedAt: Date
}

/// A support ticket from "Other Issue" (Supabase table: tickets).
struct Ticket: Codable, Identifiable, Equatable, Sendable {
    var id: String          // e.g. "TID-1024"
    var type: String
    var details: String
    var createdAt: Date
}

/// The four rows on the Report an Issue screen.
enum IssueKind: String, CaseIterable, Identifiable {
    case towerID, wallet, campusAccess, other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .towerID:      "Tower ID Issue"
        case .wallet:       "Wallet Issue"
        case .campusAccess: "Campus Access Issue"
        case .other:        "Other Issue"
        }
    }

    var subtitle: String {
        switch self {
        case .towerID:      "Report a missing Tower ID"
        case .wallet:       "Trouble adding or using your ID"
        case .campusAccess: "Trouble accessing approved campus areas"
        case .other:        "Get help with another Tower ID issue"
        }
    }

    var icon: String {
        switch self {
        case .towerID:      "iphone"
        case .wallet:       "wallet.pass"
        case .campusAccess: "door.left.hand.closed"
        case .other:        "questionmark.circle"
        }
    }

    var tint: Color {
        switch self {
        case .towerID:      Theme.blue
        case .wallet:       .purple
        case .campusAccess: .orange
        case .other:        .teal
        }
    }
}

/// Choices in the "Issue Type" menu of the Other Issue form.
enum TicketType: String, CaseIterable, Identifiable {
    case incorrectInfo = "Incorrect ID Information"
    case photo         = "Photo Issue"
    case appDisplay    = "App / Display Issue"
    case other         = "Other"

    var id: String { rawValue }
}
