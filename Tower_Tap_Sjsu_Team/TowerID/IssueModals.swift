//
//  IssueModals.swift
//  TowerID
//
//  The four pop-ups from Report an Issue, plus "Ticket Created".
//

import SwiftUI

struct IssueModal: View {
    let kind: IssueKind

    var body: some View {
        Group {
            switch kind {
            case .towerID:      LostIDContent()
            case .wallet:       WalletIssueContent()
            case .campusAccess: CampusAccessContent()
            case .other:        OtherIssueForm()
            }
        }
        .padding(22)
        .frame(maxWidth: 360)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.15), radius: 20, y: 8)
    }
}

// MARK: - Shared pieces

struct ModalHeader: View {
    let icon: String
    let tint: Color
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 34))
                .foregroundStyle(tint)
                .accessibilityHidden(true)
            Text(title)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Theme.navy)
            if let subtitle {
                Text(subtitle)
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.textPrimary)
                    .multilineTextAlignment(.center)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

struct InfoRow: View {
    let icon: String
    let tint: Color
    let title: String
    let detail: String
    var link: URL? = nil

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundStyle(tint)
                .frame(width: 28)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                if !title.isEmpty {
                    Text(title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                }
                if let link {
                    Link(detail, destination: link).font(.system(size: 13))
                } else {
                    Text(detail)
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.textPrimary)
                }
            }
            Spacer(minLength: 0)
        }
    }
}

struct CloseModalButton: View {
    @Environment(AppState.self) private var app
    var title = "Close"

    var body: some View {
        Button(title) { app.activeIssue = nil }
            .buttonStyle(FilledButtonStyle())
            .frame(maxWidth: 200)
            .frame(maxWidth: .infinity)
            .padding(.top, 6)
    }
}

private func tel(_ number: String) -> URL? {
    URL(string: "tel:\(number.filter(\.isNumber))")
}

// MARK: - Tower ID Issue (lost or stolen)

struct LostIDContent: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ModalHeader(icon: "person.text.rectangle", tint: Theme.gold,
                        title: "Lost or Stolen Tower ID",
                        subtitle: "To report a lost or stolen Tower ID, contact the San José State University Bursar's Office.")
            InfoRow(icon: "mappin.circle.fill", tint: .red, title: "",
                    detail: "One Washington Square\nSan Jose, CA 95192")
            InfoRow(icon: "phone.fill", tint: Theme.blue, title: "",
                    detail: "408-924-1601", link: tel("408-924-1601"))
            InfoRow(icon: "globe", tint: Theme.blue, title: "",
                    detail: "sjsu.edu/bursar", link: URL(string: "https://www.sjsu.edu/bursar"))
            CloseModalButton()
        }
    }
}

// MARK: - Wallet Issue

struct WalletIssueContent: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ModalHeader(icon: "wallet.pass", tint: .purple,
                        title: "Wallet Issue",
                        subtitle: "Unable to add your Digital Tower ID to Apple Wallet?")
            InfoRow(icon: "person.text.rectangle", tint: Theme.gold,
                    title: "Check Digital ID", detail: "Confirm ID is Active & Verified")
            InfoRow(icon: "iphone", tint: Theme.blue,
                    title: "Check Your Device",
                    detail: "Confirm device & iOS compatibility and the ID isn't already active on another device")
            InfoRow(icon: "arrow.clockwise", tint: .red,
                    title: "Try Again", detail: "Sign in & retry Wallet")
            InfoRow(icon: "headphones", tint: Theme.blue,
                    title: "Still Not Working?",
                    detail: "Contact SJSU IT Service Desk 408-924-1530", link: tel("408-924-1530"))
            CloseModalButton()
        }
    }
}

// MARK: - Campus Access Issue

struct CampusAccessContent: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            ModalHeader(icon: "door.left.hand.closed", tint: .orange,
                        title: "Campus Access Issue",
                        subtitle: "Digital Tower ID not working?\nTry your physical Tower Card first")
            InfoRow(icon: "building.columns.fill", tint: Theme.blue,
                    title: "Academic Building", detail: "FD&O: 408-924-1950", link: tel("408-924-1950"))
            InfoRow(icon: "clock.arrow.circlepath", tint: .orange,
                    title: "After-Hours Access", detail: "UPD: 408-924-2222", link: tel("408-924-2222"))
            InfoRow(icon: "house.fill", tint: Theme.navy,
                    title: "Residence Hall", detail: "Housing: 408-795-5600", link: tel("408-795-5600"))
            CloseModalButton()
        }
    }
}

// MARK: - Other Issue (support ticket form)

struct OtherIssueForm: View {
    @Environment(AppState.self) private var app
    @State private var type: TicketType?
    @State private var details = ""
    @State private var errorText: String?
    @State private var sending = false
    @State private var ticket: Ticket?

    var body: some View {
        if let ticket {
            TicketCreatedContent(ticket: ticket)
        } else {
            form
        }
    }

    private var form: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Spacer()
                Button {
                    app.activeIssue = nil
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(Theme.textPrimary)
                        .frame(width: 44, height: 44)
                }
                .accessibilityLabel("Close")
            }
            .padding(.bottom, -30)

            ModalHeader(icon: "questionmark.circle", tint: .teal,
                        title: "Other Issue",
                        subtitle: "Tell us what you're having trouble with")

            Text("Issue Type").font(.system(size: 13, weight: .semibold))
            Menu {
                ForEach(TicketType.allCases) { option in
                    Button(option.rawValue) {
                        type = option
                        errorText = nil
                    }
                }
            } label: {
                HStack {
                    Text(type?.rawValue ?? "Select an issue")
                        .foregroundStyle(type == nil ? Theme.textSecondary : Theme.textPrimary)
                    Spacer()
                    Image(systemName: "chevron.down").foregroundStyle(Theme.textPrimary)
                }
                .font(.system(size: 14))
                .padding(12)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color(white: 0.8)))
            }

            Text("Describe the issue").font(.system(size: 13, weight: .semibold))
            TextField("Tell us what happened…", text: $details, axis: .vertical)
                .lineLimit(4...6)
                .font(.system(size: 14))
                .padding(12)
                .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color(white: 0.8)))
                .onChange(of: details) { errorText = nil }

            if let errorText {
                Text(errorText)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }

            Button {
                Task { await submit() }
            } label: {
                HStack(spacing: 10) {
                    if sending {
                        ProgressView().tint(.white)
                    } else {
                        Image(systemName: "paperplane.fill")
                    }
                    Text("Submit Support Ticket")
                }
            }
            .buttonStyle(FilledButtonStyle())
            .disabled(sending)
            .padding(.top, 4)
        }
    }

    private func submit() async {
        guard let type else {
            errorText = "Choose an issue type."
            return
        }
        let text = details.trimmingCharacters(in: .whitespacesAndNewlines)
        guard text.count >= 10 else {
            errorText = "Describe the issue in at least 10 characters."
            return
        }
        sending = true
        defer { sending = false }
        do {
            ticket = try await app.service.submitTicket(type: type, details: text)
        } catch {
            errorText = "Your ticket couldn't be sent. Try again."
        }
    }
}

struct TicketCreatedContent: View {
    let ticket: Ticket

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 56))
                .foregroundStyle(Theme.success)
                .accessibilityHidden(true)
            Text("Ticket Created")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Theme.navy)
            Text("#\(ticket.id)")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.navy)
            Text("Your ticket has been successfully created. An email with the ticket information has been sent to your SJSU email address.\n\nSJSU IT team will reach out to you as soon as possible.")
                .font(.system(size: 13))
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.textPrimary)
            CloseModalButton(title: "Done")
        }
    }
}
