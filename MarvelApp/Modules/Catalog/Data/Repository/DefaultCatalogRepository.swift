import Combine
import Foundation

final class DefaultCatalogRepository: CatalogRepository {
    private let dataSource: CatalogDataSource

    init(dataSource: CatalogDataSource) {
        self.dataSource = dataSource
    }

    func fetchPage(category: CatalogCategory, query: String?, offset: Int, limit: Int) -> AnyPublisher<CatalogPage, Error> {
        dataSource.fetchPage(category: category, query: query, offset: offset, limit: limit)
            .map(\.domain)
            .receive(on: DispatchQueue.main)
            .eraseToAnyPublisher()
    }
}
