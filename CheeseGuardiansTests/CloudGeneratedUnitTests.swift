import XCTest
@testable import CheeseGuardians

final class CloudGeneratedUnitTests: XCTestCase {
    @MainActor func testCollectCheese() {
        XCTAssertEqual(CloudGeneratedRule.initial, 2)
        XCTAssertEqual(CloudGeneratedRule.collect(CloudGeneratedRule.initial), 5)
    }
}
