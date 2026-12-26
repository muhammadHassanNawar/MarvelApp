@testable import MarvelApp
import XCTest

final class SearchViewModelTests: XCTestCase {
    private var useCase: FetchCatalogUseCaseSpy!
    private var sut: SearchViewModel!

    override func setUp() {
        super.setUp()
        useCase = FetchCatalogUseCaseSpy()
        sut = SearchViewModel(category: .artworks, fetchCatalog: useCase)
    }

    override func tearDown() {
        sut = nil
        useCase = nil
        super.tearDown()
    }

    func test_shortPage_isShown() {
        sut.loadIfNeeded()
        finishLast(with: [1, 2, 3], next: nil)

        XCTAssertEqual(sut.items.map(\.id), [1, 2, 3])
        XCTAssertEqual(sut.state, .loaded)
    }

    func test_newSearch_replacesOldResults() {
        sut.loadIfNeeded()
        finishLast(with: [1, 2], next: nil)

        sut.searchText = "hulk"
        sut.search()
        XCTAssertEqual(useCase.calls.last?.query, "hulk")
        finishLast(with: [9], next: nil)

        XCTAssertEqual(sut.items.map(\.id), [9])
    }

    func test_emptyResult_clearsList() {
        sut.loadIfNeeded()
        finishLast(with: [1], next: nil)

        sut.search()
        finishLast(with: [], next: nil)

        XCTAssertTrue(sut.items.isEmpty)
        XCTAssertEqual(sut.state, .loaded)
    }

    func test_slowOldResponse_isIgnored() {
        sut.loadIfNeeded()
        let old = useCase.calls[0].subject

        sut.select(.artists)
        finishLast(with: [5], next: nil)
        old.send(.stub([1]))

        XCTAssertEqual(sut.items.map(\.id), [5])
    }

    func test_lastItem_loadsNextPageOnce() {
        sut.loadIfNeeded()
        finishLast(with: [1, 2], next: 2)

        sut.itemDidAppear(.stub(1))
        XCTAssertEqual(useCase.calls.count, 1)

        sut.itemDidAppear(.stub(2))
        sut.itemDidAppear(.stub(2))
        XCTAssertEqual(useCase.calls.count, 2)
        XCTAssertEqual(useCase.calls.last?.offset, 2)

        finishLast(with: [2, 3], next: nil)
        XCTAssertEqual(sut.items.map(\.id), [1, 2, 3])

        sut.itemDidAppear(.stub(3))
        XCTAssertEqual(useCase.calls.count, 2)
    }

    func test_pageWithOnlyKnownItems_continuesToTheNextOne() {
        sut.loadIfNeeded()
        finishLast(with: [1], next: 1)
        sut.itemDidAppear(.stub(1))
        finishLast(with: [1], next: 2)

        XCTAssertEqual(useCase.calls.last?.offset, 2)
        finishLast(with: [2], next: nil)
        XCTAssertEqual(sut.items.map(\.id), [1, 2])
    }

    func test_nextPage_usesSubmittedQuery_notDraftText() {
        sut.searchText = "spider"
        sut.search()
        finishLast(with: [1], next: 20)

        sut.searchText = "spider-w"
        sut.itemDidAppear(.stub(1))

        XCTAssertEqual(useCase.calls.last?.query, "spider")
    }

    func test_nextPageFailure_keepsItemsAndCanRetry() {
        sut.loadIfNeeded()
        finishLast(with: [1], next: 1)
        sut.itemDidAppear(.stub(1))
        useCase.calls.last?.subject.send(completion: .failure(TestError()))

        XCTAssertEqual(sut.items.map(\.id), [1])
        XCTAssertEqual(sut.nextPageState, .failed(message: "Test failure"))

        sut.loadNextPage()
        finishLast(with: [2], next: nil)
        XCTAssertEqual(sut.items.map(\.id), [1, 2])
    }

    func test_firstPageFailure_isReported() {
        sut.loadIfNeeded()
        useCase.calls.last?.subject.send(completion: .failure(TestError()))

        XCTAssertEqual(sut.state, .failed(message: "Test failure"))
    }

    func test_clearingText_reloadsOnlyAfterASearch() {
        sut.loadIfNeeded()
        sut.searchText = "x"
        sut.searchText = ""
        XCTAssertEqual(useCase.calls.count, 1)

        sut.searchText = "x"
        sut.search()
        sut.searchText = ""
        XCTAssertEqual(useCase.calls.last?.query, "")
        XCTAssertEqual(useCase.calls.count, 3)
    }

    func test_limit_isReported_andClearedByANewSearch() {
        sut.loadIfNeeded()
        useCase.calls.last?.subject.send(.stub([1], reachedLimit: true))
        XCTAssertTrue(sut.reachedLimit)

        sut.itemDidAppear(.stub(1))
        XCTAssertEqual(useCase.calls.count, 1)

        sut.search()
        XCTAssertFalse(sut.reachedLimit)
    }

    private func finishLast(with ids: [Int], next: Int?) {
        // Kept, because the page can start another call before this one completes.
        let subject = useCase.calls.last?.subject
        subject?.send(.stub(ids, next: next))
        subject?.send(completion: .finished)
    }
}
