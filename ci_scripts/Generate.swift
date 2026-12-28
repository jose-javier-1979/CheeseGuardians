import Foundation

guard CommandLine.arguments.count == 2 else {
    fatalError("Usage: Generate.swift <repository-root>")
}
let root = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
let runID = UUID().uuidString
let initial = 2
let reward = 3
let expected = initial + reward
let files: [(String, String)] = [
("CheeseGuardians/CloudGeneratedRule.swift", """
// Generated on Xcode Cloud. Run: \(runID)
enum CloudGeneratedRule {
    static let initial = \(initial)
    static let reward = \(reward)
    static func collect(_ balance: Int) -> Int { balance + reward }
}
"""),
("CheeseGuardiansTests/CloudGeneratedUnitTests.swift", """
import XCTest
@testable import CheeseGuardians

final class CloudGeneratedUnitTests: XCTestCase {
    @MainActor func testCollectCheese() {
        XCTAssertEqual(CloudGeneratedRule.initial, \(initial))
        XCTAssertEqual(CloudGeneratedRule.collect(CloudGeneratedRule.initial), \(expected))
    }
}
"""),
("CheeseGuardiansUITests/CloudGeneratedUITests.swift", """
import XCTest

final class CloudGeneratedUITests: XCTestCase {
    @MainActor func testCollectUpdatesVisibleBalance() {
        let app = XCUIApplication()
        app.launch()
        let balance = app.staticTexts["cg.balance"]
        XCTAssertTrue(balance.waitForExistence(timeout: 10))
        XCTAssertEqual(balance.label, "Cheese: \(initial)")
        app.buttons["cg.collect"].tap()
        XCTAssertEqual(balance.label, "Cheese: \(expected)")
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = "Cloud-generated UI after collection"
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
""")
]
for (relative, text) in files {
    let path = root.appendingPathComponent(relative)
    try FileManager.default.createDirectory(at: path.deletingLastPathComponent(), withIntermediateDirectories: true)
    try (text + "\n").write(to: path, atomically: true, encoding: .utf8)
    print("CG_GENERATED \(relative) \(runID)")
}
print("CG_GENERATOR_OK \(runID)")
