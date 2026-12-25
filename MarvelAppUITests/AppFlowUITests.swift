import XCTest

/// Walks the main flow and refreshes the README screenshots in docs/screenshots.
final class AppFlowUITests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app.launch()
    }

    func test_browseSearchAndOpenDetails() throws {
        XCTAssertTrue(app.buttons["home.item.1000"].waitForExistence(timeout: 10))
        try capture("01-home")

        app.buttons["home.item.1000"].tap()
        XCTAssertTrue(app.staticTexts["details.title"].waitForExistence(timeout: 5))
        XCTAssertEqual(app.staticTexts["details.title"].label, "Iron Man")
        try capture("02-details")
        app.buttons["details.close"].tap()

        app.buttons["home.search"].tap()
        XCTAssertTrue(app.buttons["search.item.1000"].waitForExistence(timeout: 5))
        try capture("03-browse")

        let field = app.textFields["search.field"]
        field.tap()
        field.typeText("spider\n")
        XCTAssertTrue(app.buttons["search.item.1046"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["search.item.1000"].exists)
        try capture("04-search")

        app.buttons["search.category"].tap()
        XCTAssertTrue(app.buttons["category.comics"].waitForExistence(timeout: 5))
        try capture("05-types")
        app.buttons["category.comics"].tap()
        XCTAssertTrue(app.buttons["search.item.2000"].waitForExistence(timeout: 5))

        swipeBack()
        XCTAssertTrue(app.buttons["home.search"].waitForExistence(timeout: 5))
    }

    func test_scrolling_loadsEveryPage() {
        app.buttons["home.search"].tap()
        XCTAssertTrue(app.buttons["search.item.1000"].waitForExistence(timeout: 5))

        // The catalog has 60 characters, in three pages.
        let last = app.buttons["search.item.1059"]
        for _ in 0..<30 where !last.exists {
            app.swipeUp(velocity: .fast)
        }
        XCTAssertTrue(last.exists)
    }

    private func swipeBack() {
        let edge = app.coordinate(withNormalizedOffset: CGVector(dx: 0, dy: 0.5))
        let center = app.coordinate(withNormalizedOffset: CGVector(dx: 0.8, dy: 0.5))
        edge.press(forDuration: 0.1, thenDragTo: center)
    }

    private func capture(_ name: String) throws {
        // Lets remote artwork and transitions settle.
        Thread.sleep(forTimeInterval: 3)
        let screenshot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)

        #if targetEnvironment(simulator)
        let folder = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent()
            .appendingPathComponent("docs/screenshots")
        // Half of a 3x screen: sharp enough for the README and much lighter in git.
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1.5
        format.opaque = true
        let image = screenshot.image
        let data = UIGraphicsImageRenderer(size: image.size, format: format).pngData { _ in
            image.draw(in: CGRect(origin: .zero, size: image.size))
        }
        try data.write(to: folder.appendingPathComponent("\(name).png"))
        #endif
    }
}
