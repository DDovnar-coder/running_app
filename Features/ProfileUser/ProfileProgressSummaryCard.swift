import SwiftUI

struct ProfileProgressSummaryCard: View {
    let runsCount: Int
    let distanceText: String
    let duration: TimeInterval

    var body: some View {
        HStack {
            column(
                systemImage: "figure.run",
                value: "\(runsCount)",
                title: "profileUser.summary.runs"
            )
            Divider()
            column(
                systemImage: "mappin.and.ellipse",
                value: distanceText,
                title: "profileUser.summary.distance"
            )
            Divider()
            column(
                systemImage: "clock",
                value: Duration.seconds(duration).formatted(),
                title: "profileUser.summary.duration"
            )
        }
        .padding(.vertical, 8)
    }

    private func column(systemImage: String, value: String, title: LocalizedStringKey) -> some View {
        VStack(spacing: 4) {
            Image(systemName: systemImage)
                .foregroundStyle(.tint)
            Text(value)
                .font(.headline)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}
