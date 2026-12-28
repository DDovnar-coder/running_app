import SwiftUI

@MainActor
final class AppContainer {
    private let runRepository: RunRepository
    private let liveActivityManager: LiveActivityManager
    private let userDefaults: UserDefaults
    private let workoutStore: WorkoutSessionStore
    private let healthStore: HealthService
    private let workoutService: WorkoutService
    
    let router: AppRouter
    let flow: AppFlow
    let settings: AppSettings
    
    let defaults = UserDefaults.standard
    
    init(runRepository: RunRepository) {
        self.runRepository = runRepository
        self.liveActivityManager = LiveActivityManager()
        self.userDefaults = defaults
        self.workoutStore = WorkoutSessionStore(defaults: defaults)
        self.router = AppRouter()
        self.flow = AppFlow(defaults: defaults)
        self.settings = AppSettings(defaults: defaults)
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
    
    func makeProfileUserViewModel() -> ProfileUserViewModel {
        ProfileUserViewModel(repository: runRepository, defaults: userDefaults)
    }
    
    func makeDataInputViewModel(mode: DataInputMode) -> DataInputViewModel {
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
        guard flow.phase == .main,
              router.homePath.isEmpty,
              workoutStore.hasStoredSession else { return }
        router.pushHome(.workout)
    }
}
