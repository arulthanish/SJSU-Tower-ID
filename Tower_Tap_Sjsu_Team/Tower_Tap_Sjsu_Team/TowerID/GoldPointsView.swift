//
//  GoldPointsView.swift
//  TowerID
//
//  Shows the two balances only. Everything else (adding money,
//  purchases, lost card) happens on SJSU's GET site, opened in-app.
//  Sizes and spacing measured from the Figma frame.
//

import SwiftUI
import SafariServices

struct GoldPointsView: View {
    @Environment(AppState.self) private var app
    @Environment(\.dismiss) private var dismiss
    @State private var showGET = false

    static let getURL = URL(string: "https://get.cbord.com/sjsu/full/prelogin.php")!

    var body: some View {
        SheetScaffold {
          VStack(spacing: 0) {
            // Fixed top area: pull down here to close the page.
            BackButton { dismiss() }
                .padding(.leading, 13)
                .padding(.top, 56)
                .frame(maxWidth: .infinity, alignment: .leading)

            // Everything below: pull down here to refresh the balances.
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Title
                    Text("\(Text("Gold").foregroundStyle(Theme.navy)) \(Text("Points").foregroundStyle(Theme.gold))")
                        .font(Theme.serif(37))
                        .padding(.top, 8)

                    Text(updatedText)
                        .font(.system(size: 18))
                        .foregroundStyle(Theme.greeting)
                        .padding(.top, 6)

                    // Balances
                    BalanceCard(title: "Gold Points",
                                titleColor: Color(hex: 0x6B4A12),
                                amount: app.balances?.goldPoints,
                                note: "Bookstore, dining, MLK café and printing",
                                fill: Color(hex: 0xFEF6E7),
                                border: Theme.gold)
                        .padding(.top, 40)

                    BalanceCard(title: "Dining Dollars",
                                titleColor: Theme.navy,
                                amount: app.balances?.diningDollars,
                                note: "Meal plan funds",
                                fill: Color(hex: 0xEEF4FD),
                                border: Color(hex: 0xCFDDF3))
                        .padding(.top, 31)

                    // Manage on GET
                    Button { showGET = true } label: {
                        HStack(spacing: 8) {
                            Text("Manage on GET")
                                .font(.system(size: 19, weight: .bold))
                            Image(systemName: "arrow.up.right.square")
                                .font(.system(size: 17, weight: .semibold))
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 48)
                        .background(Theme.blue, in: RoundedRectangle(cornerRadius: 10))
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 49)

                    Text("Add money, see purchases or report a lost card on SJSU's GET site.")
                        .font(.system(size: 13))
                        .foregroundStyle(Color(hex: 0x6B7280))
                        .multilineTextAlignment(.center)
                        .frame(maxWidth: 310)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 14)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
            .scrollBounceBehavior(.always)
            .refreshable { await app.refresh() }
          }
        }
        .sheet(isPresented: $showGET) {
            SafariView(url: Self.getURL).ignoresSafeArea()
        }
    }

    private var updatedText: String {
        guard let date = app.balances?.updatedAt else { return "Loading…" }
        if Date.now.timeIntervalSince(date) < 120 { return "Updated just now" }
        return "Updated " + date.formatted(.relative(presentation: .named))
    }
}

struct BalanceCard: View {
    let title: String
    var titleColor: Color = Theme.textPrimary
    let amount: Decimal?
    let note: String
    let fill: Color
    let border: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(title)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(titleColor)
            Text(amount.map { $0.formatted(.currency(code: "USD")) } ?? "—")
                .font(.system(size: 39, weight: .bold))
                .foregroundStyle(Theme.navy)
            Text(note)
                .font(.system(size: 12))
                .foregroundStyle(Color(hex: 0x6B7280))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 22)
        .frame(height: 116)
        .background(fill, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(border, lineWidth: 1.5))
        .accessibilityElement(children: .combine)
    }
}

/// Apple's in-app browser, so students can tap "Done" to come back.
struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        SFSafariViewController(url: url)
    }

    func updateUIViewController(_ controller: SFSafariViewController, context: Context) {}
}
