import SwiftUI

enum AppTab: Hashable {
    case home
    case profile
}

enum HomeRoute: Hashable {
    case workout
    case summary(id: UUID)
    case runDetail(id: UUID)
}

enum ProfileRoute: Hashable {
    case editData
    case notifications
    case support
    case about

}

@Observable
@MainActor
final class AppRouter {
    var selectedTab: AppTab = .home
    var homePath = NavigationPath()
    var profilePath = NavigationPath()

    func pushHome(_ route: HomeRoute) {
        selectedTab = .home
        homePath.append(route)
    }

    func popHome() {
        guard !homePath.isEmpty else { return }
        homePath.removeLast()
    }

    func popToHomeRoot() {
        homePath = NavigationPath()
    }

    func pushProfile(_ route: ProfileRoute) {
        selectedTab = .profile
        profilePath.append(route)
    }

    func popProfile() {
        guard !profilePath.isEmpty else { return }
        profilePath.removeLast()
    }
}
