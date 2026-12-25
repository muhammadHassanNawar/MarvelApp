import Combine
import Foundation
@testable import MarvelApp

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

final class HTTPClientStub: HTTPClient {
    private(set) var requests: [URLRequest] = []
    private let result: Result<Data, NetworkError>

    init(_ result: Result<Data, NetworkError>) {
        self.result = result
    }

    func data(for request: URLRequest) -> AnyPublisher<Data, NetworkError> {
        requests.append(request)
        return result.publisher.eraseToAnyPublisher()
    }
}

struct TestError: LocalizedError {
    var errorDescription: String? { "Test failure" }
}

extension CatalogItem {
    static func stub(_ id: Int) -> CatalogItem {
        CatalogItem(id: id, title: "Item \(id)", summary: nil, imageURL: nil)
    }
}
