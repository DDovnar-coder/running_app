import SwiftUI

enum AppTab: Hashable {
    case home
    case profile
}

enum HomeRoute: Hashable {
    case workout
    case summary(id: UUID)
    case runDetail(id: UUID)
}

enum ProfileRoute: Hashable {
    case editData
}

@Observable
@MainActor
final class AppRouter {
    var selectedTab: AppTab = .home
    var homePath = NavigationPath()
    var profilePath = NavigationPath()
    
    var phase: AppPhase {
        didSet {
            defaults.set(phase.rawValue, forKey: UserDefaultsKeys.appPhase)
        }
    }
    
    private let defaults: UserDefaults
    
    init(defaults: UserDefaults) {
        self.defaults = defaults
        
        if let raw = defaults.string(forKey: UserDefaultsKeys.appPhase),
           let saved = AppPhase(rawValue: raw) {
            phase = saved
        } else {
            phase = .welcome
        }
    }
    
    func completeWelcome() {
        phase = .profileSetup
    }
    
    func completeProfile() {
        phase = .main
    }
    
    func pushHome(_ route: HomeRoute) {
        selectedTab = .home
        homePath.append(route)
    }
    
    func popHome() {
        guard !homePath.isEmpty else { return }
        homePath.removeLast()
    }
    
    func popToHomeRoot() {
        homePath = NavigationPath()
    }
    
    func pushProfile(_ route: ProfileRoute) {
        selectedTab = .profile
        profilePath.append(route)
    }
    
    func popProfile() {
        guard !profilePath.isEmpty else { return }
        profilePath.removeLast()
    }
    
    func push(_ destination: AppDestination) {
        switch destination {
        case .workout:
            pushHome(.workout)
        case .summary(let id):
            pushHome(.summary(id: id))
        case .runDetail(let id):
            pushHome(.runDetail(id: id))
        case .profile:
            pushProfile(.editData)
        }
    }
    
    func pop() {
        switch selectedTab {
        case .home:
            popHome()
        case .profile:
            popProfile()
        }
    }
}


@MainActor
final class AppContainer {
    private let runRepository: RunRepository
    private let liveActivityManager: LiveActivityManager
    private let userDefaults: UserDefaults
    private let workoutStore: WorkoutSessionStore
    private let healthStore: HealthService
    private let workoutService: WorkoutService
    
    let router: AppRouter
    
    let defaults = UserDefaults.standard
    
    init(runRepository: RunRepository) {
        self.runRepository = runRepository
        self.liveActivityManager = LiveActivityManager()
        self.userDefaults = defaults
        self.workoutStore = WorkoutSessionStore(defaults: defaults)
        self.router = AppRouter(defaults: defaults)
        self.healthStore = HealthKitService()
        self.workoutService = WorkoutService(
            store: workoutStore,
            liveActivityManager: liveActivityManager,
            defaults: defaults
        )
    }
    
    func makeMainViewModel() -> MainViewModel {
        MainViewModel(repository: runRepository)
    }
    
    func makeProfileViewModel(mode: DataInputMode) -> DataInputViewModel {
        DataInputViewModel(
            mode: mode,
            defaults: userDefaults,
            healthService: healthStore
        )
    }
    
    func makeActiveWorkoutViewModel() -> ActiveWorkoutViewModel {
        ActiveWorkoutViewModel(repository: runRepository, defaults: userDefaults, liveActivityManager: liveActivityManager, store: workoutStore, workoutService: workoutService)
        
    }
    
    func makeWorkoutSummaryViewModel(runID: UUID) -> WorkoutSummaryViewModel {
        WorkoutSummaryViewModel(repository: runRepository, runID: runID)
    }
    
    func makeRunDetailViewModel(runID: UUID) -> RunDetailViewModel {
        RunDetailViewModel(runRepository: runRepository, runID: runID)
    }
    
    
    func openActiveWorkoutIfNeeded() {
        guard router.phase == .main,
              router.homePath.isEmpty,
              workoutStore.load() != nil else { return }
        router.pushHome(.workout)
    }
}
