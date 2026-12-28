import SwiftUI

@main
struct running_appApp: App {
    private let container: AppContainer
    
    @State private var router: AppRouter
    
    init() {
        let container = AppContainer(
            runRepository: GRDBRunRepository(database: .shared)
        )
        
        self.container = container
        _router = State(initialValue: container.router)
    }
    
    var body: some Scene {
        WindowGroup {
            AppRootView(container: container)
        }
        .environment(router)
        .environment(container.flow)
        .environment(container.settings)
    }
}
