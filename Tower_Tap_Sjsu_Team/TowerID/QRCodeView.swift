//
//  QRCodeView.swift
//  TowerID
//
//  Full-screen QR code. Backup way to show student status when there's
//  no card reader. (Step 4 makes this code expire every 30 seconds.)
//  Sizes and spacing measured from the Figma frame.
//

import SwiftUI

struct QRCodeView: View {
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss

    private let bracketBlue = Color(hex: 0x1F4FC4)

    var body: some View {
        SheetScaffold {
            VStack(spacing: 0) {
                HStack {
                    BackButton { dismiss() }
                    Spacer()
                }
                .padding(.leading, 13)
                .padding(.top, 56)

                // QR card
                ZStack {
                    if let image = qrImage {
                        Image(uiImage: image)
                            .interpolation(.none)
                            .resizable()
                            .frame(width: 180, height: 180)
                            .accessibilityLabel("Your Tower ID QR code")
                    }
                    CornerBrackets()
                        .stroke(bracketBlue, style: StrokeStyle(lineWidth: 5.5, lineCap: .round))
                        .frame(width: 214, height: 214)
                }
                .frame(width: 252, height: 252)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 20))
                .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color(hex: 0xE1E7F0), lineWidth: 1))
                .shadow(color: .black.opacity(0.08), radius: 12, y: 6)
                .padding(.top, 122)

                Text("QR Code")
                    .font(.system(size: 25, weight: .bold))
                    .foregroundStyle(Theme.blue)
                    .padding(.top, 24)

                Text("Present this code to a QR Reader")
                    .font(.system(size: 18))
                    .foregroundStyle(Color(hex: 0x8A8F98))
                    .padding(.top, 2)

                Spacer()
            }
        }
    }

    /// QR image with the white margin trimmed so it fills the brackets like Figma.
    private var qrImage: UIImage? {
        guard let full = CodeImage.qr("TOWERID:\(app.student?.sjsuID ?? "")"),
              let cg = full.cgImage else { return nil }
        let margin = 10   // one module at scale 10
        let rect = CGRect(x: margin, y: margin,
                          width: cg.width - margin * 2, height: cg.height - margin * 2)
        guard let cropped = cg.cropping(to: rect) else { return full }
        return UIImage(cgImage: cropped)
    }
}

/// The four blue corner marks around the QR code.
struct CornerBrackets: Shape {
    func path(in r: CGRect) -> Path {
        let len: CGFloat = 38
        let rad: CGFloat = 12
        var p = Path()

        // top-left
        p.move(to: CGPoint(x: r.minX, y: r.minY + len))
        p.addLine(to: CGPoint(x: r.minX, y: r.minY + rad))
        p.addQuadCurve(to: CGPoint(x: r.minX + rad, y: r.minY), control: CGPoint(x: r.minX, y: r.minY))
        p.addLine(to: CGPoint(x: r.minX + len, y: r.minY))

        // top-right
        p.move(to: CGPoint(x: r.maxX - len, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX - rad, y: r.minY))
        p.addQuadCurve(to: CGPoint(x: r.maxX, y: r.minY + rad), control: CGPoint(x: r.maxX, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX, y: r.minY + len))

        // bottom-right
        p.move(to: CGPoint(x: r.maxX, y: r.maxY - len))
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - rad))
        p.addQuadCurve(to: CGPoint(x: r.maxX - rad, y: r.maxY), control: CGPoint(x: r.maxX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.maxX - len, y: r.maxY))

        // bottom-left
        p.move(to: CGPoint(x: r.minX + len, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX + rad, y: r.maxY))
        p.addQuadCurve(to: CGPoint(x: r.minX, y: r.maxY - rad), control: CGPoint(x: r.minX, y: r.maxY))
        p.addLine(to: CGPoint(x: r.minX, y: r.maxY - len))

        return p
    }
}
