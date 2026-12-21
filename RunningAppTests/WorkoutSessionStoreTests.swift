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

    @Test
    func failedRunSaveKeepsFrozenSessionForRetryAfterRestore() throws {
        try withStore { store, defaults in
            let repository = TestRunRepository()
            let liveActivityManager = LiveActivityManager()
            let service = WorkoutService(
                store: store,
                liveActivityManager: liveActivityManager,
                defaults: defaults
            )
            let start = Date.now.addingTimeInterval(-600)
            try store.save(WorkoutSession(startTime: start))
            defaults.set(70, forKey: UserDefaultsKeys.userWeight)
            repository.failSave = true

            let viewModel = ActiveWorkoutViewModel(
                repository: repository,
                defaults: defaults,
                liveActivityManager: liveActivityManager,
                store: store,
                workoutService: service
            )
            viewModel.startOrRestore()

            #expect(viewModel.finish() == nil)
            #expect(viewModel.saveError != nil)
            #expect(viewModel.isPaused)
            #expect(store.hasStoredSession)
            #expect(repository.savedRuns.isEmpty)

            let saved = try #require(try store.load())
            let pending = try #require(saved.pendingSave)
            let runID = try #require(pending.runID)
            #expect(pending.duration > 0)
            #expect(pending.calories > 0)
            #expect(saved.elapsed(at: .now.addingTimeInterval(600)) == pending.duration)
            viewModel.togglePause()
            #expect(viewModel.isPaused)

            defaults.set(120, forKey: UserDefaultsKeys.userWeight)
            #expect(viewModel.finish() == nil)
            let retried = try #require(try store.load()?.pendingSave)
            #expect(retried.runID == runID)
            #expect(retried.duration == pending.duration)
            #expect(retried.calories == pending.calories)

            let restoredViewModel = ActiveWorkoutViewModel(
                repository: repository,
                defaults: defaults,
                liveActivityManager: liveActivityManager,
                store: store,
                workoutService: service
            )
            restoredViewModel.startOrRestore()
            repository.failSave = false

            #expect(restoredViewModel.finish() == runID)
            #expect(restoredViewModel.saveError == nil)
            #expect(restoredViewModel.session == nil)
            #expect(!store.hasStoredSession)
            #expect(repository.savedRuns.count == 1)
            let run = try #require(repository.savedRuns.first)
            #expect(run.id == runID)
            #expect(run.startDate == start)
            #expect(run.duration == pending.duration)
            #expect(run.calories == pending.calories)
        }
    }

    @Test
    func alreadySavedRunClearsPendingSessionWithoutDuplicate() throws {
        try withStore { store, defaults in
            let repository = TestRunRepository()
            let liveActivityManager = LiveActivityManager()
            let service = WorkoutService(
                store: store,
                liveActivityManager: liveActivityManager,
                defaults: defaults
            )
            let start = Date(timeIntervalSince1970: 0)
            var session = WorkoutSession(startTime: start)
            session.markPendingSave(calories: 100, at: start.addingTimeInterval(600))
            let runID = try #require(session.pendingSave?.runID)
            try store.save(session)
            try repository.save(RunModel(id: runID, startDate: start, duration: 600, calories: 100))

            let viewModel = ActiveWorkoutViewModel(
                repository: repository,
                defaults: defaults,
                liveActivityManager: liveActivityManager,
                store: store,
                workoutService: service
            )
            viewModel.startOrRestore()

            #expect(viewModel.finish() == runID)
            #expect(repository.savedRuns.count == 1)
            #expect(!store.hasStoredSession)
            #expect(viewModel.session == nil)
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
    var failSave = false

    func save(_ run: RunModel) throws {
        if failSave {
            throw CocoaError(.fileWriteUnknown)
        }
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
