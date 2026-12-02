//
//  HomeView.swift
//  TowerID
//
//  "Good morning, Spartan!" with the Tower Card, ID status, barcode
//  and the Apple / Google Wallet buttons. Sizes match the Figma Home screen.
//
//  Figma image (optional, Assets): "GoogleG" – the colored Google "G"
//

import SwiftUI

struct HomeView: View {
    @Environment(AppState.self) private var app
    @State private var showAppleWallet = false
    @State private var showGoogleInfo = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                SJSUHeader()
                    // Long-press the blue header to sign out
                    // (to switch test students during the demo).
                    .contextMenu {
                        Button("Sign out", systemImage: "rectangle.portrait.and.arrow.right",
                               role: .destructive) {
                            Task { await app.signOut() }
                        }
                    }

                VStack(alignment: .leading, spacing: 0) {
                    Text("\(greeting),")
                        .font(.system(size: 18))
                        .foregroundStyle(Theme.greeting)
                    Text("Spartan!")
                        .font(Theme.serif(32))
                        .foregroundStyle(Theme.navy)
                        .padding(.bottom, 12)

                    TowerCardView(student: app.student)
                        .padding(.bottom, 30)

                    IDStatusRow(status: app.student?.idStatus ?? "Loading…")
                        .padding(.bottom, 17)

                    BarcodeView(value: app.student?.sjsuID ?? "000000000")
                        .frame(height: 51)
                        .padding(.horizontal, 7)
                        .padding(.bottom, 30)

                    VStack(spacing: 13) {
                        walletButton("Add to Apple Wallet") {
                            Image(systemName: "apple.logo").font(.system(size: 22))
                        } action: {
                            showAppleWallet = true
                        }

                        walletButton("Add to Google Wallet") {
                            if hasAsset("GoogleG") {
                                Image("GoogleG").resizable().scaledToFit().frame(width: 22, height: 22)
                            } else {
                                Image(systemName: "g.circle.fill").font(.system(size: 20))
                            }
                        } action: {
                            showGoogleInfo = true
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, -9)    // greeting sits just under the wave, as in Figma
            }
            .padding(.bottom, 110)    // room for the bottom bar
        }
        .scrollIndicators(.hidden)
        .ignoresSafeArea(edges: .top)
        .fullScreenCover(isPresented: $showAppleWallet) {
            WalletFlowView().environment(app)
        }
        .alert("Google Wallet", isPresented: $showGoogleInfo) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Google Wallet is for Android phones. The Android version of Tower ID would add your card there through SJSU's card provider.")
        }
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        switch hour {
        case ..<12: return "Good morning"
        case ..<17: return "Good afternoon"
        default:    return "Good evening"
        }
    }

    /// Black button with the logo on the left and the title centered.
    private func walletButton<Icon: View>(_ title: String,
                                          @ViewBuilder icon: () -> Icon,
                                          action: @escaping () -> Void) -> some View {
        Button(action: action) {
            ZStack {
                Text(title)
                    .font(.system(size: 17, weight: .semibold))
                HStack {
                    icon()
                        .frame(width: 28)
                        .padding(.leading, 51)
                    Spacer()
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(Color.black, in: RoundedRectangle(cornerRadius: 10))
        }
    }
}
