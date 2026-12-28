import Foundation
import Observation

enum AppPhase: String, Hashable {
    case welcome
    case profileSetup
    case main
}

@Observable
@MainActor
final class AppFlow {
    private(set) var phase: AppPhase {
        didSet {
            defaults.set(phase.rawValue, forKey: UserDefaultsKeys.appPhase)
        }
    }

    private let defaults: UserDefaults

    init(defaults: UserDefaults) {
        self.defaults = defaults

        if let raw = defaults.string(forKey: UserDefaultsKeys.appPhase),
           let saved = AppPhase(rawValue: raw) {
            phase = saved
        } else {
            phase = .welcome
        }
    }

    func completeWelcome() {
        phase = .profileSetup
    }

    func completeProfile() {
        phase = .main
    }
}
