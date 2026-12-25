import Combine

/// Single owner of navigation state. Views ask it to navigate and never build other screens.
final class AppRouter: ObservableObject {
    enum Route: Hashable {
        case search(CatalogCategory)
    }

    /// Settable because `NavigationStack` writes to it when the user goes back.
    @Published var path: [Route] = []
    /// Settable because `fullScreenCover` writes to it when it closes.
    @Published var presentedItem: CatalogItem?

    func openSearch(category: CatalogCategory = .characters) {
        // A fast double tap must not push the same screen twice.
        guard path.last != .search(category) else { return }
        path.append(.search(category))
    }

    func openDetails(_ item: CatalogItem) {
        presentedItem = item
    }

    func dismissDetails() {
        presentedItem = nil
    }
}
