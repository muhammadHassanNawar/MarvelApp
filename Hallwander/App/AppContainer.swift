import Foundation

/// Composition root: the only place that knows the concrete types behind each protocol.
final class AppContainer {
    private let fetchCatalog: FetchCatalogUseCase

    init(api: APIConfiguration) {
        RemoteImage.setUserAgent(api.userAgent)
        let dataSource = MuseumCatalogDataSource(client: URLSessionHTTPClient(), api: api)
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
