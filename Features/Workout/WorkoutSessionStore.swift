import Foundation

enum WorkoutSessionStoreError: LocalizedError {
    case invalidStoredValue
    case decodingFailed(Error)
    case encodingFailed(Error)

    nonisolated var isLoadFailure: Bool {
        switch self {
        case .invalidStoredValue, .decodingFailed:
            return true
        case .encodingFailed:
            return false
        }
    }

    nonisolated var errorDescription: String? {
        if isLoadFailure {
            return String(localized: "activeWorkout.sessionError.read")
        } else {
            return String(localized: "activeWorkout.sessionError.write")
        }
    }
}

final class WorkoutSessionStore {
    private let defaults: UserDefaults
    
    init(defaults: UserDefaults) {
        self.defaults = defaults
    }
    
    var hasStoredSession: Bool {
        defaults.object(forKey: UserDefaultsKeys.activeWorkoutSession) != nil
    }

    func save(_ session: WorkoutSession) throws(WorkoutSessionStoreError) {
        let data: Data
        do {
            data = try JSONEncoder().encode(session)
        } catch {
            throw .encodingFailed(error)
        }
        defaults.set(data, forKey: UserDefaultsKeys.activeWorkoutSession)
    }
    
    func load() throws(WorkoutSessionStoreError) -> WorkoutSession? {
        guard let value = defaults.object(forKey: UserDefaultsKeys.activeWorkoutSession) else {
            return nil
        }
        guard let data = value as? Data else {
            throw .invalidStoredValue
        }

        do {
            return try JSONDecoder().decode(WorkoutSession.self, from: data)
        } catch {
            throw .decodingFailed(error)
        }
    }
    
    func clear() {
        defaults.removeObject(forKey: UserDefaultsKeys.activeWorkoutSession)
    }
}
