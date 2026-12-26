import SwiftUI

/// Hosts the navigation stack and maps every `AppRouter` destination to a screen.
struct RootView: View {
    @ObservedObject private var router: AppRouter
    private let container: AppContainer

    init(router: AppRouter, container: AppContainer) {
        self.router = router
        self.container = container
    }

    var body: some View {
        NavigationStack(path: $router.path) {
            HomeView(viewModel: container.makeHomeViewModel())
                .navigationDestination(for: AppRouter.Route.self, destination: screen)
        }
        .fullScreenCover(item: $router.presentedItem) { item in
            DetailsView(viewModel: container.makeDetailsViewModel(item: item))
        }
        .environmentObject(router)
    }

    @ViewBuilder
    private func screen(for route: AppRouter.Route) -> some View {
        switch route {
        case .search(let category):
            SearchView(viewModel: container.makeSearchViewModel(category: category))
        }
    }
}
