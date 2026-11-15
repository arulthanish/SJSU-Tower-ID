import SwiftUI
import Foundation

/// Dims the app and shows the pop-up for the tapped Report an Issue row.
struct IssueModalOverlay: View {
    @Environment(AppState.self) private var app

    var body: some View {
        if let issue = app.activeIssue {
            ZStack {
                Color.black.opacity(0.4)
                    .ignoresSafeArea()
                    .accessibilityHidden(true)

                Group {
                    switch issue {
                    case .towerID: LostCardModal()
                    case .wallet: WalletIssueModal()
                    case .campusAccess: CampusAccessModal()
                    case .other: OtherIssueModal()
                    }
                }
                .padding(24)
            }
            .transition(.opacity)
        }
    }
}

// MARK: - The four pop-ups

private struct LostCardModal: View {
    var body: some View {
        ModalCard(icon: "person.text.rectangle.fill", tint: Theme.gold,
                  title: "Lost or Stolen Tower ID",
                  subtitle: "To report a lost or stolen Tower ID, contact the San José State University Bursar's Office.") {
            VStack(alignment: .leading, spacing: 14) {
                InfoLine(icon: "mappin.and.ellipse", tint: Theme.red,
                         detail: "One Washington Square\nSan Jose, CA 95192")
                InfoLine(icon: "phone.fill", detail: "[408-924-1601](tel:4089241601)")
                InfoLine(icon: "globe", detail: "[sjsu.edu/bursar](https://www.sjsu.edu/bursar)")
            }
            ModalButton()
        }
    }
}

private struct WalletIssueModal: View {
    var body: some View {
        ModalCard(icon: "wallet.bifold", tint: Theme.textSecondary,
                  title: "Wallet Issue",
                  subtitle: "Unable to add your Digital Tower ID to Apple Wallet?") {
            VStack(alignment: .leading, spacing: 14) {
                InfoLine(icon: "person.text.rectangle.fill", tint: Theme.gold,
                         title: "Check Digital ID", detail: "Confirm ID is Active & Verified")
                InfoLine(icon: "iphone",
                         title: "Check Your Device",
                         detail: "Confirm device & iOS compatibility and the ID isn't already active on another device")
                InfoLine(icon: "arrow.triangle.2.circlepath", tint: Theme.red,
                         title: "Try Again", detail: "Sign in & retry Wallet")
                InfoLine(icon: "headphones",
                         title: "Still Not Working?",
                         detail: "Contact SJSU IT Service Desk\n[408-924-1530](tel:4089241530)")
            }
            ModalButton()
        }
    }
}

private struct CampusAccessModal: View {
    var body: some View {
        ModalCard(icon: "iphone.radiowaves.left.and.right", tint: Theme.orange,
                  title: "Campus Access Issue",
                  subtitle: "Digital Tower ID not working?\nTry your physical Tower Card first") {
            VStack(alignment: .leading, spacing: 14) {
                InfoLine(icon: "building.columns.fill",
                         title: "Academic Building", detail: "FD&O: [408-924-1950](tel:4089241950)")
                InfoLine(icon: "clock.arrow.circlepath", tint: Theme.gold,
                         title: "After-Hours Access", detail: "UPD: [408-924-2222](tel:4089242222)")
                InfoLine(icon: "house.fill", tint: Theme.navy,
                         title: "Residence Hall", detail: "Housing: [408-795-5600](tel:4087955600)")
            }
            ModalButton()
        }
    }
}

/// Support ticket form, then the "Ticket Created" confirmation.
private struct OtherIssueModal: View {
    @Environment(AppState.self) private var app
    @State private var issueType: IssueType?
    @State private var details = ""
    @State private var ticket: SupportTicket?
    @FocusState private var isTyping: Bool

    var body: some View {
        if let ticket {
            ModalCard(icon: "checkmark.circle.fill", tint: Theme.green, title: "Ticket Created") {
                Text(ticket.displayID)
                    .font(.headline)
                    .foregroundStyle(Theme.navy)
                Text("Your ticket has been successfully created. An email with the ticket information has been sent to your SJSU email address.\n\nSJSU IT team will reach out to you as soon as possible.")
                    .font(.subheadline)
                    .foregroundStyle(Theme.textPrimary)
                    .multilineTextAlignment(.center)
                ModalButton(title: "Done")
            }
        } else {
            ModalCard(icon: "questionmark.circle", tint: Theme.teal,
                      title: "Other Issue",
                      subtitle: "Tell us what you're having trouble with",
                      showsCloseX: true) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Issue Type")
                        .font(.subheadline.weight(.semibold))
                    Menu {
                        ForEach(IssueType.allCases) { type in
                            Button(type.rawValue) { issueType = type }
                        }
                    } label: {
                        HStack {
                            Text(issueType?.rawValue ?? "Select an issue")
                                .foregroundStyle(issueType == nil ? Theme.textSecondary : Theme.textPrimary)
                            Spacer()
                            Image(systemName: "chevron.down")
                                .foregroundStyle(Theme.textPrimary)
                        }
                        .padding(.horizontal, 14)
                        .frame(height: 46)
                        .fieldStyle()
                    }

                    Text("Describe the issue")
                        .font(.subheadline.weight(.semibold))
                        .padding(.top, 8)
                    TextField("Tell us what happened…", text: $details, axis: .vertical)
                        .lineLimit(4, reservesSpace: true)
                        .focused($isTyping)
                        .submitLabel(.done)
                        .padding(12)
                        .fieldStyle()
                        .onChange(of: details) {
                            // Return key closes the keyboard instead of adding a new line.
                            if details.hasSuffix("\n") {
                                details.removeLast()
                                isTyping = false
                            }
                        }
                }
                .foregroundStyle(Theme.textPrimary)

                Button { submit() } label: {
                    Label("Submit Support Ticket", systemImage: "paperplane.fill")
                }
                .buttonStyle(.pill)
                .disabled(!canSubmit)
            }
        }
    }

    /// An issue type is picked and the description isn't blank.
    private var canSubmit: Bool {
        issueType != nil && !details.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func submit() {
        guard let issueType, canSubmit else { return }
        isTyping = false
        ticket = app.submitTicket(type: issueType, details: details)
    }
}

// MARK: - Shared pieces

/// White pop-up card: icon, title, subtitle, then the content.
private struct ModalCard<Content: View>: View {
    @Environment(AppState.self) private var app
    let icon: String
    var tint: Color = Theme.blue
    let title: String
    var subtitle: String? = nil
    var showsCloseX = false
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 18) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 40))
                    .foregroundStyle(tint)
                    .padding(.bottom, 4)
                    .accessibilityHidden(true)
                Text(title)
                    .font(.title3.bold())
                    .foregroundStyle(Theme.navy)
                    .accessibilityAddTraits(.isHeader)
                if let subtitle {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(Theme.textPrimary)
                }
            }
            .multilineTextAlignment(.center)

            content
        }
        .padding(24)
        .frame(maxWidth: 360)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(alignment: .topTrailing) {
            if showsCloseX {
                Button { app.activeIssue = nil } label: {
                    Image(systemName: "xmark")
                        .font(.headline)
                        .foregroundStyle(Theme.textPrimary)
                        .padding(16)
                }
                .accessibilityLabel("Close")
            }
        }
        .shadow(color: .black.opacity(0.2), radius: 20, y: 8)
    }
}

/// Closes the pop-up.
private struct ModalButton: View {
    @Environment(AppState.self) private var app
    var title = "Close"

    var body: some View {
        Button(title) { app.activeIssue = nil }
            .buttonStyle(.pill)
            .frame(maxWidth: 220)
    }
}

#Preview {
    let app = AppState()
    app.activeIssue = .other
    return IssueModalOverlay()
        .environment(app)
}
