@testable import Hallwander
import XCTest

/// One test per bug from phase 2 of docs/IMPROVEMENT_PLAN.md. All of them failed on the old code (commit 8093003).
final class KnownBugTests: XCTestCase {
    func test_bug1_everyCategory_searchesByText() throws {
        for category in CatalogCategory.allCases where category != .galleries {
            let client = HTTPClientStub(.success(try Recording.artworksNoMatch.data()))
            let sut = MuseumCatalogDataSource(client: client, api: .stub)
            _ = try value(of: sut.fetchPage(category: category, query: "needle", offset: 0, limit: 20))

            let address = try XCTUnwrap(client.requests.first?.url?.absoluteString.removingPercentEncoding)
            XCTAssertTrue(address.contains("query[bool][must][0][multi_match][query]=needle"), "\(category.rawValue) ignores the text")
        }
        // Galleries are searched on the device. See MuseumCatalogDataSourceTests.
    }

    /// There is no sample catalog any more. Tests read real answers through the same code as the app.
    func test_bug2_recordedSearch_followsTheLiveRule() throws {
        let found = try search("monet", answer: .artworksSearch)
        XCTAssertFalse(found.isEmpty)
        XCTAssertEqual(found.filter { !"\($0.title) \($0.subtitle ?? "")".localizedStandardContains("monet") }.map(\.title), [])

        XCTAssertEqual(try search("zzqqxxyyzz", answer: .artworksNoMatch), [])
    }

    func test_bug3_connectionProblems_haveOurOwnMessage() {
        XCTExpectFailure("Planned for phase 2, item 3")
        let codes: [URLError.Code] = [.timedOut, .cannotFindHost, .cannotConnectToHost, .networkConnectionLost, .secureConnectionFailed]
        for code in codes {
            let systemError = URLError(code)
            XCTAssertNotEqual(
                NetworkError.transport(systemError).localizedDescription,
                systemError.localizedDescription,
                "Raw system message for code \(code.rawValue)"
            )
        }
    }

    func test_bug4_home_canLoadFreshContent() {
        XCTExpectFailure("Planned for phase 2, item 4")
        let useCase = FetchCatalogUseCaseSpy()
        let home = HomeViewModel(fetchCatalog: useCase)
        home.loadIfNeeded()
        useCase.calls.forEach { $0.subject.send(.stub([1])) }

        // This is the only way to ask for content after the first load.
        home.loadIfNeeded()

        XCTAssertEqual(useCase.calls.count, 2 * CatalogCategory.allCases.count)
    }

    private func search(_ text: String, answer: Recording) throws -> [CatalogItem] {
        let sut = MuseumCatalogDataSource(client: HTTPClientStub(.success(try answer.data())), api: .stub)
        return try value(of: sut.fetchPage(category: .artworks, query: text, offset: 0, limit: 20)).items
    }
}
