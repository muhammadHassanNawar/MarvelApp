import Combine
import Foundation
@testable import Hallwander

/// Hands each request to the test, which decides when and how it finishes.
final class FetchCatalogUseCaseSpy: FetchCatalogUseCase {
    struct Call {
        let category: CatalogCategory
        let query: String
        let offset: Int
        let subject = PassthroughSubject<CatalogPage, Error>()
    }

    private(set) var calls: [Call] = []

    func execute(category: CatalogCategory, query: String, offset: Int) -> AnyPublisher<CatalogPage, Error> {
        let call = Call(category: category, query: query, offset: offset)
        calls.append(call)
        return call.subject.eraseToAnyPublisher()
    }
}

/// Answers every request from a closure and remembers the requests.
final class HTTPClientStub: HTTPClient {
    private(set) var requests: [URLRequest] = []
    private let answer: (URLRequest) -> Result<Data, NetworkError>

    init(_ answer: @escaping (URLRequest) -> Result<Data, NetworkError>) {
        self.answer = answer
    }

    convenience init(_ result: Result<Data, NetworkError>) {
        self.init { _ in result }
    }

    func data(for request: URLRequest) -> AnyPublisher<Data, NetworkError> {
        requests.append(request)
        return answer(request).publisher.eraseToAnyPublisher()
    }
}

struct TestError: LocalizedError {
    var errorDescription: String? { "Test failure" }
}

extension APIConfiguration {
    static let stub = APIConfiguration(
        baseURL: URL(string: "https://example.com/api/v1")!, userAgent: "Hallwander (test@example.com)"
    )
}

extension CatalogPicture {
    static let stub = CatalogPicture(
        thumbnail: URL(string: "https://example.com/400.jpg")!, large: URL(string: "https://example.com/843.jpg")!, description: "A pond"
    )
}

extension CatalogItem {
    static func stub(
        _ id: Int, category: CatalogCategory = .artworks, summary: String? = nil, picture: CatalogPicture? = nil, creditLine: String? = nil
    ) -> CatalogItem {
        CatalogItem(
            id: id, category: category, title: "Item \(id)", subtitle: nil, summary: summary, picture: picture, creditLine: creditLine
        )
    }
}

extension CatalogPage {
    static func stub(_ ids: [Int], next: Int? = nil, reachedLimit: Bool = false) -> CatalogPage {
        CatalogPage(items: ids.map { .stub($0) }, nextOffset: next, reachedLimit: reachedLimit)
    }
}
