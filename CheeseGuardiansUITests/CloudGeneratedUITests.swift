import XCTest

final class CloudGeneratedUITests: XCTestCase {
    @MainActor func testCollectUpdatesVisibleBalance() {
        let app = XCUIApplication()
        app.launch()
        let balance = app.staticTexts["cg.balance"]
        XCTAssertTrue(balance.waitForExistence(timeout: 10))
        XCTAssertEqual(balance.label, "Cheese: 2")
        app.buttons["cg.collect"].tap()
        XCTAssertEqual(balance.label, "Cheese: 5")
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "Cloud-generated UI after collection"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
