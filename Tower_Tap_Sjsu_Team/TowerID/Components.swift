//
//  Components.swift
//  TowerID
//
//  Small pieces reused across screens.
//
//  Figma images used here (add to Assets with these exact names):
//    "SJSUWordmark"   – white SJSU | SAN JOSÉ STATE UNIVERSITY logo
//    "HeaderSpartan"  – the faint Spartan watermark on the right of the header
//

import SwiftUI

/// The header's curved bottom, traced from the Figma header:
/// the white rises to a crest on the left (about 23% across),
/// then the blue sweeps down to its lowest point near the right edge.
struct WaveShape: Shape {
    func path(in rect: CGRect) -> Path {
        let w = rect.width, h = rect.height
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x * w, y: y * h) }

        var p = Path()
        p.move(to: pt(0, 0))
        p.addLine(to: pt(1, 0))
        p.addLine(to: pt(1, 0.98))                       // right edge
        p.addCurve(to: pt(0.23, 0.73),                   // crest of the white bump
                   control1: pt(0.86, 1.07),
                   control2: pt(0.52, 0.74))
        p.addCurve(to: pt(0, 0.81),                      // left edge
                   control1: pt(0.12, 0.73),
                   control2: pt(0.05, 0.77))
        p.closeSubpath()
        return p
    }
}

/// Text version of the wordmark, used only if "SJSUWordmark" isn't in Assets.
struct SJSUWordmark: View {
    var body: some View {
        HStack(spacing: 8) {
            Text("SJSU").font(.system(size: 38, weight: .semibold, design: .serif))
            Rectangle().frame(width: 1.5, height: 36)
            VStack(alignment: .leading, spacing: 0) {
                Text("SAN JOSÉ STATE")
                Text("UNIVERSITY")
            }
            .font(.system(size: 13, design: .serif))
        }
        .foregroundStyle(.white)
    }
}

/// Blue wave header with the SJSU wordmark (Launch, Home, Report Issue).
struct SJSUHeader: View {
    var height: CGFloat = Theme.headerHeight

    var body: some View {
        ZStack(alignment: .topLeading) {
            WaveShape().fill(Theme.cardBlue)

            if hasAsset("HeaderSpartan") {
                Image("HeaderSpartan")
                    .resizable()
                    .scaledToFit()
                    .frame(height: height * 0.84)
                    .padding(.top, height * 0.10)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                    .clipShape(WaveShape())
                    .accessibilityHidden(true)
            }

            Group {
                if hasAsset("SJSUWordmark") {
                    Image("SJSUWordmark")
                        .resizable()
                        .scaledToFit()
                        .frame(height: 50)
                } else {
                    SJSUWordmark()
                }
            }
            .padding(.leading, 38)
            .padding(.top, height * 0.35)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("San José State University")
        }
        .frame(height: height)
        .frame(maxWidth: .infinity)
        .clipped()
        // Extra blue above the header, so pulling the page down never shows white.
        .background(alignment: .top) {
            Theme.cardBlue
                .frame(height: 1000)
                .offset(y: -1000)
        }
    }
}

/// Title in two colors, e.g. "Tower ID", "Report an Issue", "Gold Points".
struct TwoToneTitle: View {
    let lead: String
    let accent: String
    var size: CGFloat = 44

    var body: some View {
        Text("\(Text(lead).foregroundStyle(Theme.blue)) \(Text(accent).foregroundStyle(Theme.gold))")
            .font(Theme.serif(size))
    }
}

/// The ← arrow at the top of Gold Points and QR Code.
struct BackButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "arrow.left")
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(Theme.textPrimary)
                .frame(width: 44, height: 44)
        }
        .accessibilityLabel("Back")
    }
}

/// "● ID Status · Active"
struct IDStatusRow: View {
    let status: String

    var body: some View {
        HStack(spacing: 18) {
            Circle()
                .fill(status == "Active" ? Theme.success : .orange)
                .frame(width: 14, height: 14)
            VStack(alignment: .leading, spacing: 1) {
                Text("ID Status")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(Theme.navy)
                Text(status)
                    .font(.system(size: 12))
                    .foregroundStyle(Color(hex: 0x6C727F))
            }
            Spacer()
        }
        .padding(.horizontal, 22)
        .frame(height: 58)
        .background(Theme.rowFill, in: RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Theme.rowBorder))
        .accessibilityElement(children: .combine)
    }
}
