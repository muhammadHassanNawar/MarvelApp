@testable import MarvelApp
import XCTest

final class DetailsViewModelTests: XCTestCase {
    func test_missingSummary_showsPlaceholder() {
        XCTAssertEqual(DetailsViewModel(item: .stub(1)).summary, Strings.Details.noDescription)
    }

    func test_summary_isShown() {
        let item = CatalogItem(id: 1, title: "Title", summary: "Text", imageURL: nil)
        let sut = DetailsViewModel(item: item)

        XCTAssertEqual(sut.title, "Title")
        XCTAssertEqual(sut.summary, "Text")
    }
}
