//
//  CodeImage.swift
//  TowerID
//
//  Makes the barcode and QR code images with Apple's built-in generators.
//

import SwiftUI
import CoreImage.CIFilterBuiltins

enum CodeImage {
    /// Code 128 barcode, the kind library and dining scanners read.
    static func barcode(_ text: String) -> UIImage? {
        let filter = CIFilter.code128BarcodeGenerator()
        filter.message = Data(text.utf8)
        filter.quietSpace = 0
        return render(filter.outputImage, scale: 3)
    }

    /// QR code for QR readers.
    static func qr(_ text: String) -> UIImage? {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(text.utf8)
        filter.correctionLevel = "M"
        return render(filter.outputImage, scale: 10)
    }

    private static func render(_ image: CIImage?, scale: CGFloat) -> UIImage? {
        guard let scaled = image?.transformed(by: CGAffineTransform(scaleX: scale, y: scale)),
              let cg = CIContext().createCGImage(scaled, from: scaled.extent)
        else { return nil }
        return UIImage(cgImage: cg)
    }
}

/// The barcode strip on the Home screen.
struct BarcodeView: View {
    let value: String

    var body: some View {
        if let image = CodeImage.barcode(value) {
            Image(uiImage: image)
                .interpolation(.none)
                .resizable()
                .accessibilityLabel("Barcode for ID \(value)")
        } else {
            Color.clear
        }
    }
}
