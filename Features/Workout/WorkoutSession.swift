import SwiftUI

struct WorkoutSession: Codable {
    struct PendingSave: Codable {
        let duration: TimeInterval
        let calories: Int
        // Может отсутствовать в сессиях, сохранённых до добавления идентификатора забега.
        let runID: UUID?
    }

    let startTime: Date
    var pausedAt: Date?
    var totalPausedDuration: TimeInterval = 0
    private(set) var pendingSave: PendingSave?
    
    var timerStart: Date {
        startTime.addingTimeInterval(totalPausedDuration)
    }
    
    func elapsed(at now: Date = .now) -> TimeInterval {
        if let pendingSave {
            return pendingSave.duration
        }
        let end = pausedAt ?? now
        
        return end.timeIntervalSince(startTime) - totalPausedDuration
    }
    
    mutating func pause(at now: Date = .now) {
        guard pendingSave == nil, pausedAt == nil else { return }
        pausedAt = now
    }
    
    mutating func togglePause(at now: Date = .now) {
        if pausedAt == nil {
            pause(at: now)
        } else {
            resume(at: now)
        }
    }
    
    mutating func resume(at now: Date = .now) {
        guard pendingSave == nil, let pausedAt else { return }
        totalPausedDuration += now.timeIntervalSince(pausedAt)
        self.pausedAt = nil
    }

    mutating func markPendingSave(calories: Int, at now: Date = .now) {
        if let pendingSave {
            if pendingSave.runID == nil {
                self.pendingSave = PendingSave(
                    duration: pendingSave.duration,
                    calories: pendingSave.calories,
                    runID: UUID()
                )
            }
            return
        }
        pause(at: now)
        pendingSave = PendingSave(
            duration: elapsed(at: now),
            calories: calories,
            runID: UUID()
        )
    }
}
