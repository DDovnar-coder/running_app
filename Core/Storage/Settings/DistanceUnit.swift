import SwiftUI

enum DistanceUnit: String, CaseIterable, Identifiable {
    case km, miles

    var id: Self { self }

    var symbol: String {
        switch self {
        case .km:    "km"
        case .miles: "mi"
        }
    }

    var title: LocalizedStringKey {
        switch self {
        case .km:    "settings.units.km"
        case .miles: "settings.units.miles"
        }
    }

    func convert(kilometers: Double) -> Double {
        switch self {
        case .km:    kilometers
        case .miles: kilometers / 1.609344
        }
    }

    func format(kilometers: Double) -> String {
        String(format: "%.1f %@", convert(kilometers: kilometers), symbol)
    }
}
