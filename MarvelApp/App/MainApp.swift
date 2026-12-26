import SwiftUI

@main
struct MainApp: App {
    @StateObject private var router = AppRouter()
    private let container: AppContainer

    init() {
        guard let api = APIConfiguration(bundle: .main) else {
            preconditionFailure("Info.plist needs MuseumAPI with BaseURL, AppName and Contact")
        }
        container = AppContainer(api: api)
    }

    var body: some Scene {
        WindowGroup {
            RootView(router: router, container: container)
        }
    }
}
