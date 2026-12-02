//
//  TowerIDService.swift
//  TowerID
//
//  Every screen asks this "service" for data instead of a database directly.
//
//  Two versions with the SAME functions:
//    • MockTowerIDService  – sample data, different for each SJSU ID (demo)
//    • CBORDTowerIDService – real balances from SJSU's CBORD / GET system
//
//  The app picks CBORD automatically when CBORD.plist is in the project
//  with a "baseURL". Without it, the demo data is used. No screen changes
//  either way (the "vendor-neutral layer").
//

import Foundation

protocol TowerIDService: Sendable {
    func loadStudent() async throws -> Student
    /// Balances for ONE student, looked up by their SJSU ID.
    func loadBalances(for sjsuID: String) async throws -> Balances
    func submitTicket(type: TicketType, details: String) async throws -> Ticket
}

/// Chooses where data comes from when the app starts.
enum TowerIDServices {
    static func make() -> any TowerIDService {
        if let cbord = CBORDTowerIDService() { return cbord }
        return MockTowerIDService()
    }
}

// MARK: - Demo data

/// Sample data. Each SJSU ID gets its own balances.
struct MockTowerIDService: TowerIDService {

    /// Fixed balances for the team's test students.
    /// Add a line per teammate: "ID": (Gold Points, Dining Dollars)
    static let testBalances: [String: (gold: Decimal, dining: Decimal)] = [
        "012345678": (42.50, 85.00),
        "999999999": (126.75, 210.00),
        "888888888": (18.25, 0.00),
    ]

    func loadStudent() async throws -> Student {
        Student(sjsuID: "012345678",
                firstName: "Spartan",
                lastName: "Student",
                role: "Student",
                idStatus: "Active")
    }

    func loadBalances(for sjsuID: String) async throws -> Balances {
        if let fixed = Self.testBalances[sjsuID] {
            return Balances(goldPoints: fixed.gold, diningDollars: fixed.dining, updatedAt: .now)
        }
        // Any other ID: made-up amounts that come from the ID's digits,
        // so the same student always sees the same numbers.
        let digits = sjsuID.compactMap(\.wholeNumberValue)
        let seed = digits.enumerated().reduce(0) { $0 + ($1.element + 1) * ($1.offset + 7) }
        let gold = Decimal((seed * 37) % 20_000) / 100          // $0.00 – $199.99
        let dining = Decimal(((seed * 53) % 30) * 10)           // $0 – $290, in $10 steps
        return Balances(goldPoints: gold, diningDollars: dining, updatedAt: .now)
    }

    func submitTicket(type: TicketType, details: String) async throws -> Ticket {
        try await Task.sleep(for: .milliseconds(400))   // feels like a real network call
        return Ticket(id: "TID-\(Int.random(in: 1000...9999))",
                      type: type.rawValue,
                      details: details,
                      createdAt: .now)
    }
}

// MARK: - CBORD (real balances, for SJSU to switch on)

/// Reads Gold Points and Dining Dollars from SJSU's CBORD / GET system.
///
/// HOW SJSU TURNS THIS ON
///   1. Add CBORD.plist to the app with:
///        baseURL  – the balance API address SJSU / CBORD provides
///        apiKey   – (optional) the key CBORD gives SJSU
///   2. If CBORD's URL or field names differ, change ONLY
///      `balancesURL(for:)` and `CBORDBalances` below.
///
/// Everything else (screens, refresh, sign-in) stays the same.
struct CBORDTowerIDService: TowerIDService {
    let baseURL: URL
    let apiKey: String?
    private let demo = MockTowerIDService()   // student info + tickets still come from here for now

    /// Returns nil (so the app uses demo data) when CBORD.plist isn't set up.
    init?() {
        guard let url = Bundle.main.url(forResource: "CBORD", withExtension: "plist"),
              let dict = NSDictionary(contentsOf: url) as? [String: Any],
              let base = (dict["baseURL"] as? String).flatMap(URL.init(string:)),
              !base.absoluteString.isEmpty
        else { return nil }
        baseURL = base
        apiKey = dict["apiKey"] as? String
    }

    func loadStudent() async throws -> Student { try await demo.loadStudent() }

    func loadBalances(for sjsuID: String) async throws -> Balances {
        var request = URLRequest(url: balancesURL(for: sjsuID))
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let apiKey, !apiKey.isEmpty {
            request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        }
        let (data, response) = try await URLSession.shared.data(for: request)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        let cbord = try JSONDecoder().decode(CBORDBalances.self, from: data)
        return Balances(goldPoints: cbord.goldPoints,
                        diningDollars: cbord.diningDollars,
                        updatedAt: .now)
    }

    func submitTicket(type: TicketType, details: String) async throws -> Ticket {
        try await demo.submitTicket(type: type, details: details)
    }

    /// ⬇︎ Change this to match CBORD's real address.
    private func balancesURL(for sjsuID: String) -> URL {
        baseURL.appending(path: "students").appending(path: sjsuID).appending(path: "balances")
    }
}

/// ⬇︎ Change the names on the right to match CBORD's real JSON fields.
private struct CBORDBalances: Decodable {
    let goldPoints: Decimal
    let diningDollars: Decimal

    enum CodingKeys: String, CodingKey {
        case goldPoints = "goldPoints"
        case diningDollars = "diningDollars"
    }
}
