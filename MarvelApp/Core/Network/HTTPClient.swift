import Combine
import Foundation

protocol HTTPClient {
    /// Emits the body of a 2xx response, or fails with a `NetworkError`.
    func data(for request: URLRequest) -> AnyPublisher<Data, NetworkError>
}

final class URLSessionHTTPClient: HTTPClient {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func data(for request: URLRequest) -> AnyPublisher<Data, NetworkError> {
        session.dataTaskPublisher(for: request)
            .tryMap { data, response in
                guard let response = response as? HTTPURLResponse else {
                    throw NetworkError.invalidResponse
                }
                guard (200..<300).contains(response.statusCode) else {
                    throw NetworkError.status(code: response.statusCode)
                }
                return data
            }
            .mapError { error in
                (error as? NetworkError) ?? .transport(error)
            }
            .eraseToAnyPublisher()
    }
}
