import Combine
import Foundation

/// Loads each category on its own, so one failing section never hides the others.
final class HomeViewModel: ObservableObject {
    @Published private(set) var sections = CatalogCategory.allCases.map { HomeSection(category: $0, state: .loading) }

    private let fetchCatalog: FetchCatalogUseCase
    private var requests: [CatalogCategory: AnyCancellable] = [:]

    init(fetchCatalog: FetchCatalogUseCase) {
        self.fetchCatalog = fetchCatalog
    }

    /// Safe to call on every appearance: only the first call loads.
    func loadIfNeeded() {
        guard requests.isEmpty else { return }
        CatalogCategory.allCases.forEach(load)
    }

    func retry(_ category: CatalogCategory) {
        setState(.loading, for: category)
        load(category)
    }
}

private extension HomeViewModel {
    func load(_ category: CatalogCategory) {
        requests[category] = fetchCatalog.execute(category: category, query: "", offset: 0)
            .sink(
                receiveCompletion: { [weak self] completion in
                    guard case .failure(let error) = completion else { return }
                    self?.setState(.failed(message: error.localizedDescription), for: category)
                },
                receiveValue: { [weak self] page in
                    self?.setState(.loaded(page.items), for: category)
                }
            )
    }

    func setState(_ state: HomeSection.State, for category: CatalogCategory) {
        guard let index = sections.firstIndex(where: { $0.category == category }) else { return }
        sections[index].state = state
    }
}
