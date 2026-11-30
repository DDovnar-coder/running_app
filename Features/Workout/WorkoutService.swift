import Foundation

final class WorkoutService {
    private let store: WorkoutSessionStore
    private let liveActivityManager: LiveActivityManager
    private let defaults: UserDefaults
    
    init(
        store: WorkoutSessionStore,
        liveActivityManager: LiveActivityManager,
        defaults: UserDefaults
    ) {
        self.store = store
        self.liveActivityManager = liveActivityManager
        self.defaults = defaults
    }
    
    func calories(for session: WorkoutSession) -> Double {
        let weightKg = defaults.double(forKey: UserDefaultsKeys.userWeight)
            
        guard weightKg > 0 else { return 0 }
        
        let calories = calculateCalories(duration: session.elapsed(), weightKg: weightKg)
        
        return calories
    }
    
    func updateLiveActivity(for session: WorkoutSession) {
        liveActivityManager.updateWorkout(
            session: session,
            distance: 0.0,
            pace: "--:--",
            kcal: Int(calories(for: session).rounded())
        )
    }
    
    func currentSession() -> WorkoutSession? {
        store.load()
    }
    
    func togglePause() -> WorkoutSession? {
        guard var session = store.load() else { return nil }
        
        session.togglePause()
        store.save(session)
        updateLiveActivity(for: session)
        
        return session
    }
}
