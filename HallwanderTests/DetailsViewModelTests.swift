@testable import Hallwander
import XCTest

final class DetailsViewModelTests: XCTestCase {
    func test_missingSummary_showsPlaceholder() {
        XCTAssertEqual(DetailsViewModel(item: .stub(1)).summary, Strings.Details.noDescription)
    }

    func test_artwork_showsEveryCredit() {
        let sut = DetailsViewModel(item: .stub(1, summary: "Text", picture: .stub, creditLine: "Gift of a friend"))

        XCTAssertEqual(sut.credits, ["Gift of a friend", Strings.Credits.publicDomainPicture, Strings.Credits.artworkDescription])
        XCTAssertNil(sut.missingPictureNote)
    }

    func test_artworkWithoutPicture_saysWhy() {
        let sut = DetailsViewModel(item: .stub(1))

        XCTAssertEqual(sut.missingPictureNote, Strings.Details.noPicture)
        XCTAssertEqual(sut.credits, [])
    }

    func test_otherTypes_creditTheirData() {
        XCTAssertEqual(DetailsViewModel(item: .stub(1, category: .places)).credits, [Strings.Credits.places])
        for category in [CatalogCategory.artists, .exhibitions, .galleries] {
            let sut = DetailsViewModel(item: .stub(1, category: category))
            XCTAssertEqual(sut.credits, [Strings.Credits.openData])
            XCTAssertNil(sut.missingPictureNote)
        }
    }
}
