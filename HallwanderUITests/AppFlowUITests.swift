import XCTest

/// Walks the main flow against the real museum API. Screenshots are kept only in the test report.
final class AppFlowUITests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app.launch()
    }

    func test_browseSearchAndOpenDetails() {
        let firstArtwork = items("home.item.artworks.").firstMatch
        XCTAssertTrue(firstArtwork.waitForExistence(timeout: 20))
        XCTAssertTrue(items("home.featured.").firstMatch.exists)
        attachScreenshot("home")

        firstArtwork.tap()
        XCTAssertTrue(app.staticTexts["details.title"].waitForExistence(timeout: 5))
        attachScreenshot("details")
        app.buttons["details.close"].tap()

        app.buttons["home.search"].tap()
        XCTAssertTrue(items("search.item.").firstMatch.waitForExistence(timeout: 20))

        let field = app.textFields["search.field"]
        field.tap()
        field.typeText("monet water lilies\n")
        XCTAssertTrue(app.buttons["search.item.16568"].waitForExistence(timeout: 20))
        attachScreenshot("search")

        app.buttons["search.category"].tap()
        XCTAssertTrue(app.buttons["category.artists"].waitForExistence(timeout: 5))
        attachScreenshot("types")
        app.buttons["category.artists"].tap()

        swipeBack()
        XCTAssertTrue(app.buttons["home.search"].waitForExistence(timeout: 5))
    }

    func test_scrolling_loadsMorePages() {
        app.buttons["home.search"].tap()
        let results = items("search.item.")
        XCTAssertTrue(results.firstMatch.waitForExistence(timeout: 20))

        // One page has 20 items, so more than 40 means that at least three pages were loaded.
        var seen: Set<String> = []
        for _ in 0..<40 where seen.count <= 40 {
            seen.formUnion(results.allElementsBoundByIndex.map(\.identifier))
            app.swipeUp()
        }
        XCTAssertGreaterThan(seen.count, 40)
    }

    private func items(_ prefix: String) -> XCUIElementQuery {
        app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", prefix))
    }

    private func swipeBack() {
        let edge = app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0.5))
        let center = app.coordinate(withNormalizedOffset: CGVector(dx: 0.8, dy: 0.5))
        edge.press(forDuration: 0.1, thenDragTo: center)
    }

    private func attachScreenshot(_ name: String) {
        // Lets pictures and transitions settle.
        Thread.sleep(forTimeInterval: 3)
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
