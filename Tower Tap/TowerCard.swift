import SwiftUI

/// Tower Card. Front: photo and ID. Back: emergency contacts.
/// Each side turns half a rotation, so they swap places as the card flips.
struct TowerCard: View {
    let isFlipped: Bool

    var body: some View {
        ZStack {
            CardSide(title: "Tower Card", titleFont: Theme.serif(24)) {
                CardFront()
            }
            .opacity(isFlipped ? 0 : 1)
            .rotation3DEffect(.degrees(isFlipped ? 180 : 0), axis: (x: 0, y: 1, z: 0))

            CardSide(title: "Emergency Contacts", titleFont: .system(size: 18, weight: .semibold)) {
                CardBack()
            }
            .opacity(isFlipped ? 1 : 0)
            .rotation3DEffect(.degrees(isFlipped ? 0 : -180), axis: (x: 0, y: 1, z: 0))
        }
        .frame(height: 210)
        .shadow(color: .black.opacity(0.18), radius: 10, y: 5)
        .contentShape(Rectangle())
    }
}

/// Blue title band over the gold card body, with the flip icon in the corner.
private struct CardSide<Content: View>: View {
    let title: String
    let titleFont: Font
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 0) {
            Text(title)
                .font(titleFont)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .padding(.horizontal, 14)
                .background(Theme.blue)

            content
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .background(Theme.cardGold)
                .overlay(alignment: .bottomTrailing) {
                    Image(systemName: "arrow.counterclockwise")
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(Theme.navy)
                        .padding(12)
                        .accessibilityHidden(true)
                }
        }
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

private struct CardFront: View {
    @Environment(AppState.self) private var app

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 1) {
                StudentPhoto()
                    .padding(.bottom, 8)
                Text(app.student.fullName)
                    .font(.system(size: 16, weight: .semibold))
                Text(app.student.role)
                    .font(.system(size: 14))
                Text(app.student.studentID)
                    .font(.system(size: 14).monospacedDigit())
            }
            Spacer()
            Text("SJSU")
                .font(Theme.serif(28, weight: .semibold))
        }
        .foregroundStyle(Theme.navy)
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background { TowerArt() }
        .clipped()
    }
}

private struct CardBack: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach(EmergencyContact.all) { contact in
                VStack(alignment: .leading, spacing: 1) {
                    Text(contact.name)
                        .font(.system(size: 15, weight: .semibold))
                    Link(contact.detail, destination: contact.url)
                        .font(.system(size: 13))
                }
            }
        }
        .foregroundStyle(Theme.navy)
        .tint(Theme.navy)
        .padding(14)
    }
}

/// Student photo. Add an image named "StudentPhoto" to Assets to use a real one.
struct StudentPhoto: View {
    var body: some View {
        Group {
            if let photo = Image(asset: "StudentPhoto") {
                photo
                    .resizable()
                    .scaledToFill()
            } else {
                Image(systemName: "person.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(Theme.blue.opacity(0.5))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color.white)
            }
        }
        .frame(width: 70, height: 76)
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 8, style: .continuous).stroke(.white, lineWidth: 3)
        }
        .accessibilityLabel("Student photo")
    }
}

/// Tower drawing behind the card front. Add an image named "TowerArt" to Assets to use one.
private struct TowerArt: View {
    var body: some View {
        if let art = Image(asset: "TowerArt") {
            art
                .resizable()
                .scaledToFill()
        } else {
            Image(systemName: "building.columns.fill")
                .font(.system(size: 120))
                .foregroundStyle(.white.opacity(0.22))
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .offset(x: -40, y: 14)
        }
    }
}

/// Smaller copy of the card front, for the Wallet screens.
struct MiniTowerCard: View {
    var scale: CGFloat = 0.55

    var body: some View {
        TowerCard(isFlipped: false)
            .frame(width: 340)
            .scaleEffect(scale)
            .frame(width: 340 * scale, height: 210 * scale)
            .allowsHitTesting(false)
    }
}

#Preview {
    TowerCard(isFlipped: false)
        .padding()
        .environment(AppState())
}
