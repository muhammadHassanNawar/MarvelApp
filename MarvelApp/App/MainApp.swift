import SwiftUI

@main
struct MainApp: App {
    @StateObject private var router = AppRouter()
    private let container = AppContainer(api: APIConfiguration(bundle: .main))

    var body: some Scene {
        WindowGroup {
            RootView(router: router, container: container)
        }
    }
}
