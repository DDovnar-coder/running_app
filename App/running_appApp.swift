import SwiftUI

enum AppDestination: Hashable {
    case workout
    case profile
    case summary(id: UUID)
    case runDetail(id: UUID)
}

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
                    DataInputView(viewModel: container.makeProfileViewModel(mode: .onboarding))
                case .main:
                    MainTabView(container: container)
                }
            }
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
    }
}
