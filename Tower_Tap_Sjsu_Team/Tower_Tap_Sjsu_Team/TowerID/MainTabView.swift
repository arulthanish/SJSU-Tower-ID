//
//  MainTabView.swift
//  TowerID
//
//  The signed-in app: Home or Report Issue, the 4-button bottom bar,
//  full-screen Gold Points and QR, and the issue pop-ups on top.
//

import SwiftUI

struct MainTabView: View {
    @Environment(AppState.self) private var app
    @State private var showGoldPoints = false
    @State private var showQR = false

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch app.tab {
                case .home:   HomeView()
                case .report: ReportIssueView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            BottomBar(onGoldPoints: { showGoldPoints = true },
                      onQR: { showQR = true })
        }
        .background(Color.white)
        .fullScreenCover(isPresented: $showGoldPoints) {
            GoldPointsView().environment(app)
        }
        .fullScreenCover(isPresented: $showQR) {
            QRCodeView().environment(app)
        }
        .overlay {
            if let kind = app.activeIssue {
                ZStack {
                    Color.black.opacity(0.4)
                        .ignoresSafeArea()
                        .onTapGesture { app.activeIssue = nil }
                    IssueModal(kind: kind)
                        .padding(.horizontal, 24)
                        .transition(.scale(scale: 0.95).combined(with: .opacity))
                }
            }
        }
        .animation(.easeOut(duration: 0.2), value: app.activeIssue)
    }
}

/// Home · Gold Points · Report Issue · QR
struct BottomBar: View {
    @Environment(AppState.self) private var app
    let onGoldPoints: () -> Void
    let onQR: () -> Void

    var body: some View {
        HStack(spacing: 4) {
            tab("Home", selected: app.tab == .home) {
                Image(systemName: "house.fill").foregroundStyle(Color(hex: 0x2F6BC9))
            } action: {
                app.tab = .home
            }
            tab("Gold Points", selected: false) {
                // Figma coin icon if added to Assets as "GoldPointsIcon"
                if hasAsset("GoldPointsIcon") {
                    Image("GoldPointsIcon").resizable().scaledToFit().frame(width: 24, height: 24)
                } else {
                    Image(systemName: "dollarsign.circle.fill").foregroundStyle(Theme.gold)
                }
            } action: {
                onGoldPoints()
            }
            tab("Report Issue", selected: app.tab == .report) {
                Image(systemName: "exclamationmark.triangle").foregroundStyle(Color(hex: 0xD93A2B))
            } action: {
                app.tab = .report
            }
            tab("QR", selected: false) {
                Image(systemName: "qrcode").foregroundStyle(Color(hex: 0x8A8F98))
            } action: {
                onQR()
            }
        }
        .padding(6)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 22))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(Color(hex: 0xE3E4E8)))
        .shadow(color: .black.opacity(0.06), radius: 8, y: 2)
        .padding(.horizontal, 16)
        .padding(.bottom, 4)
    }

    private func tab<Icon: View>(_ title: String, selected: Bool,
                                 @ViewBuilder icon: () -> Icon,
                                 action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                icon()
                    .font(.system(size: 20))
                    .frame(height: 24)
                Text(title)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(selected ? Color(hex: 0x2F6BC9) : Color(hex: 0x555A63))
            }
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(selected ? Theme.tabSelected : .clear, in: RoundedRectangle(cornerRadius: 18))
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

#Preview {
    let app = AppState()
    return MainTabView()
        .environment(app)
        .task { await app.signIn() }
}
