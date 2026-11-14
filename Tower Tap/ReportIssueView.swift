import SwiftUI

/// Report an Issue tab. Each row opens a help pop-up (see IssueModals.swift).
struct ReportIssueView: View {
    @Environment(AppState.self) private var app

    var body: some View {
        HeaderScreen {
            TwoToneTitle(lead: "Report an", accent: "Issue")

            ForEach(IssueKind.allCases) { kind in
                Button { app.activeIssue = kind } label: {
                    IssueRow(kind: kind)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

private struct IssueRow: View {
    let kind: IssueKind

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: kind.icon)
                .font(.title2)
                .foregroundStyle(kind.tint)
                .frame(width: 36)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(kind.title)
                    .font(.headline)
                    .foregroundStyle(Theme.navy)
                Text(kind.subtitle)
                    .font(.caption)
                    .foregroundStyle(Theme.textSecondary)
            }
            Spacer(minLength: 0)
        }
        .rowCard()
        .contentShape(Rectangle())
    }
}

#Preview {
    ReportIssueView()
        .environment(AppState())
}
