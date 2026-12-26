import Combine

protocol FetchCatalogUseCase {
    /// Emits one page of `category`, filtered by `query` unless it is blank.
    func execute(category: CatalogCategory, query: String, offset: Int) -> AnyPublisher<CatalogPage, Error>
}
