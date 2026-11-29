import Foundation

struct RunFeedbackDraft {
    static let stepCount = 4

    private(set) var selectedChips: Set<RunChip> = []

    var currentStep = 0
    var hasRated = false
    var ownThought = ""

    var comfort: Int? {
        hasRated ? currentStep + 1 : nil
    }

    var selectedChipKeys: [String] {
        RunChip.allCases.filter { selectedChips.contains($0) }.map(\.rawValue)
    }

    var note: String? {
        let trimmed = ownThought.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }

    func isSelected(_ chip: RunChip) -> Bool {
        selectedChips.contains(chip)
    }

    mutating func toggle(_ chip: RunChip) {
        if selectedChips.contains(chip) {
            selectedChips.remove(chip)
        } else {
            selectedChips.insert(chip)
        }
    }
}

extension RunFeedbackDraft {
    init(comfort: Int?, chipKeys: [String], note: String?) {
        hasRated = comfort != nil
        currentStep = min(max((comfort ?? 1) - 1, 0), Self.stepCount - 1)
        selectedChips = Set(chipKeys.compactMap(RunChip.init(rawValue:)))
        ownThought = note ?? ""
    }
}
