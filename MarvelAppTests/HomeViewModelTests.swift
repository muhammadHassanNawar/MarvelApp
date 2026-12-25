@testable import MarvelApp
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

        try call(.comics).subject.send(completion: .failure(TestError()))
        try call(.events).subject.send(CatalogPage(items: [.stub(1)], nextOffset: nil))

        XCTAssertEqual(state(.comics), .failed(message: "Test failure"))
        XCTAssertEqual(state(.events), .loaded([.stub(1)]))
        XCTAssertEqual(state(.series), .loading)
    }

    func test_retry_reloadsOnlyThatSection() throws {
        sut.loadIfNeeded()
        try call(.comics).subject.send(completion: .failure(TestError()))

        sut.retry(.comics)

        XCTAssertEqual(state(.comics), .loading)
        XCTAssertEqual(useCase.calls.count, CatalogCategory.allCases.count + 1)
        XCTAssertEqual(useCase.calls.last?.category, .comics)
    }

    func test_viewModel_isReleasedWhileLoading() {
        sut.loadIfNeeded()
        weak var weakSUT: HomeViewModel?
        weakSUT = sut

        sut = nil

        XCTAssertNil(weakSUT)
    }

    private func call(_ category: CatalogCategory) throws -> FetchCatalogUseCaseSpy.Call {
        try XCTUnwrap(useCase.calls.last { $0.category == category })
    }

    private func state(_ category: CatalogCategory) -> HomeSection.State? {
        sut.sections.first { $0.category == category }?.state
    }
}
