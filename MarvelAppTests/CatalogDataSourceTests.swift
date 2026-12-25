@testable import MarvelApp
import XCTest

final class CatalogDataSourceTests: XCTestCase {
    // MARK: - Bundled catalog

    func test_bundledCatalog_isValidForEveryCategory() throws {
        let source = BundledCatalogDataSource()
        for category in CatalogCategory.allCases {
            let page = try value(of: source.fetchPage(category: category, query: nil, offset: 0, limit: 1_000))
            XCTAssertEqual(page.domain.items.count, page.total, category.rawValue)
            XCTAssertEqual(Set(page.domain.items.map(\.id)).count, page.total, category.rawValue)
            XCTAssertTrue(page.domain.items.allSatisfy { $0.imageURL?.scheme == "https" }, category.rawValue)
        }
    }

    func test_bundledCatalog_pagesUntilTheEnd() throws {
        let source = BundledCatalogDataSource()
        var offset: Int? = 0
        var ids: [Int] = []
        while let current = offset {
            let page = try value(of: source.fetchPage(category: .characters, query: nil, offset: current, limit: 20)).domain
            ids += page.items.map(\.id)
            offset = page.nextOffset
        }
        XCTAssertEqual(ids.count, 60)
        XCTAssertEqual(Set(ids).count, 60)
    }

    func test_bundledCatalog_searchIgnoresCase() throws {
        let page = try value(of: BundledCatalogDataSource().fetchPage(category: .characters, query: "SPIDER", offset: 0, limit: 20))
        XCTAssertEqual(page.domain.items.map(\.title), ["Spider-Man", "Spider-Gwen", "Spider-Woman"])
    }

    // MARK: - Remote catalog

    func test_remoteRequest_usesFilterOfEachCategory() throws {
        let expected: [CatalogCategory: String] = [
            .characters: "nameStartsWith", .events: "nameStartsWith",
            .comics: "titleStartsWith", .series: "titleStartsWith"
        ]
        for category in CatalogCategory.allCases {
            let client = HTTPClientStub(.success(Self.response))
            let source = RemoteCatalogDataSource(client: client, api: Self.api)
            _ = try value(of: source.fetchPage(category: category, query: "a+b", offset: 40, limit: 20))

            let url = try XCTUnwrap(client.requests.first?.url)
            XCTAssertEqual(url.path, "/v1/public/\(category.rawValue)")
            XCTAssertTrue(url.absoluteString.contains("offset=40"))
            if let key = expected[category] {
                XCTAssertTrue(url.absoluteString.contains("\(key)=a%2Bb"), url.absoluteString)
            } else {
                XCTAssertFalse(url.absoluteString.contains("StartsWith"))
            }
        }
    }

    func test_remoteResponse_mapsToDomain() throws {
        let source = RemoteCatalogDataSource(client: HTTPClientStub(.success(Self.response)), api: Self.api)
        let page = try value(of: source.fetchPage(category: .comics, query: nil, offset: 0, limit: 20)).domain

        // The item without an id is dropped but still counts for paging.
        XCTAssertEqual(page.nextOffset, 3)
        XCTAssertEqual(page.items, [
            CatalogItem(id: 1, title: "One", summary: nil, imageURL: URL(string: "https://example.com/a.jpg")),
            CatalogItem(id: 2, title: "Two", summary: "Text", imageURL: nil)
        ])
    }

    func test_remoteFailure_isForwarded() {
        let source = RemoteCatalogDataSource(client: HTTPClientStub(.failure(.status(code: 500))), api: Self.api)
        XCTAssertThrowsError(try value(of: source.fetchPage(category: .comics, query: nil, offset: 0, limit: 20))) {
            XCTAssertEqual($0.localizedDescription, Strings.Errors.server(code: 500))
        }
    }

    func test_malformedResponse_showsGenericMessage() {
        let source = RemoteCatalogDataSource(client: HTTPClientStub(.success(Data("{}".utf8))), api: Self.api)
        XCTAssertThrowsError(try value(of: source.fetchPage(category: .comics, query: nil, offset: 0, limit: 20))) {
            XCTAssertEqual($0.localizedDescription, Strings.Errors.generic)
        }
    }

    // MARK: - Configuration

    func test_configuration_requiresHTTPSBaseURL() {
        XCTAssertNil(APIConfiguration(dictionary: [:]))
        XCTAssertNil(APIConfiguration(dictionary: ["BaseURL": ""]))
        XCTAssertNil(APIConfiguration(dictionary: ["BaseURL": "http://example.com"]))
        XCTAssertNotNil(APIConfiguration(dictionary: ["BaseURL": "https://example.com"]))
    }

    // MARK: - Helpers

    private static let api = APIConfiguration(
        baseURL: URL(string: "https://example.com/v1/public")!, publicKey: "key", hash: "hash", timestamp: "1"
    )

    private static let response = Data("""
    {"code": 200, "data": {"offset": 0, "total": 10, "results": [
        {"id": 1, "title": "One", "description": " ", "thumbnail": {"path": "http://example.com/a", "extension": "jpg"}},
        {"id": 2, "name": "Two", "description": "Text",
         "thumbnail": {"path": "http://example.com/image_not_available", "extension": "jpg"}},
        {"title": "No id"}
    ]}}
    """.utf8)
}
