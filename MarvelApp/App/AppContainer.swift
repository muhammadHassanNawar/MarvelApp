/// Composition root: the only place that knows the concrete types behind each protocol.
final class AppContainer {
    private let fetchCatalog: FetchCatalogUseCase

    /// - Parameter api: Server to read from. Without one, the app uses the bundled catalog.
    init(api: APIConfiguration?) {
        let dataSource: CatalogDataSource
        if let api {
            dataSource = RemoteCatalogDataSource(client: URLSessionHTTPClient(), api: api)
        } else {
            dataSource = BundledCatalogDataSource()
        }
        fetchCatalog = DefaultFetchCatalogUseCase(repository: DefaultCatalogRepository(dataSource: dataSource))
    }

    func makeHomeViewModel() -> HomeViewModel {
        HomeViewModel(fetchCatalog: fetchCatalog)
    }

    func makeSearchViewModel(category: CatalogCategory) -> SearchViewModel {
        SearchViewModel(category: category, fetchCatalog: fetchCatalog)
    }

    func makeDetailsViewModel(item: CatalogItem) -> DetailsViewModel {
        DetailsViewModel(item: item)
    }
}
