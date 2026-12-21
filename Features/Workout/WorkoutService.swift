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
    
    func calories(for session: WorkoutSession, at now: Date = .now) -> Double {
        if let pendingSave = session.pendingSave {
            return Double(pendingSave.calories)
        }
        let weightKg = defaults.double(forKey: UserDefaultsKeys.userWeight)
            
        guard weightKg > 0 else { return 0 }
        
        let calories = calculateCalories(duration: session.elapsed(at: now), weightKg: weightKg)
        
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
    
    func currentSession() throws(WorkoutSessionStoreError) -> WorkoutSession? {
        try store.load()
    }
    
    func togglePause() throws(WorkoutSessionStoreError) -> WorkoutSession? {
        guard var session = try store.load() else { return nil }
        
        session.togglePause()
        try store.save(session)
        updateLiveActivity(for: session)
        
        return session
    }
}
