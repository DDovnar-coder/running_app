import SwiftUI

struct ProfileWeeklyGoalCard: View {
    let completed: Int
    let goal: Int
    let progress: Double
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Image(systemName: "target")
                    .font(.title2)
                    .foregroundStyle(.tint)

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("profileUser.goal.title")
                            .foregroundStyle(.primary)
                        Spacer()
                        Text("\(completed) / \(goal)")
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                    .font(.subheadline)

                    ProgressView(value: progress)
                }

                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(.plain)
    }
}
