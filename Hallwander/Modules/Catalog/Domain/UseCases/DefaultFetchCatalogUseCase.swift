import Combine
import Foundation

final class DefaultFetchCatalogUseCase: FetchCatalogUseCase {
    private static let pageSize = 20

    private let repository: CatalogRepository

    init(repository: CatalogRepository) {
        self.repository = repository
    }

    func execute(category: CatalogCategory, query: String, offset: Int) -> AnyPublisher<CatalogPage, Error> {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return repository.fetchPage(
            category: category,
            query: trimmed.isEmpty ? nil : trimmed,
            offset: max(offset, 0),
            limit: Self.pageSize
        )
    }
}
