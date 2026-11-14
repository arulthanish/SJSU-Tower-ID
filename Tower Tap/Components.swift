import SwiftUI
import UIKit

// MARK: - Header

/// "SJSU | San José State University" in the blue header.
struct UniversityWordmark: View {
    var body: some View {
        HStack(spacing: 10) {
            Text("SJSU")
                .font(Theme.serif(38, weight: .bold))
            Rectangle()
                .frame(width: 1, height: 30)
            VStack(alignment: .leading, spacing: 0) {
                Text("SAN JOSÉ STATE")
                Text("UNIVERSITY")
            }
            .font(Theme.serif(12, weight: .medium))
        }
        .foregroundStyle(.white)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("San José State University")
        .accessibilityAddTraits(.isHeader)
    }
}

/// Blue background with a wave along the bottom edge.
struct WaveBackground: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            Path { p in
                p.move(to: .zero)
                p.addLine(to: CGPoint(x: w, y: 0))
                p.addLine(to: CGPoint(x: w, y: h))
                p.addCurve(to: CGPoint(x: 0, y: h - 40),
                           control1: CGPoint(x: w * 0.6, y: h - 5),
                           control2: CGPoint(x: w * 0.35, y: h - 80))
                p.closeSubpath()
            }
            .fill(Theme.headerGradient)
        }
    }
}

extension View {
    /// Draws the blue SJSU header behind the top of the screen.
    func waveHeader() -> some View {
        background(alignment: .top) {
            ZStack(alignment: .topLeading) {
                WaveBackground()
                    .ignoresSafeArea(edges: .top)
                UniversityWordmark()
                    .padding(.horizontal, 24)
                    .padding(.top, 4)
            }
            .frame(height: Theme.headerHeight)
        }
    }
}

/// A tab screen: blue header on top, content below, room for the bottom bar.
struct HeaderScreen<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                content
            }
            .padding(.horizontal, 20)
            .padding(.top, Theme.contentTop)
            .padding(.bottom, Theme.bottomBarClearance)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .waveHeader()
        .background(.white)
    }
}

// MARK: - Text

/// Serif title with the last word in gold, like "Tower ID" and "Report an Issue".
struct TwoToneTitle: View {
    let lead: String
    let accent: String
    var size: CGFloat = 34

    var body: some View {
        Text("\(lead) \(Text(accent).foregroundStyle(Theme.gold))")
            .font(Theme.serif(size))
            .foregroundStyle(Theme.navy)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Icon, optional bold title, and a detail line.
/// The detail can hold links, e.g. "[408-924-2222](tel:4089242222)".
struct InfoLine: View {
    let icon: String
    var tint: Color = Theme.blue
    var title: String? = nil
    let detail: LocalizedStringKey

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(tint)
                .frame(width: 30)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                if let title {
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                }
                Text(detail)
                    .font(.subheadline)
            }
            .foregroundStyle(Theme.textPrimary)
            Spacer(minLength: 0)
        }
    }
}

// MARK: - Images

extension Image {
    /// An image from Assets, or nil if nobody has added one with this name yet.
    init?(asset name: String) {
        guard let uiImage = UIImage(named: name) else { return nil }
        self.init(uiImage: uiImage)
    }
}
