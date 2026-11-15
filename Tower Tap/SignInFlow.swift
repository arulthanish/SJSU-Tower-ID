import SwiftUI

/// Simulated "Sign in with SJSU": ID number and password, then a two-step check.
/// A real build would open SJSU's own sign-in page (Okta + Duo) with
/// ASWebAuthenticationSession instead of these screens.
struct SignInFlow: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            CredentialsStep()
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { dismiss() }
                    }
                }
        }
    }
}

// MARK: - Step 1: ID number and password

private struct CredentialsStep: View {
    @Environment(AppState.self) private var app
    @State private var studentID = ""
    @State private var password = ""
    @State private var showsPassword = false
    @State private var errorMessage: String?
    @State private var showVerify = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("Sign In")
                    .font(.title2.bold())
                    .frame(maxWidth: .infinity)

                LabeledField(label: "SJSU ID Number") {
                    TextField("9-digit ID number", text: $studentID)
                        .keyboardType(.numberPad)
                }

                LabeledField(label: "Password") {
                    HStack {
                        if showsPassword {
                            TextField("Password", text: $password)
                        } else {
                            SecureField("Password", text: $password)
                        }
                        Button { showsPassword.toggle() } label: {
                            Image(systemName: showsPassword ? "eye.slash" : "eye")
                        }
                        .foregroundStyle(Theme.textSecondary)
                        .accessibilityLabel(showsPassword ? "Hide password" : "Show password")
                    }
                }

                if let errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(Theme.red)
                }

                Button("Sign In") { signIn() }
                    .buttonStyle(.pill(.signIn))

                DemoAccountNote {
                    studentID = AppState.demoID
                    password = AppState.demoPassword
                }
            }
            .padding(24)
        }
        .navigationTitle("Secure Sign-In (Demo)")
        .navigationBarTitleDisplayMode(.inline)
        .navigationDestination(isPresented: $showVerify) {
            VerifyStep()
        }
    }

    private func signIn() {
        do {
            try app.checkCredentials(id: studentID, password: password)
            errorMessage = nil
            showVerify = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

private struct LabeledField<Field: View>: View {
    let label: String
    @ViewBuilder var field: Field

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.subheadline.weight(.semibold))
            field
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .padding(.horizontal, 12)
                .frame(height: 46)
                .fieldStyle()
        }
    }
}

/// Explains the demo account and fills it in with one tap.
private struct DemoAccountNote: View {
    let fillIn: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Label("Prototype only", systemImage: "lock.fill")
                .font(.subheadline.weight(.semibold))
            Text("Use the demo account below. Don't enter your real SJSU password.")
                .font(.footnote)
            Text("ID \(AppState.demoID) · Password \(AppState.demoPassword)")
                .font(.footnote.monospaced())
            Button("Fill in demo account") { fillIn() }
                .font(.footnote.weight(.semibold))
                .padding(.top, 2)
        }
        .foregroundStyle(Theme.textSecondary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Theme.grayFill, in: RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Step 2: simulated two-step verification

private nonisolated enum VerifyPhase {
    case choose, waiting, approved
}

private struct VerifyStep: View {
    @Environment(AppState.self) private var app
    @State private var phase = VerifyPhase.choose

    var body: some View {
        VStack(spacing: 18) {
            Spacer()

            Image(systemName: phase == .approved ? "checkmark.circle.fill" : "lock.shield.fill")
                .font(.system(size: 64))
                .foregroundStyle(phase == .approved ? Theme.green : Theme.blue)
                .accessibilityHidden(true)

            Text(title)
                .font(.title2.bold())
            Text(message)
                .foregroundStyle(Theme.textSecondary)

            if phase == .choose {
                Button { phase = .waiting } label: {
                    Label("Send Push to My Phone", systemImage: "iphone.radiowaves.left.and.right")
                }
                .buttonStyle(.pill)
                .padding(.top, 8)
            } else {
                ProgressView()
                    .padding(.top, 8)
            }

            Spacer()

            Text("Two-step verification is simulated in this prototype.")
                .font(.footnote)
                .foregroundStyle(Theme.textSecondary)
        }
        .multilineTextAlignment(.center)
        .padding(24)
        .navigationTitle("Verify It's You")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: phase) {
            // Pretend the push is approved, then sign in.
            guard phase != .choose else { return }
            do {
                try await Task.sleep(for: .seconds(phase == .waiting ? 2 : 1))
            } catch {
                return  // screen closed
            }
            if phase == .waiting {
                phase = .approved
            } else {
                app.finishSignIn()
            }
        }
    }

    private var title: String {
        switch phase {
        case .choose: "Verify it's you"
        case .waiting: "Check your phone"
        case .approved: "Success!"
        }
    }

    private var message: String {
        switch phase {
        case .choose: "We'll send a sign-in request to your registered phone."
        case .waiting: "Approve the sign-in request to continue."
        case .approved: "Logging you in…"
        }
    }
}

#Preview {
    SignInFlow()
        .environment(AppState())
}
