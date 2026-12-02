//
//  ReportIssueView.swift
//  TowerID
//
//  "Report an Issue" with four rows. Each row opens a pop-up (IssueModals.swift).
//

import SwiftUI

struct ReportIssueView: View {
    @Environment(AppState.self) private var app

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                SJSUHeader()

                VStack(alignment: .leading, spacing: 12) {
                    TwoToneTitle(lead: "Report an", accent: "Issue", size: 30)
                        .padding(.bottom, 4)

                    ForEach(IssueKind.allCases) { kind in
                        Button {
                            app.activeIssue = kind
                        } label: {
                            IssueRow(kind: kind)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
            }
            .padding(.bottom, 110)
        }
        .ignoresSafeArea(edges: .top)
    }
}

struct IssueRow: View {
    let kind: IssueKind

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: kind.icon)
                .font(.system(size: 22))
                .foregroundStyle(kind.tint)
                .frame(width: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(kind.title)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.blue)
                Text(kind.subtitle)
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.textSecondary)
            }
            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Theme.rowFill, in: RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Theme.rowBorder))
        .contentShape(Rectangle())
    }
}
