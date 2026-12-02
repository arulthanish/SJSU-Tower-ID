//
//  TowerCardView.swift
//  TowerID
//
//  The gold Tower Card. Tap it to flip to Emergency Contacts.
//
//  Figma images (add to Assets with these exact names):
//    "Photo-<SJSU ID>" – each student's ID photo, e.g. "Photo-999999999"
//                        (no photo for that ID → a plain person icon)
//    "TowerCardArt"  – the gold Tower Hall drawing on the right of the card
//

import SwiftUI
import UIKit

struct TowerCardView: View {
    let student: Student?
    /// Taller card (Figma shape ≈ 1.73 : 1), height follows the screen width.
    var height: CGFloat = TowerCardView.figmaHeight

    static var figmaHeight: CGFloat {
        let w = (UIApplication.shared.connectedScenes.first as? UIWindowScene)?
            .screen.bounds.width ?? 402
        return ((w - 48) / 1.73).rounded()
    }
    /// Smaller, non-flipping version (Wallet "Added" screen in the Figma).
    var compact = false
    /// false = card can't be tapped to flip, and the ↺ icon is hidden.
    var canFlip = true
    @State private var flipped = false

    var body: some View {
        if compact {
            // Figma "Added to Wallet" card: designed at 287 × 163, shown 196 wide.
            compactFront
                .frame(width: 287, height: 163)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .scaleEffect(196.0 / 287.0)
                .frame(width: 196, height: 163 * 196.0 / 287.0)
                .shadow(color: .black.opacity(0.15), radius: 5, y: 3)
                .accessibilityElement(children: .combine)
        } else if !canFlip {
            front
                .frame(height: height)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .shadow(color: .black.opacity(0.18), radius: 8, y: 4)
                .accessibilityElement(children: .combine)
        } else {
            flippable
        }
    }

    private var flippable: some View {
        ZStack {
            front
                .opacity(flipped ? 0 : 1)
            back
                .opacity(flipped ? 1 : 0)
                .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
        }
        .frame(height: height)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .rotation3DEffect(.degrees(flipped ? 180 : 0), axis: (x: 0, y: 1, z: 0))
        .shadow(color: .black.opacity(0.18), radius: 8, y: 4)
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.5)) { flipped.toggle() }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(flipped ? "Shows your Tower Card" : "Shows emergency contacts")
    }

    // MARK: Sizes (normal card vs compact Figma card)

    private var cardH: CGFloat { compact ? 196 : height }
    // Figma proportions (fractions of the card height)
    private var band: CGFloat { (cardH * 0.22).rounded() }        // blue bar
    private var titleSize: CGFloat { (cardH * 0.125).rounded() }  // "Tower Card"
    private var sjsuSize: CGFloat { (cardH * 0.125).rounded() }   // "SJSU"
    private var nameSize: CGFloat { (cardH * 0.075).rounded() }
    private var lineSize: CGFloat { (cardH * 0.065).rounded() }
    private var photoSize: CGFloat { (cardH * 0.41).rounded() }
    private var inset: CGFloat { (cardH * 0.065).rounded() }      // left margin

    // MARK: Compact front (matches the Figma card on the Wallet screen)

    private var compactFront: some View {
        VStack(spacing: 0) {
            Text("Tower Card")
                .font(Theme.serif(18))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity, minHeight: 38, maxHeight: 38, alignment: .leading)
                .background(Theme.cardBlue)
            Theme.cardGold
        }
        .overlay(alignment: .trailing) {
            if hasAsset("TowerCardArt") {
                Image("TowerCardArt")
                    .resizable()
                    .scaledToFit()
                    .frame(height: 163)
                    .offset(x: 163 * 0.03, y: 163 * 0.035)
                    .accessibilityHidden(true)
            }
        }
        .overlay(alignment: .topTrailing) {
            Text("SJSU")
                .font(Theme.serif(19))
                .foregroundStyle(Theme.cardBlue)
                .padding(.trailing, 18)
                .padding(.top, 38 + 18)
        }
        // Photo with name, role and ID right underneath it
        .overlay(alignment: .topLeading) {
            VStack(alignment: .leading, spacing: 0) {
                photoView(size: 66, radius: 8, border: 2)
                    .padding(.bottom, 5)
                Text(student?.fullName ?? " ").font(.system(size: 11, weight: .bold))
                Text(student?.role ?? " ").font(.system(size: 8.5))
                Text(student?.sjsuID ?? " ").font(.system(size: 8.5))
            }
            .foregroundStyle(Theme.textPrimary)
            .padding(.leading, 13)
            .padding(.top, 38 + 9)
        }
    }

    // MARK: Front

    /// Layers in the same order as the Figma "front" group (back to front):
    /// gold background → blue band → text → Tower Hall art → photo.
    private var front: some View {
        VStack(spacing: 0) {
            Text("Tower Card")
                .font(Theme.serif(titleSize))
                .foregroundStyle(.white)
                .padding(.horizontal, inset)
                .frame(maxWidth: .infinity, minHeight: band, maxHeight: band, alignment: .leading)
                .background(Theme.cardBlue)
            Theme.cardGold
        }
        // "SJSU" (top right, just under the band)
        .overlay(alignment: .topTrailing) {
            Text("SJSU")
                .font(Theme.serif(sjsuSize))
                .foregroundStyle(Theme.cardBlue)
                .padding(.trailing, cardH * 0.1)
                .padding(.top, band + cardH * 0.06)
        }
        // Tower Hall art: sits on the bottom of the card, right side, rising over the band
        .overlay(alignment: .bottomTrailing) {
            if hasAsset("TowerCardArt") {
                Image("TowerCardArt")
                    .resizable()
                    .scaledToFit()
                    .frame(height: cardH * 0.95)
                    // Sit right on the bottom edge (the PNG has a little empty space
                    // under the drawing) and nudged to the right, like the Figma.
                    .offset(x: cardH * 0.03, y: cardH * 0.035)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
        // Photo with name, role and ID right under it (top left, on top of everything)
        .overlay(alignment: .topLeading) {
            VStack(alignment: .leading, spacing: 0) {
                photo
                    .padding(.bottom, cardH * 0.035)
                Text(student?.fullName ?? " ").font(.system(size: nameSize, weight: .bold))
                Text(student?.role ?? " ").font(.system(size: lineSize))
                Text(student?.sjsuID ?? " ").font(.system(size: lineSize))
            }
            .foregroundStyle(Theme.textPrimary)
            .padding(.leading, inset)
            .padding(.top, band + cardH * 0.045)
        }
        // Flip icon (bottom right) — not shown on the compact card
        .overlay(alignment: .bottomTrailing) {
            if !compact && canFlip {
            Image(systemName: "arrow.counterclockwise")
                .font(.system(size: 20, weight: .regular))
                .foregroundStyle(Theme.textPrimary)
                .padding(.trailing, 12)
                .padding(.bottom, 10)
                .accessibilityHidden(true)
            }
        }
    }

    /// Each signed-in student gets their own photo: "Photo-<SJSU ID>".
    /// The old "StudentPhoto" is only used for the sample student 012345678.
    private var photoAssetName: String? {
        guard let id = student?.sjsuID, !id.isEmpty else { return nil }
        if hasAsset("Photo-\(id)") { return "Photo-\(id)" }
        if id == "012345678", hasAsset("StudentPhoto") { return "StudentPhoto" }
        return nil
    }

    private var photo: some View {
        photoView(size: photoSize, radius: 10, border: 3)
    }

    private func photoView(size: CGFloat, radius: CGFloat, border: CGFloat) -> some View {
        Group {
            if let name = photoAssetName {
                Image(name)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    Color(hex: 0xF3E2C0)
                    Image(systemName: "person.fill")
                        .font(.system(size: 34))
                        .foregroundStyle(Color(hex: 0xA07A2C))
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: radius))
        .overlay(RoundedRectangle(cornerRadius: radius).stroke(.white, lineWidth: border))
        .accessibilityHidden(true)
    }

    // MARK: Back (Emergency Contacts)

    private var back: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("Emergency Contacts")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .frame(maxWidth: .infinity, minHeight: 43, maxHeight: 43, alignment: .leading)
                .background(Theme.cardBlue)

            VStack(alignment: .leading, spacing: 8) {
                contact("988 Suicide & Crisis Lifeline", "Call or text 988")
                contact("Crisis Text Line", "Text HOME to 741741")
                contact("University Police Department", "On campus emergency: 408-924-2222")
            }
            .padding(14)

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Theme.cardGold)
    }

    private func contact(_ name: String, _ detail: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(name).font(.system(size: 13, weight: .bold))
            Text(detail).font(.system(size: 12))
        }
        .foregroundStyle(Theme.textPrimary)
    }
}
