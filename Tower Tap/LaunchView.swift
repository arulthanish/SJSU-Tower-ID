import SwiftUI

/// First screen: "Tower ID — Campus access made simple".
struct LaunchView: View {
    @Environment(AppState.self) private var app
    @State private var showHelp = false

    var body: some View {
        @Bindable var app = app

        ZStack {
            VStack(spacing: 0) {
                Spacer()
                CampusPhoto()
                    .frame(height: 280)
            }
            .ignoresSafeArea()

            VStack(spacing: 28) {
                VStack(spacing: 4) {
                    TwoToneTitle(lead: "Tower", accent: "ID", size: 54)
                    Text("Campus access made simple")
                        .font(Theme.serif(21))
                        .foregroundStyle(Theme.textPrimary)
                }

                VStack(spacing: 14) {
                    Button { app.showSignIn = true } label: {
                        Label("Sign in with SJSU", systemImage: "building.columns.fill")
                            .font(Theme.serif(22))
                    }
                    .buttonStyle(.pill(.signIn))

                    Text("Academic prototype · uses a demo account")
                        .font(.subheadline)
                        .foregroundStyle(Theme.textSecondary)
                }

                Button { showHelp = true } label: {
                    Label("Need help logging in?", systemImage: "info.circle")
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(Theme.textPrimary)
                }
            }
            .padding(.horizontal, 28)
            .padding(.top, Theme.headerHeight + 36)
            .frame(maxHeight: .infinity, alignment: .top)
        }
        .waveHeader()
        .background(.white)
        .fullScreenCover(isPresented: $app.showSignIn) {
            SignInFlow()
                .environment(app)
        }
        .alert("Need help logging in?", isPresented: $showHelp) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("This prototype uses a demo account: ID \(AppState.demoID), password \(AppState.demoPassword). For help with a real SJSU account, contact the IT Service Desk at 408-924-1530.")
        }
    }
}

/// Campus photo at the bottom of the launch screen. Add an image named
/// "CampusPhoto" to Assets to use a real photo.
private struct CampusPhoto: View {
    var body: some View {
        Group {
            if let photo = Image(asset: "CampusPhoto") {
                photo
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack(alignment: .bottom) {
                    LinearGradient(colors: [Color(hex: 0xCFE3F7), Theme.gold.opacity(0.35)],
                                   startPoint: .top, endPoint: .bottom)
                    Image(systemName: "building.columns.fill")
                        .font(.system(size: 130))
                        .foregroundStyle(Theme.blue.opacity(0.18))
                        .padding(.bottom, 50)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .clipped()
        .mask {
            LinearGradient(colors: [.clear, .black, .black], startPoint: .top, endPoint: .bottom)
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    LaunchView()
        .environment(AppState())
}
