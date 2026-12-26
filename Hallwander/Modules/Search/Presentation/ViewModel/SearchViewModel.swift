import Combine
import Foundation

final class SearchViewModel: ObservableObject {
    enum State: Equatable {
        case loading
        case loaded
        case failed(message: String)
    }

    /// State of the row under the last item.
    enum NextPageState: Equatable {
        case idle
        case loading
        case failed(message: String)
    }

    @Published var searchText = "" {
        // Clearing the field goes back to browsing the whole category.
        didSet { if searchText.isEmpty && !activeQuery.isEmpty { search() } }
    }
    @Published private(set) var category: CatalogCategory
    @Published private(set) var items: [CatalogItem] = []
    @Published private(set) var state: State = .loading
    @Published private(set) var nextPageState: NextPageState = .idle
    /// More results exist, but the museum doesn't let anyone read them.
    @Published private(set) var reachedLimit = false

    private let fetchCatalog: FetchCatalogUseCase
    /// The query behind `items`. The text field can already hold something newer.
    private var activeQuery = ""
    private var nextOffset: Int?
    /// Replacing it cancels the previous request, so a slow old response can't overwrite a new one.
    private var request: AnyCancellable?

    init(category: CatalogCategory, fetchCatalog: FetchCatalogUseCase) {
        self.category = category
        self.fetchCatalog = fetchCatalog
    }

    /// Safe to call on every appearance: only the first call loads.
    func loadIfNeeded() {
        guard request == nil else { return }
        search()
    }

    func search() {
        activeQuery = searchText
        items = []
        nextOffset = nil
        nextPageState = .idle
        reachedLimit = false
        state = .loading

        request = fetchCatalog.execute(category: category, query: activeQuery, offset: 0)
            .sink(
                receiveCompletion: { [weak self] completion in
                    guard case .failure(let error) = completion else { return }
                    self?.state = .failed(message: error.localizedDescription)
                },
                receiveValue: { [weak self] page in
                    self?.state = .loaded
                    self?.append(page)
                }
            )
    }

    func select(_ category: CatalogCategory) {
        guard category != self.category else { return }
        self.category = category
        search()
    }

    /// Call when `item` becomes visible. Loads the next page once the last item is reached.
    func itemDidAppear(_ item: CatalogItem) {
        guard item.id == items.last?.id, nextPageState == .idle else { return }
        loadNextPage()
    }

    func loadNextPage() {
        guard state == .loaded, nextPageState != .loading, let nextOffset else { return }
        nextPageState = .loading

        request = fetchCatalog.execute(category: category, query: activeQuery, offset: nextOffset)
            .sink(
                receiveCompletion: { [weak self] completion in
                    guard case .failure(let error) = completion else { return }
                    self?.nextPageState = .failed(message: error.localizedDescription)
                },
                receiveValue: { [weak self] page in
                    self?.nextPageState = .idle
                    self?.append(page)
                }
            )
    }
}

private extension SearchViewModel {
    /// Skips repeated ids: the server's list can shift between two requests.
    func append(_ page: CatalogPage) {
        var knownIDs = Set(items.map(\.id))
        let newItems = page.items.filter { knownIDs.insert($0.id).inserted }
        items += newItems
        nextOffset = page.nextOffset
        reachedLimit = page.reachedLimit

        // With nothing new on screen, no row would appear to ask for the next page.
        if newItems.isEmpty { loadNextPage() }
    }
}
