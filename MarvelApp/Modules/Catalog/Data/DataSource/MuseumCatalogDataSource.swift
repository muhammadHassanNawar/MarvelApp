import Combine
import Foundation

final class MuseumCatalogDataSource: CatalogDataSource {
    /// The documentation says 10,000, but on 2026-12-26 the server refused everything after result 1,000.
    static let maximumResults = 1_000

    private static let galleriesPerRequest = 100

    private let client: HTTPClient
    private let requests: MuseumRequestBuilder
    private let lock = NSLock()
    /// Accessed only while holding `lock`.
    private var cachedGalleries: [CatalogItem]?

    init(client: HTTPClient, api: APIConfiguration) {
        self.client = client
        self.requests = MuseumRequestBuilder(api: api)
    }

    func fetchPage(category: CatalogCategory, query: String?, offset: Int, limit: Int) -> AnyPublisher<CatalogPage, Error> {
        category == .galleries
            ? galleriesPage(query: query, offset: offset, limit: limit)
            : searchPage(category: category, query: query, offset: offset, limit: limit)
    }
}

// MARK: - Search on the server
private extension MuseumCatalogDataSource {
    func searchPage(category: CatalogCategory, query: String?, offset: Int, limit: Int) -> AnyPublisher<CatalogPage, Error> {
        guard offset + limit <= Self.maximumResults else {
            return Just(CatalogPage(items: [], nextOffset: nil, reachedLimit: true))
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
        return load(requests.search(category, text: query, page: offset / limit + 1, limit: limit))
            .map { response in
                let next = offset + limit
                let hasMore = !response.data.isEmpty && next < response.pagination.total
                let isAllowed = next + limit <= Self.maximumResults
                return CatalogPage(
                    items: response.items(category: category),
                    nextOffset: hasMore && isAllowed ? next : nil,
                    reachedLimit: hasMore && !isAllowed
                )
            }
            .eraseToAnyPublisher()
    }
}

// MARK: - Galleries
private extension MuseumCatalogDataSource {
    /// The museum's search knows only a few galleries, so the app loads the short full list and searches in it.
    func galleriesPage(query: String?, offset: Int, limit: Int) -> AnyPublisher<CatalogPage, Error> {
        allGalleries()
            .map { galleries in
                let matches = query.map { text in galleries.filter { $0.title.localizedStandardContains(text) } } ?? galleries
                let next = offset + limit
                return CatalogPage(
                    items: Array(matches.dropFirst(offset).prefix(limit)),
                    nextOffset: next < matches.count ? next : nil,
                    reachedLimit: false
                )
            }
            .eraseToAnyPublisher()
    }

    func allGalleries() -> AnyPublisher<[CatalogItem], Error> {
        if let cached = lock.withLock({ cachedGalleries }) {
            return Just(cached).setFailureType(to: Error.self).eraseToAnyPublisher()
        }
        return loadGalleries(page: 1)
            .flatMap { [self] first in
                let others = first.pagination.totalPages > 1 ? Array(2...first.pagination.totalPages) : []
                return Publishers.MergeMany(others.map(loadGalleries))
                    .collect()
                    .map { ([first] + $0).flatMap { $0.items(category: .galleries) } }
            }
            .map { $0.sorted { $0.title.localizedStandardCompare($1.title) == .orderedAscending } }
            .handleEvents(receiveOutput: { [self] galleries in lock.withLock { cachedGalleries = galleries } })
            .eraseToAnyPublisher()
    }

    func loadGalleries(page: Int) -> AnyPublisher<MuseumResponseDTO, Error> {
        load(requests.list(.galleries, page: page, limit: Self.galleriesPerRequest))
    }
}

// MARK: - Loading
private extension MuseumCatalogDataSource {
    func load(_ request: URLRequest?) -> AnyPublisher<MuseumResponseDTO, Error> {
        guard let request else {
            return Fail(error: NetworkError.invalidRequest).eraseToAnyPublisher()
        }
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return client.data(for: request)
            .mapError { $0 as Error }
            .decode(type: MuseumResponseDTO.self, decoder: decoder)
            // Decoding errors are for developers. Users get the generic message.
            .mapError { $0 is DecodingError ? NetworkError.invalidResponse : $0 }
            .eraseToAnyPublisher()
    }
}

private extension MuseumResponseDTO {
    func items(category: CatalogCategory) -> [CatalogItem] {
        data.compactMap { $0.domain(category: category, imageServer: config.iiifUrl) }
    }
}
