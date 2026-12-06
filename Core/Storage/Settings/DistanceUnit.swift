
import SwiftUI

enum DistanceUnit: String, CaseIterable, Identifiable {
    case km, miles
    
    var id: Self { self }
    var symbol: String {  }
    var title: LocalizedStringKey {  }
    
    func convert(kilometers: Double) -> Double { }
    func format(kilometers: Double) -> String { }
}
