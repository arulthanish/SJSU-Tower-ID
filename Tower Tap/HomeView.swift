import SwiftUI
import Foundation

/// Home: greeting, Tower Card (tap to flip), ID status, barcode, Apple Wallet.
struct HomeView: View {
    @Environment(AppState.self) private var app
    @State private var isFlipped = false

    var body: some View {
        HeaderScreen {
            VStack(alignment: .leading, spacing: 0) {
                Text("\(greeting),")
                    .font(.title3)
                    .foregroundStyle(Theme.textPrimary)
                Text("Spartan!")
                    .font(Theme.serif(36))
                    .foregroundStyle(Theme.navy)
            }

            TowerCard(isFlipped: isFlipped)
                .onTapGesture {
                    withAnimation(.easeInOut(duration: 0.45)) { isFlipped.toggle() }
                }
                .accessibilityAddTraits(.isButton)
                .accessibilityHint(isFlipped ? "Shows your Tower Card" : "Shows emergency contacts")

            IDStatusRow(status: app.status)

            BarcodeImage(text: app.barcodeValue)
                .frame(height: 60)
                .padding(.horizontal, 6)

            Button { app.showWallet = true } label: {
                Label(app.isInWallet ? "View in Apple Wallet" : "Add to Apple Wallet",
                      systemImage: "apple.logo")
            }
            .buttonStyle(.pill(.wallet))
        }
    }

    private var greeting: String {
        switch Calendar.current.component(.hour, from: .now) {
        case ..<12: "Good morning"
        case ..<17: "Good afternoon"
        default: "Good evening"
        }
    }
}

private struct IDStatusRow: View {
    let status: TowerIDStatus

    var body: some View {
        HStack(spacing: 14) {
            Circle()
                .fill(status.tint)
                .frame(width: 14, height: 14)
            VStack(alignment: .leading, spacing: 2) {
                Text("ID Status")
                    .font(.headline)
                    .foregroundStyle(Theme.navy)
                Text(status.rawValue)
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            }
        }
        .rowCard()
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HomeView()
        .environment(AppState())
}
