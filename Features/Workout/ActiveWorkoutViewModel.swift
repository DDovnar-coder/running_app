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
    
    func start() {
        lastLiveActivityUpdate = nil
        let newSession = WorkoutSession(startTime: .now)
        session = newSession
        store.save(newSession)
        workoutTimer.start()
        liveActivityManager.startWorkout(session: newSession)
    }
    
    func togglePause() {
        session = workoutService.togglePause()

        syncTimerWithSession()
    }
    
    func refresh() {
        guard session != nil else { return }
        
        session = workoutService.currentSession()
        
        syncTimerWithSession()
    }
    
    private func syncTimerWithSession() {
        if isPaused {
            workoutTimer.stop()
        } else {
            workoutTimer.start()
        }
    }

    // Сохраняет забег и останавливает таймер.
    // Возвращает id сохранённого забега, чтобы View могла открыть итоги.
    func finish() -> UUID? {
        let id = saveRun()
        workoutTimer.stop()
        session = nil
        store.clear()
        liveActivityManager.stopWorkout()
        return id
    }
    
    func startOrRestore() {
        guard session == nil else { return }
        if let saved = store.load() {
            restore(saved)
        } else {
            start()
        }
    }
    
    private func restore(_ saved: WorkoutSession) {
        session = saved
        syncTimerWithSession()
        liveActivityManager.restoreOrStart(session: saved)
    }
    
    // MARK: - Приватное
    
    private func updateLiveActivityIfNeeded() {
        let now = Date()
        if let last = lastLiveActivityUpdate, now.timeIntervalSince(last) < 15 { return }
        lastLiveActivityUpdate = now
        
        // Источник правды — хранилище: пауза могла прийти из виджета.
        guard let current = workoutService.currentSession() else { return }
        workoutService.updateLiveActivity(for: current)
    }
    
    private func saveRun() -> UUID? {
        guard let session else { return nil }
        
        let run = RunModel(
            startDate: session.startTime,
            duration: session.elapsed(),
            calories: Int(workoutService.calories(for: session).rounded())
        )
        
        do {
            try repository.save(run)
            
            return run.id
        } catch {
            print("Ошибка сохранения записи: \(error)")
        }
        
        return nil
    }
}
