import SwiftUI

struct HealthProfile {
    let age: Int?
    let height: Double?
    let weight: Double?
    let biologicalSex: BiologicalSex?
}

enum BiologicalSex: String, CaseIterable, Identifiable {
    case male
    case female
    case other
    
    var id: Self { self }
    
    static var selectableCases: [BiologicalSex] {
        [.male, .female]
    }
    
    var localizedTitle: LocalizedStringKey {
        switch self {
        case .male:
            return "datainput.gender.male"
        case .female:
            return "datainput.gender.female"
        case .other:
            return "datainput.gender.other"
        }
    }
}
