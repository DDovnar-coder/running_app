import Foundation

final class WorkoutSessionStore {
    private let defaults: UserDefaults
    
    init(defaults: UserDefaults) {
        self.defaults = defaults
    }
    
    func save(_ session: WorkoutSession) {
        guard let data = try? JSONEncoder().encode(session) else { return }
        defaults.set(data, forKey: UserDefaultsKeys.activeWorkoutSession)
    }
    
    func load() -> WorkoutSession? {
        guard let data = defaults.data(forKey: UserDefaultsKeys.activeWorkoutSession) else { return nil }
        return try? JSONDecoder().decode(WorkoutSession.self, from: data)
    }
    
    func clear() {
        defaults.removeObject(forKey: UserDefaultsKeys.activeWorkoutSession)
    }
}
