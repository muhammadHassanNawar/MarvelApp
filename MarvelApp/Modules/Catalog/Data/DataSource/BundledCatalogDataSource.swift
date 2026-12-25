import Combine
import Foundation

/// Serves the JSON catalog shipped with the app, with the same paging and search as the API.
final class BundledCatalogDataSource: CatalogDataSource {
    private let bundle: Bundle
    private let queue = DispatchQueue(label: "catalog.bundled", qos: .userInitiated)
    /// Accessed only on `queue`.
    private var cache: [CatalogCategory: [CatalogItemDTO]] = [:]

    init(bundle: Bundle = .main) {
        self.bundle = bundle
    }

    func fetchPage(category: CatalogCategory, query: String?, offset: Int, limit: Int) -> AnyPublisher<CatalogPageDTO, Error> {
        Deferred {
            Future { [self] promise in
                queue.async {
                    promise(Result { try self.page(category: category, query: query, offset: offset, limit: limit) })
                }
            }
        }
        .eraseToAnyPublisher()
    }
}

private extension BundledCatalogDataSource {
    func page(category: CatalogCategory, query: String?, offset: Int, limit: Int) throws -> CatalogPageDTO {
        var items = try loadItems(for: category)
        if let query {
            items = items.filter { ($0.title ?? $0.name ?? "").localizedStandardContains(query) }
        }
        return CatalogPageDTO(offset: offset, total: items.count, results: Array(items.dropFirst(offset).prefix(limit)))
    }

    func loadItems(for category: CatalogCategory) throws -> [CatalogItemDTO] {
        if let cached = cache[category] { return cached }
        guard let url = bundle.url(forResource: category.rawValue, withExtension: "json") else {
            throw CocoaError(.fileNoSuchFile)
        }
        let items = try JSONDecoder().decode([CatalogItemDTO].self, from: Data(contentsOf: url))
        cache[category] = items
        return items
    }
}
