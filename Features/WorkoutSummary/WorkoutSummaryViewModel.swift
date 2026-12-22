import SwiftUI

@Observable
final class WorkoutSummaryViewModel {
    private(set) var run: RunModel?
    private(set) var isDeleted = false
    private(set) var deleteError: Error?
    
    private let repository: RunRepository
    private let runID: UUID
    
    var draft: RunFeedbackDraft = RunFeedbackDraft()

    init(repository: RunRepository, runID: UUID) {
        self.repository = repository
        self.runID = runID
    }
    
    // MARK: - Состояние для отображения

    var periodText: String? {
        guard let run else { return nil }
        let endDate = run.startDate.addingTimeInterval(run.duration)
        let start = run.startDate.formatted(.dateTime.day().month().hour().minute())
        let end = endDate.formatted(.dateTime.hour().minute())
        return "\(start) — \(end)"
    }

    // MARK: - Действия

    func load() {
        do {
            run = try repository.fetch(id: runID)
        } catch {
            print("Failed to fetch latest run: \(error)")
        }
    }

    func saveRating() {
        guard !isDeleted else { return }
        do {
            try repository.update(
                id: runID,
                comfort: draft.comfort,
                note: draft.note,
                chips: draft.selectedChipKeys
            )
        } catch {
            print("update failed:", error)
        }
    }

    /// Возвращает true, если забег удалён и можно уходить с экрана
    func deleteRun() -> Bool {
        do {
            try repository.delete(id: runID)
            isDeleted = true
            deleteError = nil
            return true
        } catch {
            deleteError = error
            return false
        }
    }

    func dismissDeleteError() {
        deleteError = nil
    }
}
