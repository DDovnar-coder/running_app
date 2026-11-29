import SwiftUI

@MainActor
@Observable
final class DataInputViewModel {
    var age = ""
    var height = ""
    var weight = ""
    
    var gender: BiologicalSex?
    
    var didAttemptSave = false
    
    let mode: DataInputMode
    
    var isLoadingHealthData = false
    var healthDataError: LocalizedStringKey?
    
    private let defaults: UserDefaults
    private let healthService: HealthService
    private var didLoadHealthData = false
    
    
    init(
        mode: DataInputMode,
        defaults: UserDefaults,
        healthService: HealthService
    ) {
        
        self.mode = mode
        self.defaults = defaults
        self.healthService = healthService
        
        age = defaults.object(forKey: UserDefaultsKeys.userAge)
            .map { String(describing: $0) } ?? ""
        
        height = defaults.object(forKey: UserDefaultsKeys.userHeight)
            .map { String(describing: $0) } ?? ""
        
        weight = defaults.object(forKey: UserDefaultsKeys.userWeight)
            .map { String(describing: $0) } ?? ""
        
        gender = defaults.string(forKey: UserDefaultsKeys.userGender)
            .flatMap(BiologicalSex.init(rawValue:))
        
    }
    
    private func numberError(_ text: String, max: Int, key: String) -> LocalizedStringKey? {
        guard let value = Int(text), value > 0, value < max else {
            return LocalizedStringKey(key)
        }
        return nil
    }
    
    var ageError: LocalizedStringKey? { numberError(age, max: 120, key: "datainput.age.error") }
    var heightError: LocalizedStringKey? { numberError(height, max: 300, key: "datainput.height.error") }
    var weightError: LocalizedStringKey? { numberError(weight, max: 300, key: "datainput.weight.error") }
    
    var genderError: String? {
        guard gender == .male || gender == .female else {
            return NSLocalizedString("datainput.gender.error", comment: "")
        }
        return nil
    }
    
    var isFormValid: Bool {
        ageError == nil && heightError == nil && weightError == nil && genderError == nil
    }
    
    var firstEmptyField: Field? {
        if age.isEmpty { return .age }
        if height.isEmpty { return .height }
        if weight.isEmpty { return .weight }
        return nil
    }
    
    func save() -> Bool {
        guard isFormValid,
              let ageValue = Int(age),
              let heightValue = Int(height),
              let weightValue = Int(weight),
              let gender else {
            
            didAttemptSave = true
            return false
        }
        
        defaults.set(ageValue, forKey: UserDefaultsKeys.userAge)
        defaults.set(heightValue, forKey: UserDefaultsKeys.userHeight)
        defaults.set(weightValue, forKey: UserDefaultsKeys.userWeight)
        
        defaults.set(gender.rawValue, forKey: UserDefaultsKeys.userGender)
        
        return true
    }
    
    func loadHealthData() async {
        guard mode == .onboarding,
              !didLoadHealthData,
              !isLoadingHealthData else {
            return
        }
        
        isLoadingHealthData = true
        healthDataError = nil
        
        defer {
            isLoadingHealthData = false
        }
        
        do {
            try await healthService.requestAccess()
            
            let profile = try await healthService.fetchProfile()
            
            if age.isEmpty, let value = profile.age {
                age = String(value)
            }
            
            if height.isEmpty, let value = profile.height {
                height = String(Int(value))
            }
            
            if weight.isEmpty, let value = profile.weight {
                weight = String(Int(value))
            }
            
            if gender == nil, let value = profile.biologicalSex {
                switch value {
                case .male:
                    gender = .male
                case .female:
                    gender = .female
                case .other:
                    break
                }
            }
            
            didLoadHealthData = true
        } catch {
            healthDataError = "datainput.health.error"
        }
    }
}
