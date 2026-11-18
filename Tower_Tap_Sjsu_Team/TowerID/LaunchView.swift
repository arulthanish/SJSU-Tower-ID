//
//  LaunchView.swift
//  TowerID
//
//  Figma screen 1: "Tower ID — Campus access made simple".
//  The sign-in and Duo screens after this are Okta's own pages (Step 2).
//

import SwiftUI

struct LaunchView: View {
    @Environment(AppState.self) private var app
    @State private var showHelp = false
    @State private var signingIn = false

    var body: some View {
        VStack(spacing: 0) {
            SJSUHeader()

            VStack(spacing: 6) {
                TwoToneTitle(lead: "Tower", accent: "ID", size: 52)
                Text("Campus access made simple")
                    .font(Theme.serif(20))
                    .foregroundStyle(Theme.textPrimary)
            }
            .padding(.top, 16)

            Button {
                signingIn = true
                Task {
                    await app.signIn()
                    signingIn = false
                }
            } label: {
                HStack(spacing: 12) {
                    if signingIn {
                        ProgressView().tint(.white)
                    } else {
                        Image(systemName: "building.columns.fill")
                    }
                    Text("Sign in with SJSU")
                }
                .font(Theme.serif(20))
            }
            .buttonStyle(FilledButtonStyle(capsule: false))
            .disabled(signingIn)
            .padding(.horizontal, 28)
            .padding(.top, 28)

            Text("You'll be redirected to SJSU's\nsecure sign-in (Okta)")
                .font(.footnote)
                .multilineTextAlignment(.center)
                .foregroundStyle(Theme.textSecondary)
                .padding(.top, 14)

            Button {
                showHelp = true
            } label: {
                Label("Need help logging in?", systemImage: "info.circle")
                    .font(.footnote.weight(.medium))
                    .foregroundStyle(Theme.textPrimary)
                    .frame(minHeight: 44)
            }
            .padding(.top, 20)

            // Tower Hall photo fills the rest of the page (no big empty gap).
            // It's drawn inside a flexible box so it can never push the rest of
            // the page sideways. Aligned to the right so the building shows fully,
            // with the left ~20% of the photo trimmed off (like the Figma).
            Color.clear
                .frame(minHeight: 300, maxHeight: .infinity)
                .frame(maxWidth: .infinity)
                .overlay(alignment: .bottomTrailing) {
                    GeometryReader { geo in
                        let size = UIImage(named: "TowerHall")?.size ?? CGSize(width: 1, height: 1)
                        let aspect = size.width / max(size.height, 1)
                        // Wide enough that only the right 80% of the photo is visible,
                        // and tall enough to fill the space.
                        let w = max(geo.size.width / 0.8, geo.size.height * aspect)
                        Image("TowerHall")
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: w, height: w / aspect)
                            .frame(width: geo.size.width, height: geo.size.height,
                                   alignment: .bottomTrailing)
                    }
                }
                .clipped()
                .padding(.top, 8)
                // Soft white fade at the top so the photo blends into the page (Figma).
                .overlay(alignment: .top) {
                    LinearGradient(stops: [
                        .init(color: .white, location: 0),
                        .init(color: .white.opacity(0.85), location: 0.25),
                        .init(color: .white.opacity(0), location: 1)
                    ], startPoint: .top, endPoint: .bottom)
                    .frame(height: 150)
                }
                .accessibilityHidden(true)
        }
        .ignoresSafeArea(edges: [.top, .bottom])
        .background(Color.white)
        .alert("Need help logging in?", isPresented: $showHelp) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Use your SJSU ID number and SJSUOne password. For help, contact the SJSU IT Service Desk at 408-924-1530.")
        }
    }
}

#Preview {
    LaunchView().environment(AppState())
}
