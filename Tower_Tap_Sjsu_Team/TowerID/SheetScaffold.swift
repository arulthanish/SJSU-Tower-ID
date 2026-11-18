//
//  SheetScaffold.swift
//  TowerID
//
//  The Figma look for Gold Points and QR Code: a white sheet with
//  rounded top corners over a navy background, with the sun emblem
//  showing at the top right.
//

import SwiftUI

struct SheetScaffold<Content: View>: View {
    @ViewBuilder var content: Content
    @Environment(\.dismiss) private var dismiss
    @State private var dragY: CGFloat = 0
    /// Shade behind the sheet. Off while the page slides up, fades in once it reaches the top.
    @State private var shade: Double = 0

    /// Where the white sheet starts, from the very top of the screen (Figma: 75 pt).
    private let sheetTop: CGFloat = 75

    var body: some View {
        ZStack(alignment: .top) {
            // No navy or emblem: the page you came from (Home or Report Issue)
            // shows above the white sheet. A soft shade fades in only after the sheet
            // has finished sliding up, and fades out again as you pull it down.
            Color.black
                .opacity(shade * (1 - min(dragY / 300, 1)))
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture { }

            // White sheet with rounded top corners
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .background(Color.white)
                .clipShape(UnevenRoundedRectangle(topLeadingRadius: 32, topTrailingRadius: 32))
                .padding(.top, sheetTop)
                // Only the white page follows your finger.
                .offset(y: dragY)
        }
        .ignoresSafeArea()
        .onAppear {
            // Wait for the slide-up to finish, then fade the shade in.
            withAnimation(.easeIn(duration: 0.25).delay(0.4)) { shade = 0.3 }
        }
        .simultaneousGesture(
            DragGesture(minimumDistance: 10, coordinateSpace: .global)
                .onChanged { value in
                    guard value.startLocation.y < dragZone else { return }
                    dragY = max(0, value.translation.height)
                }
                .onEnded { value in
                    guard value.startLocation.y < dragZone else { return }
                    if value.translation.height > 140
                        || value.predictedEndTranslation.height > 400 {
                        withAnimation(.easeOut(duration: 0.22)) { dragY = 1000 }
                        Task {
                            try? await Task.sleep(for: .seconds(0.22))
                            var t = Transaction()
                            t.disablesAnimations = true
                            withTransaction(t) { dismiss() }
                        }
                    } else {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) { dragY = 0 }
                    }
                }
        )
        // Let Home / Report Issue show through behind this full-screen page.
        .presentationBackground(.clear)
    }

    /// Only drags that start in the top part (navy area + back arrow) close the page.
    private var dragZone: CGFloat { sheetTop + 110 }
}

/// Faint sun emblem in the navy area. Uses your "SheetEmblem" image if
/// you add one to Assets; otherwise draws a sunburst.
struct SheetEmblem: View {
    var body: some View {
        if hasAsset("SheetEmblem") {
            Image("SheetEmblem")
                .resizable()
                .scaledToFit()
                .opacity(0.18)
        } else {
            ZStack {
                Sunburst(points: 18, inner: 0.78)
                    .stroke(Color.white.opacity(0.09), lineWidth: 10)
                Circle()
                    .inset(by: 34)
                    .stroke(Color.white.opacity(0.07), lineWidth: 9)
            }
        }
    }
}

struct Sunburst: Shape {
    let points: Int
    let inner: CGFloat

    func path(in r: CGRect) -> Path {
        let c = CGPoint(x: r.midX, y: r.midY)
        let outerR = min(r.width, r.height) / 2
        let innerR = outerR * inner
        var p = Path()
        for i in 0..<(points * 2) {
            let angle = Double(i) * .pi / Double(points) - .pi / 2
            let rad = i.isMultiple(of: 2) ? outerR : innerR
            let pt = CGPoint(x: c.x + rad * cos(angle), y: c.y + rad * sin(angle))
            i == 0 ? p.move(to: pt) : p.addLine(to: pt)
        }
        p.closeSubpath()
        return p
    }
}
