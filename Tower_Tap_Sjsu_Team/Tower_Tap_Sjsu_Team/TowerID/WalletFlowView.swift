//
//  WalletFlowView.swift
//  TowerID
//
//  "Add Tower ID to Apple Wallet" → Terms → Added → Hold Near Reader.
//  PROTOTYPE: this simulates the steps. A real Wallet card that opens
//  doors has to be issued by SJSU's card provider (CBORD/Illumia).
//

import SwiftUI

struct WalletFlowView: View {
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss

    enum Step { case intro, terms, added, reader }
    @State private var step: Step = .intro
    @State private var door = DoorUnlock()
    @State private var dragY: CGFloat = 0
    @State private var sheetY: CGFloat = 0

    var body: some View {
        Group {
            switch step {
            case .intro:  intro
            case .terms:  terms
            case .added:  added
            case .reader: reader
            }
        }
        .padding(step == .terms || step == .intro ? 0 : 20)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(stepBackground.ignoresSafeArea())
        .animation(.easeInOut(duration: 0.25), value: step)
    }

    private var stepBackground: Color {
        switch step {
        case .reader: Color(hex: 0xF5F5F7)
        case .terms:  Color(hex: 0xD4D4D4)   // gray behind the Terms sheet (Figma)
        default:      Color.white
        }
    }

    // MARK: 1. Add Tower ID to Apple Wallet

    /// Sizes measured from the Figma frame (402 × 874).
    private var intro: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 17, weight: .regular))
                    .foregroundStyle(Color(hex: 0x111111))
                    .frame(width: 44, height: 44)
                    .overlay(Circle().stroke(Color(hex: 0xD9D9D9), lineWidth: 1))
            }
            .buttonStyle(.plain)
            .padding(.leading, -12)
            .accessibilityLabel("Close")

            Text("Add Tower ID to Apple Wallet")
                .font(.system(size: 22, weight: .bold))
                .foregroundStyle(Color(hex: 0x111111))
                .padding(.top, 34)
            Text("\u{201C}SJSU Tower ID\u{201D} will be available in Wallet.")
                .font(.system(size: 16))
                .foregroundStyle(Color(hex: 0x8E8E93))
                .padding(.top, 6)

            VStack(spacing: 0) {
                detailRow("Name", (app.student?.fullName ?? "").uppercased())
                    .frame(height: 59)
                Rectangle()
                    .fill(Color(hex: 0xD1D1D6))
                    .frame(height: 1)
                detailRow("ID Number", String(repeating: "•", count: 9))
                    .frame(height: 59)
            }
            .padding(.horizontal, 17)
            .background(Color(hex: 0xF2F2F7), in: RoundedRectangle(cornerRadius: 22))
            .padding(.top, 34)

            Spacer()

            // Your Figma icon: add it to Assets with the name "PrivacyIcon".
            Image("PrivacyIcon")
                .resizable()
                .scaledToFit()
                .frame(width: 30, height: 30)
                .accessibilityHidden(true)
            Text("Your Tower ID information will be used to set up your digital campus credential in Apple Wallet. Your information is handled securely.")
                .font(.system(size: 11))
                .foregroundStyle(Color(hex: 0x8E8E93))
                .padding(.top, 10)

            Button { step = .terms } label: {
                Text("Continue")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 55)
                    .background(Color(hex: 0x3D84F5), in: Capsule())
            }
            .buttonStyle(.plain)
            .padding(.top, 20)
            .padding(.bottom, 6)
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
    }

    private func detailRow(_ label: String, _ value: String) -> some View {
        HStack(spacing: 0) {
            Text(label)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color(hex: 0x111111))
                .frame(width: 111, alignment: .leading)
            Text(value)
                .font(.system(size: 16))
                .foregroundStyle(Color(hex: 0x8E8E93))
            Spacer()
        }
    }

    // MARK: 2. Terms and Conditions

    /// Figma: a white sheet with rounded top corners over a gray background.
    private var terms: some View {
        VStack(spacing: 0) {
            Text("Terms and Conditions")
                .font(.system(size: 20, weight: .bold))
                .foregroundStyle(Color(hex: 0x111111))
                .padding(.top, 46)
                .padding(.bottom, 22)

            ScrollView {
                Text("""
                By adding your SJSU Tower ID to Apple Wallet, you agree to use your digital credential in accordance with university policies and applicable campus access requirements.

                Your Tower ID is intended for your use only and should not be shared with another person. Additional verification may be required to activate or maintain your digital credential.

                Information necessary to provision and manage your Tower ID may be processed to provide campus access and related services.

                If your device is lost or stolen, report the issue through TowerID or contact the appropriate university support service.

                Use of Apple Wallet is also subject to Apple's applicable terms and privacy policies.

                Last updated: October 2026
                """)
                .font(.system(size: 14))
                .lineSpacing(2)
                .foregroundStyle(Color(hex: 0x111111))
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)

            HStack {
                Button { dismiss() } label: {
                    Text("Disagree")
                        .font(.system(size: 17))
                        .foregroundStyle(Color(hex: 0x111111))
                        .frame(width: 110, height: 50)
                        .background(Color.white, in: Capsule())
                        .overlay(Capsule().stroke(Color(hex: 0xCFCFCF), lineWidth: 1))
                }
                Spacer()
                Button { step = .added } label: {
                    Text("Agree")
                        .font(.system(size: 17))
                        .foregroundStyle(.white)
                        .frame(width: 110, height: 50)
                        .background(Color(hex: 0x3D84F5), in: Capsule())
                }
            }
            .buttonStyle(.plain)
            .padding(.bottom, 6)
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            UnevenRoundedRectangle(topLeadingRadius: 38, topTrailingRadius: 38)
                .fill(Color.white)
                .ignoresSafeArea(edges: .bottom)
        )
        .padding(.top, 16)
        // Swipe the sheet down to go back to the previous page.
        .offset(y: sheetY)
        .gesture(
            DragGesture(minimumDistance: 15)
                .onChanged { sheetY = max(0, $0.translation.height) }
                .onEnded { value in
                    if value.translation.height > 120
                        || value.predictedEndTranslation.height > 300 {
                        withAnimation(.easeOut(duration: 0.25)) { sheetY = 900 }
                        Task {
                            try? await Task.sleep(for: .seconds(0.25))
                            step = .intro
                            sheetY = 0
                        }
                    } else {
                        withAnimation(.spring(response: 0.3)) { sheetY = 0 }
                    }
                }
        )
    }

    // MARK: 3. Tower ID Added to Wallet

    private var added: some View {
        VStack(spacing: 14) {
            TowerCardView(student: app.student, compact: true)
                .padding(.top, 50)

            Text("Tower ID Added to Wallet")
                .font(.system(size: 20, weight: .bold))
            Text("Your SJSU Tower ID is now available in Apple Wallet for supported campus access.")
                .font(.system(size: 16))
                .foregroundStyle(Theme.textSecondary)
                .multilineTextAlignment(.center)

            AnimatedCheck(color: Theme.success)
                .frame(width: 56, height: 56)
                .padding(.top, 20)
                .accessibilityHidden(true)

            Spacer()

            Button("View in Apple Wallet") { step = .reader }
                .buttonStyle(FilledButtonStyle(color: Theme.walletBlue))
            Button("Done") { dismiss() }
                .buttonStyle(OutlineButtonStyle())
        }
    }

    // MARK: 4. Hold Near Reader (works like Apple Pay: no button,
    //    a check + "Done" when the door opens, then it closes itself)

    private var reader: some View {
        VStack(spacing: 0) {
            TowerCardView(student: app.student, canFlip: false)
                .padding(.top, 10)

            VStack(spacing: 14) {
                if case .denied = door.status {
                    Image(systemName: readerIcon)
                        .font(.system(size: 52, weight: .light))
                        .foregroundStyle(readerColor)
                        .accessibilityHidden(true)
                } else if door.status == .bluetoothOff || door.status == .notAllowed {
                    Image(systemName: readerIcon)
                        .font(.system(size: 52, weight: .light))
                        .foregroundStyle(readerColor)
                        .accessibilityHidden(true)
                } else {
                    ReaderIcon(done: isDone)
                        .frame(width: 62, height: 62)
                        .accessibilityHidden(true)
                }
                Text(readerTitle)
                    .font(.system(size: 17))
                    .foregroundStyle(Color(hex: 0x8A8F98))
                if !readerDetail.isEmpty {
                    Text(readerDetail)
                        .font(.system(size: 13))
                        .foregroundStyle(Color(hex: 0x8A8F98))
                        .multilineTextAlignment(.center)
                }
            }
            .animation(.easeInOut(duration: 0.25), value: door.status)
            .padding(.top, 35)

            Spacer()
        }
        // Swipe up or down anywhere to go back to Home.
        .contentShape(Rectangle())
        .offset(y: dragY)
        .opacity(1 - min(abs(dragY) / 400, 0.5))
        .gesture(
            DragGesture(minimumDistance: 15)
                .onChanged { dragY = $0.translation.height }
                .onEnded { value in
                    if abs(value.translation.height) > 90
                        || abs(value.predictedEndTranslation.height) > 250 {
                        dismiss()
                    } else {
                        withAnimation(.spring(response: 0.3)) { dragY = 0 }
                    }
                }
        )
        .onAppear {
            door.start(sjsuID: app.student?.sjsuID ?? "",
                       name: app.student?.fullName ?? "")
        }
        .onDisappear { door.stop() }
        .onChange(of: door.status) { _, new in
            // After "Done", close the screen automatically, like Apple Pay.
            if case .granted = new {
                Task {
                    try? await Task.sleep(for: .seconds(2))
                    dismiss()
                }
            }
        }
        .sensoryFeedback(trigger: door.status) { _, new in
            switch new {
            case .granted: .success
            case .denied:  .error
            default:       nil
            }
        }
    }

    private var isDone: Bool {
        if case .granted = door.status { return true }
        return false
    }

    private var isWaiting: Bool {
        switch door.status {
        case .searching, .tooFar, .verifying, .idle: true
        default: false
        }
    }

    private var readerIcon: String {
        switch door.status {
        case .granted:  "checkmark.circle"   // replaced by AnimatedCheck below
        case .denied:   "xmark.circle"
        case .bluetoothOff, .notAllowed: "antenna.radiowaves.left.and.right.slash"
        default:        "iphone.gen3.radiowaves.left.and.right.circle"
        }
    }

    private var readerColor: Color {
        switch door.status {
        case .denied, .bluetoothOff, .notAllowed: Color(hex: 0xD93A2B)
        default: Theme.walletBlue
        }
    }

    private var readerTitle: String {
        switch door.status {
        case .granted:      "Done"
        case .denied:       "Access Denied"
        case .bluetoothOff: "Turn On Bluetooth"
        case .notAllowed:   "Bluetooth Not Allowed"
        default:            "Hold Near Reader"
        }
    }

    private var readerDetail: String {
        switch door.status {
        case .denied(let reason): reason
        case .notAllowed:   "Allow Bluetooth for TowerID in Settings."
        default:            ""
        }
    }
}

/// Apple Pay–style tick: the circle draws itself, then the check mark
/// draws in with a little pop and a success buzz.
struct AnimatedCheck: View {
    var color: Color
    @State private var circle: CGFloat = 0
    @State private var tick: CGFloat = 0
    @State private var pop = false

    var body: some View {
        ZStack {
            Circle()
                .trim(from: 0, to: circle)
                .stroke(color, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))
            CheckShape()
                .trim(from: 0, to: tick)
                .stroke(color, style: StrokeStyle(lineWidth: 3.5, lineCap: .round, lineJoin: .round))
                .padding(15)
        }
        .scaleEffect(pop ? 1 : 0.85)
        .sensoryFeedback(.success, trigger: pop)
        .onAppear {
            withAnimation(.easeOut(duration: 0.45)) { circle = 1 }
            withAnimation(.easeOut(duration: 0.3).delay(0.4)) { tick = 1 }
            withAnimation(.spring(response: 0.3, dampingFraction: 0.5).delay(0.4)) { pop = true }
        }
    }
}

private struct CheckShape: Shape {
    func path(in r: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: r.minX, y: r.midY + r.height * 0.05))
        p.addLine(to: CGPoint(x: r.minX + r.width * 0.38, y: r.maxY - r.height * 0.12))
        p.addLine(to: CGPoint(x: r.maxX, y: r.minY + r.height * 0.08))
        return p
    }
}

/// The Apple Pay "Hold Near Reader" icon: a blue ring with a phone inside
/// that gently slides up and down. When done, the phone is replaced by a
/// check mark that draws itself inside the same ring.
struct ReaderIcon: View {
    var done: Bool
    private let blue = Color(hex: 0x1677FF)
    @State private var bob = false
    @State private var tick: CGFloat = 0

    var body: some View {
        ZStack {
            Circle().stroke(blue, lineWidth: 3.2).padding(1.6)

            // Phone, clipped to the inside of the ring (bottom hidden by the ring)
            ZStack(alignment: .top) {
                Color.clear
                ZStack(alignment: .top) {
                    RoundedRectangle(cornerRadius: 7)
                        .fill(LinearGradient(colors: [blue.opacity(0.06), blue.opacity(0.18)],
                                             startPoint: .top, endPoint: .bottom))
                    RoundedRectangle(cornerRadius: 7)
                        .stroke(blue, lineWidth: 1.8)
                    Capsule()
                        .fill(blue)
                        .frame(width: 8, height: 2.5)
                        .padding(.top, 4.5)
                }
                .frame(width: 26, height: 48)
                .padding(.top, bob ? 21 : 25)
            }
            .frame(width: 62, height: 62)
            .mask(Circle().padding(3))
            .opacity(done ? 0 : 1)

            CheckShape()
                .trim(from: 0, to: tick)
                .stroke(blue, style: StrokeStyle(lineWidth: 3, lineCap: .round, lineJoin: .round))
                .frame(width: 22, height: 17)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) { bob = true }
        }
        .onChange(of: done) { _, isDone in
            if isDone {
                withAnimation(.easeOut(duration: 0.35).delay(0.1)) { tick = 1 }
            } else {
                tick = 0
            }
        }
    }
}
