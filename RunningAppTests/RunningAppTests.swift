import Foundation
import Testing
@testable import running_app

@MainActor
struct WorkoutSessionTests {
    private let start = Date(timeIntervalSince1970: 0)

    @Test
    func initialElapsedTime() {
        let session = WorkoutSession(startTime: start)

        #expect(session.elapsed(at: start) == 0)
    }

    @Test
    func elapsedTimeWhileRunning() {
        let session = WorkoutSession(startTime: start)

        #expect(session.elapsed(at: start.addingTimeInterval(60)) == 60)
    }

    @Test
    func elapsedTimeWhilePaused() {
        var session = WorkoutSession(startTime: start)
        let pauseTime = start.addingTimeInterval(60)

        session.pause(at: pauseTime)

        #expect(session.pausedAt == pauseTime)
        #expect(session.elapsed(at: pauseTime) == 60)
        #expect(session.elapsed(at: start.addingTimeInterval(90)) == 60)
    }

    @Test
    func elapsedTimeAfterResume() {
        var session = WorkoutSession(startTime: start)

        session.pause(at: start.addingTimeInterval(60))
        session.resume(at: start.addingTimeInterval(90))

        #expect(session.pausedAt == nil)
        #expect(session.totalPausedDuration == 30)
        #expect(session.elapsed(at: start.addingTimeInterval(90)) == 60)
        #expect(session.elapsed(at: start.addingTimeInterval(110)) == 80)
        #expect(session.timerStart == start.addingTimeInterval(30))
    }

    @Test
    func elapsedTimeAfterMultiplePauses() {
        var session = WorkoutSession(startTime: start)

        // Первая пауза длится 30 секунд, вторая — 20.
        session.pause(at: start.addingTimeInterval(60))
        session.resume(at: start.addingTimeInterval(90))
        session.pause(at: start.addingTimeInterval(120))

        #expect(session.elapsed(at: start.addingTimeInterval(140)) == 90)

        session.resume(at: start.addingTimeInterval(140))

        #expect(session.totalPausedDuration == 50)
        #expect(session.pausedAt == nil)
        #expect(session.timerStart == start.addingTimeInterval(50))

        // Из 160 календарных секунд только 110 были активными.
        #expect(session.elapsed(at: start.addingTimeInterval(160)) == 110)
    }

    @Test
    func repeatedPauseKeepsOriginalPauseTime() {
        var session = WorkoutSession(startTime: start)
        let firstPause = start.addingTimeInterval(60)

        session.pause(at: firstPause)
        session.pause(at: start.addingTimeInterval(90))

        #expect(session.pausedAt == firstPause)
        #expect(session.elapsed(at: start.addingTimeInterval(120)) == 60)
    }

    @Test
    func resumeWhileRunningDoesNotChangeSession() {
        var session = WorkoutSession(startTime: start)

        session.resume(at: start.addingTimeInterval(60))

        #expect(session.pausedAt == nil)
        #expect(session.totalPausedDuration == 0)
        #expect(session.timerStart == start)
        #expect(session.elapsed(at: start.addingTimeInterval(90)) == 90)
    }

    @Test
    func togglePauseChangesStateInBothDirections() {
        var session = WorkoutSession(startTime: start)
        let pauseTime = start.addingTimeInterval(60)

        session.togglePause(at: pauseTime)

        #expect(session.pausedAt == pauseTime)
        #expect(session.elapsed(at: start.addingTimeInterval(90)) == 60)

        session.togglePause(at: start.addingTimeInterval(90))

        #expect(session.pausedAt == nil)
        #expect(session.totalPausedDuration == 30)
        #expect(session.elapsed(at: start.addingTimeInterval(110)) == 80)
    }
}
