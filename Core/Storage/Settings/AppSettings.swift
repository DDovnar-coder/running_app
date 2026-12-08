import SwiftUI

@Observable
@MainActor
final class AppSettings {
    static let weeklyRunGoalRange = 1...7
    static let defaultWeeklyRunGoal = 3
    
    var theme: AppTheme {
        didSet {
            defaults.set(theme.rawValue, forKey: UserDefaultsKeys.appTheme)
        }
    }
    
    var distanceUnit: DistanceUnit {
        didSet {
            defaults.set(distanceUnit.rawValue, forKey: UserDefaultsKeys.distanceUnit)
        }
    }
    
    var weeklyRunGoal: Int {
        didSet {
            let clamped = Self.clamp(weeklyRunGoal)
            
            if clamped != weeklyRunGoal {
                weeklyRunGoal = clamped
            }
            
            defaults.set(weeklyRunGoal, forKey: UserDefaultsKeys.weeklyRunGoal)
        }
    }
    
    private let defaults: UserDefaults
    
    init(defaults: UserDefaults) {
        self.defaults = defaults
        
        theme = defaults.string(forKey: UserDefaultsKeys.appTheme)
            .flatMap(AppTheme.init(rawValue:)) ?? .system
        
        distanceUnit = defaults.string(forKey: UserDefaultsKeys.distanceUnit)
            .flatMap(DistanceUnit.init(rawValue:)) ?? .km
        
        let savedGoal = defaults.object(forKey: UserDefaultsKeys.weeklyRunGoal) as? Int
        weeklyRunGoal = Self.clamp(savedGoal ?? Self.defaultWeeklyRunGoal)
    }
    
    private static func clamp(_ value: Int) -> Int {
        min(max(value, weeklyRunGoalRange.lowerBound), weeklyRunGoalRange.upperBound)
    }
}
