//
//  TowerIDService.swift
//  TowerID
//
//  Every screen asks this "service" for data instead of a database directly.
//  Step 1 uses sample data. Step 3 adds a Supabase version with the same
//  three functions, so SJSU could later point it at CBORD without
//  changing any screen (the "vendor-neutral layer").
//

import Foundation

protocol TowerIDService: Sendable {
    func loadStudent() async throws -> Student
    func loadBalances() async throws -> Balances
    func submitTicket(type: TicketType, details: String) async throws -> Ticket
}

/// Sample data that matches the team's test cases (ID 012345678).
struct MockTowerIDService: TowerIDService {
    func loadStudent() async throws -> Student {
        Student(sjsuID: "012345678",
                firstName: "Spartan",
                lastName: "Student",
                role: "Student",
                idStatus: "Active")
    }

    func loadBalances() async throws -> Balances {
        Balances(goldPoints: 42.50, diningDollars: 85.00, updatedAt: .now)
    }

    func submitTicket(type: TicketType, details: String) async throws -> Ticket {
        try await Task.sleep(for: .milliseconds(400))   // feels like a real network call
        return Ticket(id: "TID-\(Int.random(in: 1000...9999))",
                      type: type.rawValue,
                      details: details,
                      createdAt: .now)
    }
}
