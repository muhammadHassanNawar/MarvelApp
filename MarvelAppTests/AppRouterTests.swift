@testable import MarvelApp
import XCTest

final class AppRouterTests: XCTestCase {
    private let sut = AppRouter()

    func test_openSearch_ignoresDoubleTap() {
        sut.openSearch(category: .comics)
        sut.openSearch(category: .comics)

        XCTAssertEqual(sut.path, [.search(.comics)])
    }

    func test_details_openAndDismiss() {
        sut.openDetails(.stub(1))
        XCTAssertEqual(sut.presentedItem, .stub(1))

        sut.dismissDetails()
        XCTAssertNil(sut.presentedItem)
    }
}
