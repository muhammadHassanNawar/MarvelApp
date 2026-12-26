import Combine
@testable import Hallwander
import XCTest

/// Talks to the real museum API and renews the recordings the other tests use.
/// Runs only with LIVE_API_TESTS=1, which is off in the scheme, so normal test runs need no connection.
final class LiveMuseumTests: XCTestCase {
    private var client: RecordingHTTPClient!
    private var sut: MuseumCatalogDataSource!

    override func setUpWithError() throws {
        try super.setUpWithError()
        try XCTSkipUnless(ProcessInfo.processInfo.environment["LIVE_API_TESTS"] == "1", "Needs a connection")
        client = RecordingHTTPClient()
        sut = MuseumCatalogDataSource(client: client, api: try XCTUnwrap(APIConfiguration(bundle: .main)))
    }

    func test_realAnswers() throws {
        let browse = try page(.artworks, nil)
        try save(.artworksBrowse)
        XCTAssertEqual(browse.items.filter { $0.picture != nil }.count, browse.items.count)

        let found = try page(.artworks, "monet")
        try save(.artworksSearch)
        XCTAssertTrue(found.items.contains { $0.title.contains("Water Lil") })

        XCTAssertTrue(try page(.artworks, "zzqqxxyyzz").items.isEmpty)
        try save(.artworksNoMatch)

        XCTAssertEqual(try page(.artists, "monet").items.map(\.title), ["Claude Monet"])
        try save(.artistsSearch)

        XCTAssertFalse(try page(.exhibitions, "monet").items.isEmpty)
        try save(.exhibitionsSearch)

        XCTAssertFalse(try page(.places, "paris").items.isEmpty)
        try save(.placesSearch)

        XCTAssertGreaterThan(try page(.galleries, "Gallery 2").items.count, 1)
        try save(.galleriesFirstPage, index: client.answers.count - 2)
        try save(.galleriesSecondPage)

        // The last page the app asks for works, and the one after it doesn't.
        XCTAssertTrue(try page(.artworks, nil, offset: MuseumCatalogDataSource.maximumResults - 20).reachedLimit)
        let builder = MuseumRequestBuilder(api: try XCTUnwrap(APIConfiguration(bundle: .main)))
        let next = try XCTUnwrap(builder.search(.artworks, text: nil, page: MuseumCatalogDataSource.maximumResults / 20 + 1, limit: 20))
        let refused = try rawAnswer(to: next)
        XCTAssertEqual(refused.status, 403)
        try write(refused.body, to: .tooManyResults)
    }

    func test_realPicture() throws {
        let item = try XCTUnwrap(try page(.artworks, "water lilies monet").items.first { $0.picture != nil })
        var request = URLRequest(url: try XCTUnwrap(item.picture?.thumbnail))
        request.setValue(APIConfiguration(bundle: .main)?.userAgent, forHTTPHeaderField: APIConfiguration.userAgentHeader)
        let answer = try rawAnswer(to: request)
        XCTAssertEqual(answer.status, 200)
        XCTAssertNotNil(UIImage(data: answer.body))
    }
}

private extension LiveMuseumTests {
    func page(_ category: CatalogCategory, _ query: String?, offset: Int = 0) throws -> CatalogPage {
        // Stays far below 60 requests per minute.
        Thread.sleep(forTimeInterval: 1.5)
        return try value(of: sut.fetchPage(category: category, query: query, offset: offset, limit: 20))
    }

    func rawAnswer(to request: URLRequest) throws -> (status: Int, body: Data) {
        let output = try value(of: URLSession.shared.dataTaskPublisher(for: request))
        return (try XCTUnwrap(output.response as? HTTPURLResponse).statusCode, output.data)
    }

    func save(_ recording: Recording, index: Int? = nil) throws {
        try write(client.answers[index ?? client.answers.count - 1], to: recording)
    }

    func write(_ data: Data, to recording: Recording) throws {
        let folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("Fixtures")
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        try data.write(to: folder.appendingPathComponent("\(recording.rawValue).json"))
    }
}

private final class RecordingHTTPClient: HTTPClient {
    private(set) var answers: [Data] = []
    private let client = URLSessionHTTPClient()

    func data(for request: URLRequest) -> AnyPublisher<Data, NetworkError> {
        client.data(for: request)
            .receive(on: DispatchQueue.main)
            .handleEvents(receiveOutput: { [self] in answers.append($0) })
            .eraseToAnyPublisher()
    }
}
