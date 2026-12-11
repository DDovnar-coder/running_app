import SwiftUI

struct MainTabView: View {
    @Environment(AppRouter.self) private var router
    let container: AppContainer
    
    var body: some View {
        @Bindable var router = router
        
        TabView(selection: $router.selectedTab) {
            NavigationStack(path: $router.homePath) {
                MainView(viewModel: container.makeMainViewModel())
                    .navigationDestination(for: HomeRoute.self) { route in
                        switch route {
                        case .workout:
                            ActiveWorkoutView(viewModel: container.makeActiveWorkoutViewModel())
                                .toolbar(.hidden, for: .tabBar)
                        case .summary(let id):
                            WorkoutSummaryView(viewModel: container.makeWorkoutSummaryViewModel(runID: id))
                                .toolbar(.hidden, for: .tabBar)
                        case .runDetail(let id):
                            RunDetailView(viewModel: container.makeRunDetailViewModel(runID: id))
                        }
                    }
            }
            .tabItem {
                Label("tab.home", systemImage: "figure.run")
            }
            .tag(AppTab.home)
            
            NavigationStack(path: $router.profilePath) {
                ProfileUserView(viewModel: container.makeProfileUserViewModel())
                    .navigationDestination(for: ProfileRoute.self) { route in
                        switch route {
                        case .editData:
                            DataInputView(viewModel: container.makeDataInputViewModel(mode: .edit))
                        case .notifications:
                            // TODO: заменить на экран уведомлений
                            Text("profileUser.notifications")
                                .navigationTitle("profileUser.notifications")
                        case .support:
                            // TODO: заменить на экран помощи и поддержки
                            Text("profileUser.support")
                                .navigationTitle("profileUser.support")
                        case .about:
                            // TODO: заменить на экран «О приложении»
                            Text("profileUser.about")
                                .navigationTitle("profileUser.about")
                        }
                    }
            }
            .tabItem {
                Label("tab.profile", systemImage: "person.fill")
            }
            .tag(AppTab.profile)
        }
    }
}

