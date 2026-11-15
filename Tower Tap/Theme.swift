import SwiftUI

extension Color {
    /// Color from a hex value, e.g. `Color(hex: 0x0055A2)`.
    init(hex: UInt32) {
        self.init(red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255)
    }
}

/// Colors, fonts and sizes from the Tower ID design.
enum Theme {
    static let blue = Color(hex: 0x0055A2)          // SJSU blue
    static let blueDark = Color(hex: 0x003A70)
    static let navy = Color(hex: 0x0B2E5C)          // titles
    static let gold = Color(hex: 0xE5A823)          // SJSU gold
    static let cardGold = Color(hex: 0xE8B13A)
    static let systemBlue = Color(hex: 0x0A7AFF)    // Apple Wallet screens
    static let textPrimary = Color(hex: 0x1C1C1E)
    static let textSecondary = Color(hex: 0x6B7280)
    static let rowFill = Color(hex: 0xEEF3FA)
    static let rowStroke = Color(hex: 0xDCE4EF)
    static let grayFill = Color(hex: 0xF2F2F7)
    static let fieldStroke = Color(hex: 0xC7CCD4)
    static let green = Color(hex: 0x1E9E4A)
    static let red = Color(hex: 0xD93025)
    static let orange = Color(hex: 0xE08A1E)
    static let teal = Color(hex: 0x1593B5)

    static let headerGradient = LinearGradient(colors: [blue, blueDark],
                                               startPoint: .topTrailing,
                                               endPoint: .bottomLeading)

    /// Height of the blue header below the status bar.
    static let headerHeight: CGFloat = 112
    /// Where tab content starts, just under the wave.
    static let contentTop: CGFloat = headerHeight - 22
    /// Space left under tab content so the bottom bar never covers it.
    static let bottomBarClearance: CGFloat = 110

    static func serif(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .serif)
    }
}

extension TowerIDStatus {
    var tint: Color {
        switch self {
        case .active: Theme.green
        case .expired: Theme.orange
        case .suspended: Theme.red
        }
    }
}

extension IssueKind {
    var tint: Color {
        switch self {
        case .towerID: Theme.blue
        case .wallet: Theme.textSecondary
        case .campusAccess: Theme.orange
        case .other: Theme.teal
        }
    }
}

// MARK: - Buttons

/// `.buttonStyle(.pill)` for blue buttons, or `.pill(.wallet)` etc. for the others.
struct PillButtonStyle: ButtonStyle {
    enum Kind {
        case primary    // SJSU blue pill: Close, Submit
        case system     // iOS blue pill: Wallet screens
        case outline    // white pill: Disagree, Done
        case wallet     // black: Add to Apple Wallet
        case signIn     // large blue: Sign in with SJSU
    }

    var kind: Kind = .primary

    func makeBody(configuration: Configuration) -> some View {
        PillButtonBody(configuration: configuration, kind: kind)
    }
}

extension ButtonStyle where Self == PillButtonStyle {
    static var pill: PillButtonStyle { PillButtonStyle() }
    static func pill(_ kind: PillButtonStyle.Kind) -> PillButtonStyle { PillButtonStyle(kind: kind) }
}

private struct PillButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let kind: PillButtonStyle.Kind
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: isBlock ? 12 : height / 2, style: .continuous)

        configuration.label
            .font(.headline)
            .foregroundStyle(kind == .outline ? Theme.textPrimary : Color.white)
            .frame(maxWidth: .infinity, minHeight: height)
            .background(fill, in: shape)
            .overlay {
                if kind == .outline { shape.stroke(Theme.fieldStroke) }
            }
            .opacity(isEnabled ? 1 : 0.45)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }

    private var isBlock: Bool { kind == .wallet || kind == .signIn }
    private var height: CGFloat { kind == .signIn ? 58 : 50 }

    private var fill: Color {
        switch kind {
        case .primary, .signIn: Theme.blue
        case .system: Theme.systemBlue
        case .outline: Color.white
        case .wallet: Color.black
        }
    }
}

// MARK: - Shared styles

extension View {
    /// Light blue rounded box used for list rows and the ID Status row.
    func rowCard() -> some View {
        padding(.horizontal, 16)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.rowFill, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 12, style: .continuous).stroke(Theme.rowStroke)
            }
    }

    /// White box with a grey border, for text fields and pickers.
    func fieldStyle() -> some View {
        background(Color.white, in: RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8).stroke(Theme.fieldStroke)
            }
    }
}
