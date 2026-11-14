import SwiftUI
import UIKit
import CoreImage
import CoreImage.CIFilterBuiltins
import Foundation

/// Makes QR code and barcode images and caches them,
/// so each one is generated only once.
@MainActor
enum CodeGenerator {
    enum Kind: String { case qr, barcode }

    private static let context = CIContext()
    private static var cache: [String: UIImage] = [:]

    static func image(_ kind: Kind, for text: String) -> UIImage? {
        let key = kind.rawValue + ":" + text
        if let cached = cache[key] { return cached }

        let output: CIImage?
        switch kind {
        case .qr:
            let filter = CIFilter.qrCodeGenerator()
            filter.message = Data(text.utf8)
            filter.correctionLevel = "M"
            output = filter.outputImage
        case .barcode:
            let filter = CIFilter.code128BarcodeGenerator()
            filter.message = Data(text.utf8)
            filter.quietSpace = 0
            output = filter.outputImage
        }

        guard let output,
              let cgImage = context.createCGImage(output, from: output.extent) else { return nil }

        let image = UIImage(cgImage: cgImage)
        cache[key] = image
        return image
    }
}

/// Square QR code, scaled up without smoothing so it stays sharp.
struct QRCodeImage: View {
    let text: String

    var body: some View {
        if let image = CodeGenerator.image(.qr, for: text) {
            Image(uiImage: image)
                .interpolation(.none)
                .resizable()
                .scaledToFit()
                .accessibilityLabel("Tower ID QR code")
        }
    }
}

/// Code 128 barcode that stretches to fill its frame.
struct BarcodeImage: View {
    let text: String

    var body: some View {
        if let image = CodeGenerator.image(.barcode, for: text) {
            Image(uiImage: image)
                .interpolation(.none)
                .resizable()
                .accessibilityLabel("Tower ID barcode")
        }
    }
}
