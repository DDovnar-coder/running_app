import SwiftUI

struct ProfileWeeklyGoalSheet: View {
    @Environment(AppSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var settings = settings

        NavigationStack {
            Form {
                Stepper(
                    value: $settings.weeklyRunGoal,
                    in: AppSettings.weeklyRunGoalRange
                ) {
                    HStack {
                        Text("profileUser.goal.runsPerWeek")
                        Spacer()
                        Text("\(settings.weeklyRunGoal)")
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                }
            }
            .navigationTitle("profileUser.goal.sheetTitle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("profileUser.goal.done") { dismiss() }
                }
            }
        }
    }
}
