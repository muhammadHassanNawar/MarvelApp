import Combine

protocol CatalogDataSource {
    func fetchPage(category: CatalogCategory, query: String?, offset: Int, limit: Int) -> AnyPublisher<CatalogPageDTO, Error>
}
