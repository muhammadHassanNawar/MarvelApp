import Combine
import Foundation

/// Reads from any server that speaks the Marvel Comics API format.
final class RemoteCatalogDataSource: CatalogDataSource {
    private let client: HTTPClient
    private let api: APIConfiguration

    init(client: HTTPClient, api: APIConfiguration) {
        self.client = client
        self.api = api
    }

    func fetchPage(category: CatalogCategory, query: String?, offset: Int, limit: Int) -> AnyPublisher<CatalogPageDTO, Error> {
        guard let request = makeRequest(category: category, query: query, offset: offset, limit: limit) else {
            return Fail(error: NetworkError.invalidRequest).eraseToAnyPublisher()
        }
        return client.data(for: request)
            .mapError { $0 as Error }
            .decode(type: CatalogResponseDTO.self, decoder: JSONDecoder())
            .map(\.data)
            // Decoding errors are for developers. Users get the generic message.
            .mapError { $0 is DecodingError ? NetworkError.invalidResponse : $0 }
            .eraseToAnyPublisher()
    }
}

private extension RemoteCatalogDataSource {
    func makeRequest(category: CatalogCategory, query: String?, offset: Int, limit: Int) -> URLRequest? {
        let url = api.baseURL.appendingPathComponent(category.rawValue)
        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return nil }

        var items = [
            URLQueryItem(name: "ts", value: api.timestamp),
            URLQueryItem(name: "apikey", value: api.publicKey),
            URLQueryItem(name: "hash", value: api.hash),
            URLQueryItem(name: "offset", value: String(offset)),
            URLQueryItem(name: "limit", value: String(limit))
        ]
        if let query, let key = category.searchParameter {
            items.append(URLQueryItem(name: key, value: query))
        }
        components.queryItems = items
        // URLComponents leaves "+" as is, and servers read it as a space.
        components.percentEncodedQuery = components.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
        return components.url.map { URLRequest(url: $0, timeoutInterval: 30) }
    }
}

private extension CatalogCategory {
    /// The API filters each resource by a different field, and stories by none.
    var searchParameter: String? {
        switch self {
        case .characters, .events: return "nameStartsWith"
        case .comics, .series: return "titleStartsWith"
        case .stories: return nil
        }
    }
}
