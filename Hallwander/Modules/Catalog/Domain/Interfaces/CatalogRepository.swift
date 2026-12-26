import Combine

protocol CatalogRepository {
    /// Emits one page on the main queue.
    func fetchPage(category: CatalogCategory, query: String?, offset: Int, limit: Int) -> AnyPublisher<CatalogPage, Error>
}
