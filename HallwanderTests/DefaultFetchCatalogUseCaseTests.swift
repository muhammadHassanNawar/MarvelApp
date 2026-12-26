import Combine
@testable import Hallwander
import XCTest

final class DefaultFetchCatalogUseCaseTests: XCTestCase {
    private var repository: CatalogRepositorySpy!
    private var sut: DefaultFetchCatalogUseCase!

    override func setUp() {
        super.setUp()
        repository = CatalogRepositorySpy()
        sut = DefaultFetchCatalogUseCase(repository: repository)
    }

    override func tearDown() {
        sut = nil
        repository = nil
        super.tearDown()
    }

    func test_query_isTrimmed() {
        _ = sut.execute(category: .artworks, query: "  monet \n", offset: 20)

        XCTAssertEqual(repository.calls, [.init(category: .artworks, query: "monet", offset: 20, limit: 20)])
    }

    func test_blankQuery_andNegativeOffset_areNormalized() {
        _ = sut.execute(category: .places, query: "   ", offset: -5)

        XCTAssertEqual(repository.calls, [.init(category: .places, query: nil, offset: 0, limit: 20)])
    }
}

private final class CatalogRepositorySpy: CatalogRepository {
    struct Call: Equatable {
        let category: CatalogCategory
        let query: String?
        let offset: Int
        let limit: Int
    }

    private(set) var calls: [Call] = []

    func fetchPage(category: CatalogCategory, query: String?, offset: Int, limit: Int) -> AnyPublisher<CatalogPage, Error> {
        calls.append(Call(category: category, query: query, offset: offset, limit: limit))
        return Empty().eraseToAnyPublisher()
    }
}
