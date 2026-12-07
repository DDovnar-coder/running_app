import SwiftUI

enum AppTheme: String, CaseIterable, Identifiable {
    case system, light, dark

    var id: Self { self }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light:  .light
        case .dark:   .dark
        }
    }

    var title: LocalizedStringKey {
        switch self {
        case .system: "settings.theme.system"
        case .light:  "settings.theme.light"
        case .dark:   "settings.theme.dark"
        }
    }
}
