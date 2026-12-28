import SwiftUI

@main
struct running_appApp: App {
    private let container: AppContainer

    @State private var router: AppRouter
    @State private var flow: AppFlow
    @State private var settings: AppSettings

    init() {
        let defaults = UserDefaults.standard
        container = AppContainer(
            runRepository: GRDBRunRepository(database: .shared),
            defaults: defaults
        )
        _router = State(initialValue: AppRouter())
        _flow = State(initialValue: AppFlow(defaults: defaults))
        _settings = State(initialValue: AppSettings(defaults: defaults))
    }
    
    var body: some Scene {
        WindowGroup {
            AppRootView(container: container)
        }
        .environment(router)
        .environment(flow)
        .environment(settings)
    }
}
