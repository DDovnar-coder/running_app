import SwiftUI

enum AppPhase: String, Hashable {
    case welcome
    case profileSetup
    case main
}

@main
struct running_appApp: App {
    private let container: AppContainer
    
    @State private var router: AppRouter
    
    @Environment(\.scenePhase) private var scenePhase
    
    init() {
        let container = AppContainer(
            runRepository: GRDBRunRepository(database: .shared)
        )
        
        self.container = container
        _router = State(initialValue: container.router)
    }
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                switch router.phase {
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
            .preferredColorScheme(container.settings.theme.colorScheme)
            .task {
                container.openActiveWorkoutIfNeeded()
            }
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .active {
                    container.openActiveWorkoutIfNeeded()
                }
            }
        }
        .environment(router)
        .environment(container.settings)
    }
}
