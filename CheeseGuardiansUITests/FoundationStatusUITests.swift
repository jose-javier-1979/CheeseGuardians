import XCTest

final class FoundationStatusUITests: XCTestCase {
    @MainActor
    func testLaunchShowsGeneratedScopeAndUnloadedResources() throws {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(app.staticTexts["cg.foundation.title"].waitForExistence(timeout: 10))
        XCTAssertTrue(app.staticTexts["cg.foundation.phase"].label.contains("M0"))
        XCTAssertEqual(app.staticTexts["cg.foundation.animals"].label, "306")
        XCTAssertEqual(app.staticTexts["cg.foundation.guardians"].label, "30")
        XCTAssertEqual(app.staticTexts["cg.foundation.waves"].label, "15")
        XCTAssertEqual(app.staticTexts["cg.foundation.spawns"].label, "351")
        if !app.staticTexts["cg.foundation.resources"].isHittable { app.swipeUp() }
        XCTAssertEqual(app.staticTexts["cg.foundation.resources"].label, "Resources not imported")
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "CG-M0-foundation-contract"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }
}
