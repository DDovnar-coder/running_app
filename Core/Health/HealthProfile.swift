struct HealthProfile {
    let age: Int?
    let height: Double?
    let weight: Double?
    let biologicalSex: BiologicalSex?
}

enum BiologicalSex: String {
    case male
    case female
    case other
}
