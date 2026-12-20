import AppIntents

struct TogglePauseIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Pause or resume workout"

    @MainActor
    func perform() async throws -> some IntentResult {
        let defaults = UserDefaults.standard
        let service = WorkoutService(
            store: WorkoutSessionStore(defaults: defaults),
            liveActivityManager: LiveActivityManager(),
            defaults: defaults
        )
        _ = try service.togglePause()
        return .result()
    }
}

struct StopWorkoutIntent: LiveActivityIntent {
    static var title: LocalizedStringResource = "Open workout to stop"
    static var openAppWhenRun: Bool = true

    func perform() async throws -> some IntentResult {
        .result()
    }
}

