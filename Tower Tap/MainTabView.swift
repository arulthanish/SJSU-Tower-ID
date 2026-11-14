import SwiftUI

/// Signed-in app: Home and Report Issue tabs, plus a QR button
/// that opens the QR code full screen.
struct MainTabView: View {
    @Environment(AppState.self) private var app

    var body: some View {
        @Bindable var app = app

        ZStack(alignment: .bottom) {
            Group {
                switch app.selectedTab {
                case .home: HomeView()
                case .reportIssue: ReportIssueView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            BottomBar()
                .padding(.horizontal, 16)
                .padding(.bottom, 4)
        }
        .ignoresSafeArea(.keyboard)
        .overlay { IssueModalOverlay() }
        .animation(.easeOut(duration: 0.2), value: app.activeIssue)
        .sheet(isPresented: $app.showWallet) {
            WalletFlowView(start: app.isInWallet ? .pass : .details)
                .environment(app)
        }
        .fullScreenCover(isPresented: $app.showQRCode) {
            QRCodeScreen()
                .environment(app)
        }
    }
}

private struct BottomBar: View {
    @Environment(AppState.self) private var app

    var body: some View {
        HStack(spacing: 0) {
            BarItem(title: "Home", icon: "house.fill", iconTint: Theme.blue,
                    isSelected: app.selectedTab == .home) {
                app.selectedTab = .home
            }
            BarItem(title: "Report Issue", icon: "exclamationmark.triangle", iconTint: Theme.red,
                    isSelected: app.selectedTab == .reportIssue) {
                app.selectedTab = .reportIssue
            }
            BarItem(title: "QR", icon: "qrcode", iconTint: Theme.textPrimary,
                    isSelected: false) {
                app.showQRCode = true
            }
        }
        .padding(6)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .shadow(color: .black.opacity(0.1), radius: 12, y: 2)
    }
}

private struct BarItem: View {
    let title: String
    let icon: String
    let iconTint: Color
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button { action() } label: {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundStyle(iconTint)
                Text(title)
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(isSelected ? Theme.blue : Theme.textSecondary)
            }
            .frame(maxWidth: .infinity, minHeight: 52)
            .background {
                if isSelected { Capsule().fill(Theme.rowFill) }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    MainTabView()
        .environment(AppState())
}
