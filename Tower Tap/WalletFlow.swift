import SwiftUI

nonisolated enum WalletStep {
    case details, terms, added, pass
}

/// Simulated Apple Wallet flow: details → terms → added → pass.
/// A real build would add a signed pass with PassKit (PKAddPassesViewController).
struct WalletFlowView: View {
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var step: WalletStep

    init(start: WalletStep) {
        _step = State(initialValue: start)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            switch step {
            case .details: details
            case .terms: terms
            case .added: added
            case .pass: pass
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.white)
        .animation(.easeInOut(duration: 0.25), value: step)
    }

    // MARK: Steps

    @ViewBuilder private var details: some View {
        CloseCircleButton { dismiss() }

        VStack(alignment: .leading, spacing: 4) {
            Text("Add Tower ID to Apple Wallet")
                .font(.title2.bold())
            Text("\u{201C}SJSU Tower ID\u{201D} will be available in Wallet.")
                .foregroundStyle(Theme.textSecondary)
        }

        VStack(spacing: 0) {
            DetailRow(label: "Name", value: app.student.fullName.uppercased())
            Divider()
            DetailRow(label: "ID Number",
                      value: String(repeating: "•", count: app.student.studentID.count))
        }
        .padding(.horizontal, 16)
        .background(Theme.grayFill, in: RoundedRectangle(cornerRadius: 14, style: .continuous))

        Spacer()

        Image(systemName: "person.2.fill")
            .foregroundStyle(Theme.systemBlue)
        Text("Your Tower ID information will be used to set up your digital campus credential in Apple Wallet. Your information is handled securely. (Simulated in this prototype.)")
            .font(.caption)
            .foregroundStyle(Theme.textSecondary)

        Button("Continue") { step = .terms }
            .buttonStyle(.pill(.system))
    }

    @ViewBuilder private var terms: some View {
        Text("Terms and Conditions")
            .font(.headline)
            .frame(maxWidth: .infinity)

        ScrollView {
            Text(walletTerms)
                .font(.subheadline)
                .frame(maxWidth: .infinity, alignment: .leading)
        }

        HStack {
            Button("Disagree") { dismiss() }
                .buttonStyle(.pill(.outline))
                .frame(width: 120)
            Spacer()
            Button("Agree") {
                app.isInWallet = true
                step = .added
            }
            .buttonStyle(.pill(.system))
            .frame(width: 120)
        }
    }

    @ViewBuilder private var added: some View {
        VStack(spacing: 14) {
            MiniTowerCard()
            Text("Tower ID Added to Wallet")
                .font(.headline)
            Text("Your SJSU Tower ID is now available in Apple Wallet for supported campus access.")
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)
            Image(systemName: "checkmark.circle")
                .font(.system(size: 48))
                .foregroundStyle(Theme.green)
                .padding(.top, 10)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 40)

        Spacer()

        Button("View in Apple Wallet") { step = .pass }
            .buttonStyle(.pill(.system))
        Button("Done") { dismiss() }
            .buttonStyle(.pill(.outline))
    }

    @ViewBuilder private var pass: some View {
        CloseCircleButton { dismiss() }

        TowerCard(isFlipped: false)

        Spacer()

        VStack(spacing: 12) {
            Image(systemName: "iphone.radiowaves.left.and.right")
                .font(.system(size: 26))
                .foregroundStyle(Theme.systemBlue)
                .frame(width: 64, height: 64)
                .overlay { Circle().stroke(Theme.systemBlue, lineWidth: 2) }
                .accessibilityHidden(true)
            Text("Hold Near Reader")
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity)

        Spacer()
    }
}

// MARK: - Pieces

private struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.subheadline.weight(.semibold))
                .frame(width: 100, alignment: .leading)
            Text(value)
                .font(.subheadline)
                .foregroundStyle(Theme.textSecondary)
            Spacer()
        }
        .padding(.vertical, 14)
    }
}

private struct CloseCircleButton: View {
    let action: () -> Void

    var body: some View {
        Button { action() } label: {
            Image(systemName: "xmark")
                .font(.headline)
                .foregroundStyle(Theme.textPrimary)
                .frame(width: 36, height: 36)
                .overlay { Circle().stroke(Theme.fieldStroke) }
        }
        .accessibilityLabel("Close")
    }
}

private let walletTerms = """
By adding your SJSU Tower ID to Apple Wallet, you agree to use your digital credential in accordance with university policies and applicable campus access requirements.

Your Tower ID is intended for your use only and should not be shared with another person. Additional verification may be required to activate or maintain your digital credential.

Information necessary to provision and manage your Tower ID may be processed to provide campus access and related services.

If your device is lost or stolen, report the issue through Tower ID or contact the appropriate university support service.

Use of Apple Wallet is also subject to Apple's applicable terms and privacy policies.

Last updated: October 2026
"""

#Preview {
    WalletFlowView(start: .details)
        .environment(AppState())
}
