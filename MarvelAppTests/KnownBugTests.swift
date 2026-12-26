@testable import MarvelApp
import XCTest

/// One test per bug from phase 2 of docs/IMPROVEMENT_PLAN.md, written before the fix.
final class KnownBugTests: XCTestCase {
    func test_bug1_everyCategory_sendsTheSearchText() throws {
        for category in CatalogCategory.allCases {
            let client = HTTPClientStub(.success(Data(#"{"data": {"offset": 0, "total": 0, "results": []}}"#.utf8)))
            let api = try XCTUnwrap(APIConfiguration(dictionary: ["BaseURL": "https://example.com"]))
            let source = RemoteCatalogDataSource(client: client, api: api)
            _ = try value(of: source.fetchPage(category: category, query: "needle", offset: 0, limit: 20))

            let url = try XCTUnwrap(client.requests.first?.url)
            XCTAssertTrue(url.absoluteString.contains("needle"), "\(category.rawValue) ignores the text")
        }
    }

    func test_bug2_sampleSearch_followsTheLiveRule() throws {
        let page = try value(of: BundledCatalogDataSource().fetchPage(category: .characters, query: "man", offset: 0, limit: 60))

        // The live request asks for names that start with the text.
        let wrong = page.domain.items.map(\.title).filter { !$0.lowercased().hasPrefix("man") }
        XCTAssertEqual(wrong, [], "The live server would not return these")
    }

    func test_bug3_connectionProblems_haveOurOwnMessage() {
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
        let useCase = FetchCatalogUseCaseSpy()
        let home = HomeViewModel(fetchCatalog: useCase)
        home.loadIfNeeded()
        useCase.calls.forEach { $0.subject.send(CatalogPage(items: [.stub(1)], nextOffset: nil)) }

        // This is the only way to ask for content after the first load.
        home.loadIfNeeded()

        XCTAssertEqual(useCase.calls.count, 2 * CatalogCategory.allCases.count)
    }
}
