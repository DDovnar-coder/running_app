import SwiftUI

struct AppRootView: View {
    @Environment(AppRouter.self) private var router
    @Environment(AppFlow.self) private var flow
    @Environment(AppSettings.self) private var settings
    @Environment(\.scenePhase) private var scenePhase

    let container: AppContainer

    var body: some View {
        ZStack {
            switch flow.phase {
            case .welcome:
                WelcomeView()
            case .profileSetup:
                NavigationStack {
                    DataInputView(viewModel: container.makeDataInputViewModel(mode: .onboarding))
                }
            case .main:
                MainTabView(container: container)
            }
        }
        .preferredColorScheme(settings.theme.colorScheme)
        .task {
            openActiveWorkoutIfNeeded()
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                openActiveWorkoutIfNeeded()
            }
        }
    }

    private func openActiveWorkoutIfNeeded() {
        guard flow.phase == .main,
              router.homePath.isEmpty,
              container.hasStoredWorkoutSession else { return }
        router.pushHome(.workout)
    }
}
