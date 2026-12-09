import SwiftUI

@Observable
final class MainViewModel {
    private(set) var runs: [RunModel] = []
    var runToDelete: RunModel?
    
    private let repository: RunRepository
    
    init(repository: RunRepository) {
        self.repository = repository
    }
    
    // MARK: - Состояние для отображения
    
    var isEmpty: Bool { runs.isEmpty }
    
    var totalDuration: TimeInterval {
        RunStatistics.totalDuration(for: runs)
    }
    
    func dateText(for run: RunModel) -> String {
        run.startDate.formatted(.dateTime.day().month().hour().minute())
    }
    
    func durationText(for run: RunModel) -> String {
        Duration.seconds(run.duration).formatted()
    }
    
    // MARK: - Действия
    
    var weeklyRunsCount: Int {
        RunStatistics.weeklyRunsCount(from: runs)
    }
    
    var weeklyTotalDistanceString: String {
        // GPS distance is not stored in RunModel yet.
        return "_"
    }
    
    var chartData: [(id: Date, dayName: String, distance: Double)] {
        RunStatistics.weeklyChartData(from: runs)
    }
    
    func loadRuns() {
        runs = (try? repository.fetchAll()) ?? []
    }
    
    func requestDelete(at offsets: IndexSet) {
        if let index = offsets.first {
            runToDelete = runs[index]
        }
    }
    
    func confirmDelete(_ run: RunModel) {
        do {
            try repository.delete(id: run.id)
            loadRuns()
        } catch {
            print(error)
        }
    }
}
