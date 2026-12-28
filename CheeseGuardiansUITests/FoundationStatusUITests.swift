import XCTest
import Foundation

final class FoundationStatusUITests: XCTestCase {
    @MainActor
    func testRefugeShowsRealCatalogAndReef() throws {
        let app = XCUIApplication()
        app.launchEnvironment["CG_TEST_PROFILE"] = UUID().uuidString
        app.launch()
        XCTAssertTrue(app.staticTexts["cg.refuge.title"].waitForExistence(timeout: 15))
        XCTAssertEqual(app.staticTexts["cg.refuge.coins"].label, "300")
        XCTAssertTrue(app.buttons["cg.tab.reef"].exists)
        app.buttons["cg.tab.reef"].tap()
        XCTAssertTrue(app.otherElements["cg.reef.wave.1"].exists || app.staticTexts["Primeras burbujas"].waitForExistence(timeout: 8))
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "CG-M1-Reef-plan"
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    @MainActor
    func testFollowSpeciesPersistsAfterRelaunch() throws {
        let app = XCUIApplication()
        app.launchEnvironment["CG_TEST_PROFILE"] = UUID().uuidString
        app.launch()
        XCTAssertTrue(app.buttons["cg.tab.animals"].waitForExistence(timeout: 15))
        app.buttons["cg.tab.animals"].tap()
        let field = app.textFields["cg.animals.search"]
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        field.tap()
        field.typeText("Tortuga carey")
        let row = app.buttons["cg.animal.271"]
        XCTAssertTrue(row.waitForExistence(timeout: 8))
        row.tap()
        let follow = app.buttons["cg.animal.follow"]
        XCTAssertTrue(follow.waitForExistence(timeout: 8))
        follow.tap()
        XCTAssertTrue(follow.label.contains("Quitar seguimiento"))
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "CG-M1-Animal-detail"
        attachment.lifetime = .keepAlways
        add(attachment)
        app.terminate()
        app.launch()
        XCTAssertTrue(app.staticTexts["cg.refuge.title"].waitForExistence(timeout: 15))
        XCTAssertEqual(app.staticTexts["cg.refuge.following"].label, "1")
    }
}
