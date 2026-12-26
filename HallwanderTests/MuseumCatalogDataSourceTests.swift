@testable import Hallwander
import XCTest

/// Uses recorded real answers, so no test here needs a connection.
final class MuseumCatalogDataSourceTests: XCTestCase {
    // MARK: - Requests

    func test_everyRequest_introducesTheApp() throws {
        for category in CatalogCategory.allCases {
            let client = try stub(.artworksNoMatch)
            _ = try page(category, client: client)
            XCTAssertFalse(client.requests.isEmpty)
            for request in client.requests {
                XCTAssertEqual(request.value(forHTTPHeaderField: "AIC-User-Agent"), "Hallwander (test@example.com)")
            }
        }
    }

    func test_paging_sendsPageNumbers() throws {
        let client = try stub(.artworksBrowse)
        _ = try page(.artworks, offset: 40, client: client)

        let query = try query(of: client.requests.first)
        XCTAssertEqual(query["page"], "3")
        XCTAssertEqual(query["limit"], "20")
    }

    func test_plusSign_isEscaped() throws {
        let client = try stub(.artworksNoMatch)
        _ = try page(.artworks, query: "a+b", client: client)
        XCTAssertTrue(try XCTUnwrap(client.requests.first?.url).absoluteString.contains("a%2Bb"))
    }

    // MARK: - Artworks and picture rights

    func test_browsing_asksOnlyForPublicDomain() throws {
        let client = try stub(.artworksBrowse)
        let items = try page(.artworks, client: client).items

        XCTAssertEqual(try query(of: client.requests.first)["query[bool][filter][0][term][is_public_domain]"], "true")
        XCTAssertFalse(items.isEmpty)
        XCTAssertTrue(items.allSatisfy { $0.picture != nil })
    }

    func test_picture_isShownOnlyForPublicDomain() throws {
        let items = try page(.artworks, client: HTTPClientStub(.success(Self.rights))).items

        XCTAssertEqual(items.map(\.title), ["Free", "Protected", "Unknown"])
        XCTAssertEqual(items.map { $0.picture != nil }, [true, false, false])
        XCTAssertEqual(items[0].picture?.thumbnail.absoluteString, "https://www.artic.edu/iiif/2/abc/full/400,/0/default.jpg")
        XCTAssertEqual(items[0].picture?.large.absoluteString, "https://www.artic.edu/iiif/2/abc/full/843,/0/default.jpg")
        XCTAssertEqual(items[0].picture?.description, "A pond")
    }

    func test_description_isPlainText() throws {
        let item = try XCTUnwrap(page(.artworks, client: HTTPClientStub(.success(Self.rights))).items.first)
        XCTAssertEqual(item.summary, "First & best.\n\nSecond.")
    }

    // MARK: - Artists

    func test_artists_leaveOutOrganisations() throws {
        let client = HTTPClientStub(.success(Self.agents))
        let items = try page(.artists, query: "monet", client: client).items

        XCTAssertEqual(try query(of: client.requests.first)["query[bool][filter][0][term][is_artist]"], "true")
        // The museum has is_artist false, and the last one has no such field.
        XCTAssertEqual(items.map(\.title), ["Claude Monet"])
        XCTAssertEqual(items.first?.subtitle, "1840–1926")
    }

    // MARK: - Exhibitions

    func test_exhibitions_haveNoPicture() throws {
        let client = try stub(.exhibitionsSearch)
        let items = try page(.exhibitions, query: "monet", client: client).items

        XCTAssertFalse(items.isEmpty)
        XCTAssertTrue(items.allSatisfy { $0.picture == nil })
        XCTAssertFalse(try XCTUnwrap(query(of: client.requests.first)["fields"]).contains("image"))
    }

    // MARK: - Galleries

    func test_galleries_loadTheFullListOnce_andSearchInIt() throws {
        let client = try galleriesClient()
        let sut = MuseumCatalogDataSource(client: client, api: .stub)

        let found = try value(of: sut.fetchPage(category: .galleries, query: "243", offset: 0, limit: 20))
        XCTAssertEqual(found.items.map(\.title), ["Gallery 243"])

        var offset: Int? = 0
        var ids: [Int] = []
        while let current = offset {
            let page = try value(of: sut.fetchPage(category: .galleries, query: nil, offset: current, limit: 20))
            ids += page.items.map(\.id)
            offset = page.nextOffset
        }
        XCTAssertGreaterThan(ids.count, 100)
        XCTAssertEqual(Set(ids).count, ids.count)
        XCTAssertEqual(client.requests.count, 2)
    }

    // MARK: - Result limit

    func test_limit_stopsAfterTheLastAllowedPage() throws {
        let client = HTTPClientStub(.success(Self.answer(total: 62_347)))
        let before = try page(.artworks, offset: 960, client: client)
        XCTAssertEqual(before.nextOffset, 980)
        XCTAssertFalse(before.reachedLimit)

        let last = try page(.artworks, offset: 980, client: client)
        XCTAssertNil(last.nextOffset)
        XCTAssertTrue(last.reachedLimit)
        XCTAssertEqual(client.requests.count, 2)
    }

    func test_limit_isNeverRequested() throws {
        let client = HTTPClientStub(.success(Self.answer(total: 62_347)))
        XCTAssertTrue(try page(.artworks, offset: 1_000, client: client).reachedLimit)
        XCTAssertTrue(client.requests.isEmpty)
    }

    func test_shortResult_endsWithoutTheLimitMessage() throws {
        let last = try page(.artworks, offset: 980, client: HTTPClientStub(.success(Self.answer(total: 1_000))))
        XCTAssertNil(last.nextOffset)
        XCTAssertFalse(last.reachedLimit)
    }

    // MARK: - Failures

    func test_failure_isForwarded() {
        XCTAssertThrowsError(try page(.places, client: HTTPClientStub(.failure(.status(code: 500))))) {
            XCTAssertEqual($0.localizedDescription, Strings.Errors.server(code: 500))
        }
    }

    func test_unreadableAnswer_showsGenericMessage() {
        XCTAssertThrowsError(try page(.places, client: stub(.tooManyResults))) {
            XCTAssertEqual($0.localizedDescription, Strings.Errors.generic)
        }
    }

    // MARK: - Configuration

    func test_configuration_needsAddressNameAndContact() {
        let complete = ["BaseURL": "https://example.com", "AppName": "App", "Contact": "me@example.com"]
        XCTAssertEqual(APIConfiguration(dictionary: complete)?.userAgent, "App (me@example.com)")
        for key in complete.keys {
            XCTAssertNil(APIConfiguration(dictionary: complete.filter { $0.key != key }), key)
        }
        XCTAssertNil(APIConfiguration(dictionary: complete.merging(["BaseURL": "http://example.com"]) { $1 }))
    }

    func test_appConfiguration_isComplete() throws {
        XCTAssertTrue(try XCTUnwrap(APIConfiguration(bundle: .main)).userAgent.hasPrefix("Hallwander ("))
    }
}

// MARK: - Helpers
private extension MuseumCatalogDataSourceTests {
    static let rights = Data("""
    {"pagination": {"total": 3, "total_pages": 1}, "config": {"iiif_url": "https://www.artic.edu/iiif/2"}, "data": [
        {"id": 1, "title": "Free", "image_id": "abc", "is_public_domain": true, "thumbnail": {"alt_text": "A pond"},
         "description": "<p>First &amp; <em>best</em>.</p>\\n<p>Second.</p>"},
        {"id": 2, "title": "Protected", "image_id": "def", "is_public_domain": false, "thumbnail": null},
        {"id": 3, "title": "Unknown", "image_id": "ghi"},
        {"title": "No id", "image_id": "jkl", "is_public_domain": true}
    ]}
    """.utf8)

    static let agents = Data("""
    {"pagination": {"total": 3, "total_pages": 1}, "config": {"iiif_url": "https://www.artic.edu/iiif/2"}, "data": [
        {"id": 35809, "title": "Claude Monet", "is_artist": true, "birth_date": 1840, "death_date": 1926},
        {"id": 93557, "title": "Musée Marmottan Monet", "is_artist": false, "birth_date": null, "death_date": null},
        {"id": 1, "title": "Monet Archive"}
    ]}
    """.utf8)

    static func answer(total: Int) -> Data {
        Data("""
        {"pagination": {"total": \(total), "total_pages": 1}, "config": {"iiif_url": "https://www.artic.edu/iiif/2"},
         "data": [{"id": 1, "title": "One"}]}
        """.utf8)
    }

    func stub(_ recording: Recording) throws -> HTTPClientStub {
        HTTPClientStub(.success(try recording.data()))
    }

    func galleriesClient() throws -> HTTPClientStub {
        let first = try Recording.galleriesFirstPage.data()
        let second = try Recording.galleriesSecondPage.data()
        return HTTPClientStub { request in
            .success(request.url?.absoluteString.contains("page=2") == true ? second : first)
        }
    }

    func page(_ category: CatalogCategory, query: String? = nil, offset: Int = 0, client: HTTPClientStub) throws -> CatalogPage {
        let sut = MuseumCatalogDataSource(client: client, api: .stub)
        return try value(of: sut.fetchPage(category: category, query: query, offset: offset, limit: 20))
    }

    func query(of request: URLRequest?) throws -> [String: String] {
        let url = try XCTUnwrap(request?.url)
        let items = try XCTUnwrap(URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems)
        return Dictionary(items.map { ($0.name, $0.value ?? "") }) { first, _ in first }
    }
}
