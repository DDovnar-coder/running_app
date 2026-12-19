import Foundation
import Testing
@testable import running_app

@MainActor
struct WorkoutSessionTests {
    @Test
    func initialElapsedTime() {
        let start = Date()
        let session = WorkoutSession(startTime: start)

        #expect(session.elapsed(at: start) == 0)
    }
}
