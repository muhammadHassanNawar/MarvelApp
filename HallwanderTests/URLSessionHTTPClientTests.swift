@testable import Hallwander
import XCTest

final class URLSessionHTTPClientTests: XCTestCase {
    private var sut: URLSessionHTTPClient!

    override func setUp() {
        super.setUp()
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [URLProtocolStub.self]
        sut = URLSessionHTTPClient(session: URLSession(configuration: configuration))
    }

    override func tearDown() {
        URLProtocolStub.result = nil
        sut = nil
        super.tearDown()
    }

    func test_success_returnsBody() throws {
        URLProtocolStub.result = .success((200, Data("ok".utf8)))

        XCTAssertEqual(try load(), Data("ok".utf8))
    }

    func test_errorStatus_fails() {
        URLProtocolStub.result = .success((500, Data()))

        XCTAssertThrowsError(try load()) {
            XCTAssertEqual($0.localizedDescription, Strings.Errors.server(code: 500))
        }
    }

    func test_offline_hasFriendlyMessage() {
        URLProtocolStub.result = .failure(URLError(.notConnectedToInternet))

        XCTAssertThrowsError(try load()) {
            XCTAssertEqual($0.localizedDescription, Strings.Errors.offline)
        }
    }

    private func load() throws -> Data {
        let url = try XCTUnwrap(URL(string: "https://example.com"))
        return try value(of: sut.data(for: URLRequest(url: url)))
    }
}

private final class URLProtocolStub: URLProtocol {
    static var result: Result<(status: Int, body: Data), Error>?

    override static func canInit(with request: URLRequest) -> Bool { true }
    override static func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let result = Self.result, let url = request.url else { return }
        switch result {
        case .success(let (status, body)):
            if let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil) {
                client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            }
            client?.urlProtocol(self, didLoad: body)
            client?.urlProtocolDidFinishLoading(self)
        case .failure(let error):
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}
}
