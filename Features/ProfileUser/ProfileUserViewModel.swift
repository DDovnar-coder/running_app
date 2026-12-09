import Foundation

@Observable
@MainActor
final class ProfileUserViewModel {
    private(set) var runs: [RunModel] = []
    private(set) var userName: String = ""

    private let repository: RunRepository
    private let defaults: UserDefaults

    init(repository: RunRepository, defaults: UserDefaults) {
        self.repository = repository
        self.defaults = defaults
    }

    var displayName: String {
        let trimmed = userName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "" : trimmed
    }

    var totalRunsCount: Int {
        runs.count
    }

    var totalDuration: TimeInterval {
        RunStatistics.totalDuration(for: runs)
    }

    var weeklyRunsCount: Int {
        RunStatistics.weeklyRunsCount(from: runs)
    }

    func totalDistanceText(unit: DistanceUnit) -> String {
        let kilometers = RunStatistics.totalDistanceKilometers(for: runs)
        return unit.format(kilometers: kilometers)
    }

    func weeklyGoalProgress(goal: Int) -> Double {
        RunStatistics.goalProgress(completed: weeklyRunsCount, goal: goal)
    }

    func load() {
        runs = (try? repository.fetchAll()) ?? []
        userName = defaults.string(forKey: UserDefaultsKeys.userName) ?? ""
    }
}
