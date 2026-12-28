import Foundation
import XCTest
@testable import CheeseCore

final class ContentContractTests: XCTestCase {
    func testReefAcceptsConsistentCounts() throws {
        let reef = try decodeReef(total: 5)
        XCTAssertNoThrow(try reef.validate())
        XCTAssertEqual(reef.eventsPerWave.reduce(0, +), reef.spawnEvents)
    }

    func testReefRejectsInconsistentCounts() throws {
        XCTAssertThrowsError(try decodeReef(total: 6).validate()) {
            XCTAssertEqual($0 as? ContractError, .invalidReef)
        }
    }

    private func decodeReef(total: Int) throws -> ReefContract {
        let json = """
        {"waves":2,"spawnEvents":\(total),"eventsPerWave":[2,3],"enemyTypes":2,
        "tickMilliseconds":50,"initialPearls":290,"initialEnergy":35,"initialEggs":3,
        "eggRecoveryTicks":25,"maxUnits":6,"bossWave":2,"bossSpawnTick":160}
        """
        return try JSONDecoder().decode(ReefContract.self, from: Data(json.utf8))
    }
}
