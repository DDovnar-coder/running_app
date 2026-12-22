import SwiftUI

@Observable
final class RunDetailViewModel {
    private(set) var run: RunModel?
    private(set) var saveError: Error?
    private let runRepository: RunRepository
    private let runID: UUID
    
    var isEditing = false
    var draft: RunFeedbackDraft = RunFeedbackDraft()
    
    init(runRepository: RunRepository, runID: UUID) {
        self.runRepository = runRepository
        self.runID = runID
    }
    
    var summaryText: String? {
        guard let run else { return nil }
        let date = run.startDate.formatted(.dateTime.day().month().hour().minute())
        return "\(date) — \(Duration.seconds(run.duration).formatted())"
    }
    
    var savedStep: Int {
        guard let comfort = run?.comfort else { return 0 }
        return min(max(comfort - 1, 0), 3)
    }
    
    var savedChips: [RunChip] {
        run?.chips.compactMap(RunChip.init(rawValue:)) ?? []
    }
    
    func startEditing() {
        guard let run else { return }
        
        draft = RunFeedbackDraft(comfort: run.comfort, chipKeys: run.chips, note: run.note)

        isEditing = true
    }
    
    func cancelEditing() {
        isEditing = false
    }
    
    func save() {
        do {
            try runRepository.update(
                id: runID,
                comfort: draft.comfort,
                note: draft.note,
                chips: draft.selectedChipKeys)
            run = try runRepository.fetch(id: runID)
            saveError = nil
            isEditing = false
        } catch {
            saveError = error
        }
    }
    
    func dismissSaveError() {
        saveError = nil
    }

    func fetchRun() {
        do {
            self.run = try runRepository.fetch(id: runID)
        } catch {
            print("Failed to fetch run: \(error)")
        }
    }
}
