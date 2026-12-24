import SwiftUI
import UIKit

struct ProfileUserView: View {
    @Environment(AppRouter.self) private var router
    @Environment(AppSettings.self) private var settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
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
                // Для сравнения без анимации используй исходную строку Picker:
//                 Picker(selection: $settings.theme) {
                Picker(selection: Binding(get: { settings.theme }, set: changeTheme)) {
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

    private func changeTheme(_ theme: AppTheme) {
        guard theme != settings.theme else { return }

        guard !reduceMotion,
              let window = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first(where: { $0.activationState == .foregroundActive })?.keyWindow,
              let snapshot = window.snapshotView(afterScreenUpdates: false) else {
            settings.theme = theme
            return
        }

        snapshot.frame = window.bounds
        snapshot.isUserInteractionEnabled = false
        snapshot.accessibilityElementsHidden = true
        window.addSubview(snapshot)
        settings.theme = theme

        // Let SwiftUI apply the preferred color scheme behind the snapshot.
        UIView.animate(withDuration: 0.25, delay: 0.05, options: .curveEaseInOut) {
            snapshot.alpha = 0
        } completion: { _ in
            snapshot.removeFromSuperview()
        }
    }
}
