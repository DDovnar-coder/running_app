import Foundation
import Testing
@testable import running_app

@MainActor
struct WorkoutSessionStoreTests {
    @Test
    func missingSessionReturnsNil() throws {
        try withStore { store, _ in
            let session = try store.load()
            #expect(store.hasStoredSession == false)
            #expect(session == nil)
        }
    }

    @Test
    func savedSessionCanBeLoadedAndCleared() throws {
        try withStore { store, _ in
            let start = Date(timeIntervalSince1970: 0)
            var session = WorkoutSession(startTime: start)
            session.pause(at: start.addingTimeInterval(60))
            session.resume(at: start.addingTimeInterval(90))
            session.pause(at: start.addingTimeInterval(120))

            try store.save(session)
            let loaded = try store.load()
            let restored = try #require(loaded)

            #expect(store.hasStoredSession)
            #expect(restored.startTime == session.startTime)
            #expect(restored.pausedAt == session.pausedAt)
            #expect(restored.totalPausedDuration == 30)

            store.clear()

            let cleared = try store.load()
            #expect(store.hasStoredSession == false)
            #expect(cleared == nil)
        }
    }

    @Test
    func corruptedDataThrowsAndRemainsInStorage() throws {
        try withStore { store, defaults in
            let corrupted = Data("invalid JSON".utf8)
            defaults.set(corrupted, forKey: UserDefaultsKeys.activeWorkoutSession)

            #expect(store.hasStoredSession)
            #expect(throws: WorkoutSessionStoreError.self) {
                try store.load()
            }
            #expect(defaults.data(forKey: UserDefaultsKeys.activeWorkoutSession) == corrupted)
        }
    }

    @Test
    func wrongStoredTypeThrows() throws {
        try withStore { store, defaults in
            defaults.set("unexpected value", forKey: UserDefaultsKeys.activeWorkoutSession)

            #expect(store.hasStoredSession)
            #expect(throws: WorkoutSessionStoreError.self) {
                try store.load()
            }
            #expect(defaults.string(forKey: UserDefaultsKeys.activeWorkoutSession) == "unexpected value")
        }
    }

    @Test
    func encodingFailureKeepsLastSavedSession() throws {
        try withStore { store, defaults in
            let original = WorkoutSession(startTime: Date(timeIntervalSince1970: 0))
            try store.save(original)
            let originalData = defaults.data(forKey: UserDefaultsKeys.activeWorkoutSession)

            // JSONEncoder не может сохранить бесконечное значение Double.
            var invalid = original
            invalid.totalPausedDuration = .infinity

            #expect(throws: WorkoutSessionStoreError.self) {
                try store.save(invalid)
            }
            #expect(defaults.data(forKey: UserDefaultsKeys.activeWorkoutSession) == originalData)
            let restored = try store.load()
            #expect(restored?.totalPausedDuration == 0)
        }
    }

    @Test
    func togglePauseWithCorruptedSessionThrows() throws {
        try withStore { store, defaults in
            let corrupted = Data("invalid JSON".utf8)
            defaults.set(corrupted, forKey: UserDefaultsKeys.activeWorkoutSession)
            let service = WorkoutService(
                store: store,
                liveActivityManager: LiveActivityManager(),
                defaults: defaults
            )

            #expect(throws: WorkoutSessionStoreError.self) {
                try service.togglePause()
            }
            #expect(defaults.data(forKey: UserDefaultsKeys.activeWorkoutSession) == corrupted)
        }
    }

    @Test
    func corruptedSessionPreventsStartingAndFinishingWorkout() throws {
        try withStore { store, defaults in
            let corrupted = Data("invalid JSON".utf8)
            defaults.set(corrupted, forKey: UserDefaultsKeys.activeWorkoutSession)
            let repository = TestRunRepository()
            let liveActivityManager = LiveActivityManager()
            let service = WorkoutService(
                store: store,
                liveActivityManager: liveActivityManager,
                defaults: defaults
            )
            let viewModel = ActiveWorkoutViewModel(
                repository: repository,
                defaults: defaults,
                liveActivityManager: liveActivityManager,
                store: store,
                workoutService: service
            )

            viewModel.startOrRestore()

            #expect(viewModel.session == nil)
            #expect(viewModel.sessionError?.isLoadFailure == true)

            viewModel.retrySession()
            viewModel.togglePause()

            #expect(viewModel.finish() == nil)
            #expect(viewModel.sessionError?.isLoadFailure == true)
            #expect(repository.savedRuns.isEmpty)
            #expect(defaults.data(forKey: UserDefaultsKeys.activeWorkoutSession) == corrupted)
        }
    }

    private func withStore(_ test: (WorkoutSessionStore, UserDefaults) throws -> Void) throws {
        let suiteName = "WorkoutSessionStoreTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        try test(WorkoutSessionStore(defaults: defaults), defaults)
    }
}

@MainActor
private final class TestRunRepository: RunRepository {
    private(set) var savedRuns: [RunModel] = []

    func save(_ run: RunModel) throws {
        savedRuns.append(run)
    }

    func fetchAll() throws -> [RunModel] {
        savedRuns
    }

    func fetch(id: RunModel.ID) throws -> RunModel? {
        savedRuns.first { $0.id == id }
    }

    func delete(id: RunModel.ID) throws {}

    func update(id: RunModel.ID, comfort: Int?, note: String?, chips: [String]) throws {}
}
