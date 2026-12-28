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
                    if goal == 0 {
                        Text("profileUser.goal.unset")
                            .font(.subheadline)
                            .foregroundStyle(.primary)
                    } else {
                        HStack {
                            Text("profileUser.goal.title")
                                .foregroundStyle(.primary)
                            Spacer()
                            Text("\(completed) / \(goal)")
                                .foregroundStyle(.secondary)
                                .monospacedDigit()
                                .contentTransition(.numericText())
                                .animation(.snappy(duration: 0.35), value: "\(completed)-\(goal)")
                        }
                        .font(.subheadline)

                        ProgressView(value: progress)
                            .animation(.snappy(duration: 0.35), value: progress)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                Image(systemName: "chevron.right")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(.vertical, 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
