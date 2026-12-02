//
//  Theme.swift
//  TowerID
//
//  SJSU colors (sampled from the Figma design), fonts and button styles.
//

import SwiftUI

extension Color {
    /// Color from a hex number, e.g. Color(hex: 0x22549D)
    init(hex: UInt32) {
        self.init(red:   Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue:  Double(hex & 0xFF) / 255)
    }
}

enum Theme {
    // Exact colors from the Figma Home screen
    static let blue        = Color(hex: 0x22549D)   // header + Tower Card band
    static let gold        = Color(hex: 0xDCAA44)   // Tower Card
    static let cardBlue    = Color(hex: 0x0055A2)   // Figma: header + Tower Card band
    static let cardGold    = Color(hex: 0xE5A823)   // Figma: Tower Card yellow
    static let navy        = Color(hex: 0x163A6D)   // "Spartan!", ID Status
    static let success     = Color(hex: 0x4CA154)   // ID Status dot
    static let rowFill     = Color(hex: 0xF2F7FE)
    static let rowBorder   = Color(hex: 0xE8EBF0)
    static let walletBlue  = Color(hex: 0x1677FF)   // Wallet flow buttons

    static let textPrimary   = Color(hex: 0x1C1C1E)
    static let textSecondary = Color(hex: 0x5F6672)
    static let greeting      = Color(hex: 0x4A4A4A)
    static let goldFill      = Color(hex: 0xFBF3E1)
    static let tabSelected   = Color(hex: 0xF0F0F2)

    static let headerHeight: CGFloat = 200

    /// Serif font for titles ("Tower ID", "Spartan!", "Tower Card").
    static func serif(_ size: CGFloat) -> Font {
        .system(size: size, design: .serif)
    }
}

/// Is there an image with this name in Assets?
func hasAsset(_ name: String) -> Bool {
    UIImage(named: name) != nil
}

/// Solid rounded button (Sign In, Close, Continue, Manage on GET).
struct FilledButtonStyle: ButtonStyle {
    var color: Color = Theme.blue
    var capsule = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(color.opacity(configuration.isPressed ? 0.8 : 1),
                        in: RoundedRectangle(cornerRadius: capsule ? 26 : 10))
    }
}

/// White button with a grey outline (Done, Disagree).
struct OutlineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(Theme.textPrimary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 14)
            .background(Color.white.opacity(configuration.isPressed ? 0.85 : 1), in: Capsule())
            .overlay(Capsule().stroke(Color(white: 0.8)))
    }
}

