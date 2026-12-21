import SwiftUI

@Observable
final class ActiveWorkoutViewModel {
    private let workoutTimer = WorkoutTimer()
    private let repository: RunRepository
    private let defaults: UserDefaults
    private let workoutService: WorkoutService
    
    private let liveActivityManager: LiveActivityManager
    private var lastLiveActivityUpdate: Date?
    
    private(set) var session: WorkoutSession?
    private(set) var sessionError: WorkoutSessionStoreError?
    private(set) var saveError: Error?
    private let store: WorkoutSessionStore
    
    var isPaused: Bool {
        session?.pausedAt != nil
    }
    
    init(
        repository: RunRepository,
        defaults: UserDefaults,
        liveActivityManager: LiveActivityManager,
        store: WorkoutSessionStore,
        workoutService: WorkoutService
    ) {
        self.repository = repository
        self.defaults = defaults
        self.liveActivityManager = liveActivityManager
        self.store = store
        self.workoutService = workoutService
        
        workoutTimer.onTick = { [weak self] in
            self?.updateLiveActivityIfNeeded()
        }
    }
    
    // MARK: - Состояние для отображения
    var elapsedText: String {
        _ = workoutTimer.tickCount
        return Duration.seconds(session?.elapsed() ?? 0).formatted()
    }
    // MARK: - Действия
    
    private func start() throws(WorkoutSessionStoreError) {
        lastLiveActivityUpdate = nil
        let newSession = WorkoutSession(startTime: .now)
        try store.save(newSession)
        session = newSession
        workoutTimer.start()
        liveActivityManager.startWorkout(session: newSession)
    }
    
    func togglePause() {
        guard sessionError == nil, session?.pendingSave == nil else { return }
        do {
            session = try workoutService.togglePause()
            syncTimerWithSession()
        } catch {
            handleSessionError(error)
        }
    }
    
    func refresh() {
        guard session != nil, sessionError == nil else { return }
        reloadSession()
    }

    private func reloadSession() {
        do {
            session = try workoutService.currentSession()
            sessionError = nil
            syncTimerWithSession()
        } catch {
            handleSessionError(error)
        }
    }

    func retrySession() {
        if session == nil {
            startOrRestore()
        } else {
            reloadSession()
        }
    }
    
    private func syncTimerWithSession() {
        if session == nil || isPaused || session?.pendingSave != nil {
            workoutTimer.stop()
        } else {
            workoutTimer.start()
        }
    }

    func finish() -> UUID? {
        guard sessionError == nil else { return nil }
        do {
            guard var current = try workoutService.currentSession() else { return nil }
            let now = Date()
            let calories = Int(workoutService.calories(for: current, at: now).rounded())
            current.markPendingSave(calories: calories, at: now)
            try store.save(current)
            session = current
            workoutTimer.stop()
            workoutService.updateLiveActivity(for: current)
        } catch {
            handleSessionError(error)
            return nil
        }

        guard let session, let pending = session.pendingSave, let id = pending.runID else { return nil }
        let run = RunModel(
            id: id,
            startDate: session.startTime,
            duration: pending.duration,
            calories: pending.calories
        )

        do {
            if try repository.fetch(id: id) == nil {
                try repository.save(run)
            }
        } catch {
            saveError = error
            return nil
        }

        store.clear()
        self.session = nil
        saveError = nil
        liveActivityManager.stopWorkout()
        return id
    }
    
    func startOrRestore() {
        guard session == nil else { return }
        do {
            if let saved = try store.load() {
                restore(saved)
            } else {
                try start()
            }
            sessionError = nil
        } catch {
            handleSessionError(error)
        }
    }

    // Удаление выполняется только после явного подтверждения в интерфейсе.
    func discardUnreadableSession() -> Bool {
        guard sessionError?.isLoadFailure == true else { return false }

        do {
            if let saved = try store.load() {
                restore(saved)
                sessionError = nil
                return false
            }
        } catch {
            // Сессия по-прежнему не читается. Пользователь подтвердил удаление.
        }

        workoutTimer.stop()
        store.clear()
        session = nil
        sessionError = nil
        saveError = nil
        liveActivityManager.stopWorkout()
        return true
    }
    
    private func restore(_ saved: WorkoutSession) {
        session = saved
        syncTimerWithSession()
        liveActivityManager.restoreOrStart(session: saved)
        if saved.pendingSave != nil {
            workoutService.updateLiveActivity(for: saved)
        }
    }
    
    // MARK: - Приватное
    
    private func handleSessionError(_ error: WorkoutSessionStoreError) {
        workoutTimer.stop()
        sessionError = error
    }

    private func updateLiveActivityIfNeeded() {
        let now = Date()
        if let last = lastLiveActivityUpdate, now.timeIntervalSince(last) < 15 { return }
        lastLiveActivityUpdate = now
        
        // Источник правды — хранилище: пауза могла прийти из виджета.
        do {
            guard let current = try workoutService.currentSession() else { return }
            workoutService.updateLiveActivity(for: current)
        } catch {
            handleSessionError(error)
        }
    }
}
