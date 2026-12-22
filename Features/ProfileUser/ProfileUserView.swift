import SwiftUI

struct ProfileUserView: View {
    @Environment(AppRouter.self) private var router
    @Environment(AppSettings.self) private var settings
    @State private var viewModel: ProfileUserViewModel
    @State private var isGoalSheetPresented = false

    init(viewModel: ProfileUserViewModel) {
        _viewModel = State(initialValue: viewModel)
    }

    var body: some View {
        @Bindable var settings = settings

        List {
            Section {
                ProfileHeaderCard(name: viewModel.displayName) {
                    router.pushProfile(.editData)
                }
            }

            if viewModel.loadError != nil {
                Section {
                    HistoryLoadErrorView(showsPreviousData: !viewModel.runs.isEmpty) {
                        viewModel.load()
                    }
                }
            }

            if viewModel.loadError == nil || !viewModel.runs.isEmpty {
                Section {
                    ProfileProgressSummaryCard(
                        runsCount: viewModel.totalRunsCount,
                        distanceText: viewModel.totalDistanceText(unit: settings.distanceUnit),
                        duration: viewModel.totalDuration
                    )
                }

                Section {
                    ProfileWeeklyGoalCard(
                        completed: viewModel.weeklyRunsCount,
                        goal: settings.weeklyRunGoal,
                        progress: viewModel.weeklyGoalProgress(goal: settings.weeklyRunGoal)
                    ) {
                        isGoalSheetPresented = true
                    }
                }
            }

            Section("profileUser.section.settings") {
                Picker(selection: $settings.theme) {
                    ForEach(AppTheme.allCases) { theme in
                        Text(theme.title).tag(theme)
                    }
                } label: {
                    Label("profileUser.theme", systemImage: "paintpalette")
                }

                Picker(selection: $settings.distanceUnit) {
                    ForEach(DistanceUnit.allCases) { unit in
                        Text(unit.title).tag(unit)
                    }
                } label: {
                    Label("profileUser.distanceUnit", systemImage: "ruler")
                }

                ProfileNavigationRow(
                    title: "profileUser.notifications",
                    systemImage: "bell"
                ) {
                    router.pushProfile(.notifications)
                }

                Label("profileUser.healthKit", systemImage: "heart")
            }

            Section("profileUser.section.other") {
                ProfileNavigationRow(
                    title: "profileUser.support",
                    systemImage: "questionmark.circle"
                ) {
                    router.pushProfile(.support)
                }

                ProfileNavigationRow(
                    title: "profileUser.about",
                    systemImage: "doc.text"
                ) {
                    router.pushProfile(.about)
                }
            }
        }
        .navigationTitle("profileUser.profile")
        .task { viewModel.load() }
        .sheet(isPresented: $isGoalSheetPresented) {
            ProfileWeeklyGoalSheet()
                .presentationDetents([.height(260)])
        }
    }
}
