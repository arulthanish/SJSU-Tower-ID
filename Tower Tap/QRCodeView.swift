import SwiftUI

/// Full-screen QR code: a backup way to verify the student when there's
/// no card reader. The code never changes.
struct QRCodeScreen: View {
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 28) {
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "arrow.left")
                        .font(.title2)
                        .foregroundStyle(Theme.textPrimary)
                }
                .accessibilityLabel("Back")
                Spacer()
            }

            Spacer()

            QRCodeImage(text: app.qrPayload)
                .frame(width: 200, height: 200)
                .padding(16)
                .overlay { ScanCorners() }
                .padding(16)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .shadow(color: .black.opacity(0.1), radius: 12, y: 4)

            VStack(spacing: 6) {
                Text("QR Code")
                    .font(.title.bold())
                    .foregroundStyle(Theme.blue)
                Text("Present this code to a QR Reader")
                    .foregroundStyle(Theme.textSecondary)
            }

            Spacer()
            Spacer()
        }
        .padding(24)
        .background(Color.white)
    }
}

/// Blue corner brackets around the QR code.
private struct ScanCorners: View {
    var length: CGFloat = 30

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let l = length
            Path { p in
                p.move(to: CGPoint(x: 0, y: l))
                p.addLine(to: .zero)
                p.addLine(to: CGPoint(x: l, y: 0))

                p.move(to: CGPoint(x: w - l, y: 0))
                p.addLine(to: CGPoint(x: w, y: 0))
                p.addLine(to: CGPoint(x: w, y: l))

                p.move(to: CGPoint(x: w, y: h - l))
                p.addLine(to: CGPoint(x: w, y: h))
                p.addLine(to: CGPoint(x: w - l, y: h))

                p.move(to: CGPoint(x: l, y: h))
                p.addLine(to: CGPoint(x: 0, y: h))
                p.addLine(to: CGPoint(x: 0, y: h - l))
            }
            .stroke(Theme.blue, style: StrokeStyle(lineWidth: 5, lineCap: .round, lineJoin: .round))
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    QRCodeScreen()
        .environment(AppState())
}
