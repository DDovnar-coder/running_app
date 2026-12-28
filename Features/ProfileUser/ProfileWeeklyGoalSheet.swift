import SwiftUI

struct ProfileWeeklyGoalSheet: View {
    @Environment(AppSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss

    private var displayedGoal: Int {
        max(settings.weeklyRunGoal, AppSettings.weeklyRunGoalRange.lowerBound)
    }

    var body: some View {
        NavigationStack {
            Form {
                Stepper(
                    value: Binding(
                        get: { displayedGoal },
                        set: { settings.weeklyRunGoal = $0 }
                    ),
                    in: AppSettings.weeklyRunGoalRange
                ) {
                    HStack {
                        Text("profileUser.goal.runsPerWeek")
                        Spacer()
                        Text("\(displayedGoal)")
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                }
            }
            .navigationTitle("profileUser.goal.sheetTitle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("profileUser.goal.done") {
                        if settings.weeklyRunGoal == 0 {
                            settings.weeklyRunGoal = displayedGoal
                        }
                        dismiss()
                    }
                }
            }
        }
    }
}
