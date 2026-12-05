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
        case .male: "datainput.gender.male"
        case .female: "datainput.gender.female"
        case .other: "datainput.gender.other"
        }
    }
}
