@testable import Hallwander
import XCTest

final class HomeViewModelTests: XCTestCase {
    private var useCase: FetchCatalogUseCaseSpy!
    private var sut: HomeViewModel!

    override func setUp() {
        super.setUp()
        useCase = FetchCatalogUseCaseSpy()
        sut = HomeViewModel(fetchCatalog: useCase)
    }

    override func tearDown() {
        sut = nil
        useCase = nil
        super.tearDown()
    }

    func test_loadIfNeeded_requestsEachCategoryOnce() {
        sut.loadIfNeeded()
        sut.loadIfNeeded()

        XCTAssertEqual(useCase.calls.map(\.category), CatalogCategory.allCases)
    }

    func test_oneFailure_doesNotAffectOtherSections() throws {
        sut.loadIfNeeded()

        try call(.artists).subject.send(completion: .failure(TestError()))
        try call(.exhibitions).subject.send(.stub([1]))

        XCTAssertEqual(state(.artists), .failed(message: "Test failure"))
        XCTAssertEqual(state(.exhibitions), .loaded([.stub(1)]))
        XCTAssertEqual(state(.places), .loading)
    }

    func test_retry_reloadsOnlyThatSection() throws {
        sut.loadIfNeeded()
        try call(.artists).subject.send(completion: .failure(TestError()))

        sut.retry(.artists)

        XCTAssertEqual(state(.artists), .loading)
        XCTAssertEqual(useCase.calls.count, CatalogCategory.allCases.count + 1)
        XCTAssertEqual(useCase.calls.last?.category, .artists)
    }

    func test_viewModel_isReleasedWhileLoading() {
        sut.loadIfNeeded()
        weak var weakSUT: HomeViewModel?
        weakSUT = sut

        sut = nil

        XCTAssertNil(weakSUT)
    }

    func test_featured_hasOnlyArtworksWithPictures() throws {
        sut.loadIfNeeded()
        XCTAssertEqual(sut.featured, [])

        let shown = (1...7).map { CatalogItem.stub($0, picture: .stub) }
        let page = CatalogPage(items: [.stub(100)] + shown, nextOffset: nil, reachedLimit: false)
        try call(.artworks).subject.send(page)

        XCTAssertEqual(sut.featured.map(\.id), [1, 2, 3, 4, 5])
    }

    private func call(_ category: CatalogCategory) throws -> FetchCatalogUseCaseSpy.Call {
        try XCTUnwrap(useCase.calls.last { $0.category == category })
    }

    private func state(_ category: CatalogCategory) -> HomeSection.State? {
        sut.sections.first { $0.category == category }?.state
    }
}
