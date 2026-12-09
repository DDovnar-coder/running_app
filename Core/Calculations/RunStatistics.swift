import Foundation

enum RunStatistics {
    // MARK: - Totals

    static func totalRuns(for runs: [RunModel]) -> Int {
        runs.count
    }

    static func totalDuration(for runs: [RunModel]) -> TimeInterval {
        runs.reduce(0) { $0 + $1.duration }
    }

    static func totalDistanceKilometers(for runs: [RunModel]) -> Double {
        // TODO: Compute real GPS distance once RunModel stores it.
        _ = runs
        return 0
    }

    // MARK: - Rolling window

    static func runs(
        inLastDays days: Int,
        from runs: [RunModel],
        now: Date = .now,
        calendar: Calendar = .current
    ) -> [RunModel] {
        guard days > 0 else { return [] }

        let threshold = calendar.date(byAdding: .day, value: -days, to: now) ?? now
        return runs.filter { $0.startDate >= threshold }
    }

    static func weeklyRuns(
        from runs: [RunModel],
        now: Date = .now,
        calendar: Calendar = .current
    ) -> [RunModel] {
        Self.runs(inLastDays: 7, from: runs, now: now, calendar: calendar)
    }

    static func weeklyRunsCount(
        from runs: [RunModel],
        now: Date = .now,
        calendar: Calendar = .current
    ) -> Int {
        weeklyRuns(from: runs, now: now, calendar: calendar).count
    }

    // MARK: - Weekly chart

    static func weeklyChartData(
        from runs: [RunModel],
        now: Date = .now,
        calendar: Calendar = .current
    ) -> [(id: Date, dayName: String, distance: Double)] {
        let weeklyRuns = weeklyRuns(from: runs, now: now, calendar: calendar)
        var result: [(id: Date, dayName: String, distance: Double)] = []

        for offset in (-6)...0 {
            guard let date = calendar.date(byAdding: .day, value: offset, to: now) else {
                continue
            }

            let dayName = date.formatted(.dateTime.weekday(.abbreviated))
            let runsInDay = weeklyRuns.filter { calendar.isDate($0.startDate, inSameDayAs: date) }

            // TODO: Sum real GPS distance once RunModel stores it.
            let dayDistance = 0.0
            _ = runsInDay

            result.append((id: date, dayName: dayName, distance: dayDistance))
        }

        return result
    }

    // MARK: - Formatting

    static func totalDistanceText(for runs: [RunModel], unit: DistanceUnit) -> String {
        // TODO: Replace with GPS distance once RunModel stores it.
        unit.format(kilometers: totalDistanceKilometers(for: runs))
    }

    static func weeklyDistanceText(
        from runs: [RunModel],
        unit: DistanceUnit,
        now: Date = .now,
        calendar: Calendar = .current
    ) -> String {
        // TODO: Sum GPS distance for weeklyRuns once RunModel stores it.
        _ = weeklyRuns(from: runs, now: now, calendar: calendar)
        return unit.format(kilometers: 0)
    }

    // MARK: - Goal

    static func goalProgress(completed: Int, goal: Int) -> Double {
        guard goal > 0 else { return 0 }
        return min(Double(completed) / Double(goal), 1)
    }
}
