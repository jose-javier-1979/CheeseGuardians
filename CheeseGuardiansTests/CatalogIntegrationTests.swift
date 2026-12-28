import Foundation
import XCTest
@testable import CheeseGuardians

final class CatalogIntegrationTests: XCTestCase {
    @MainActor
    func testBundleContainsRealDataMatchingGeneratedIndexes() throws {
        let catalog = try GameCatalog(read: { try RefugeModel.resource($0) })
        XCTAssertEqual(GeneratedGameIndex.speciesIDs, catalog.city.animals.map(\.id).sorted())
        for tier in 1...6 {
            XCTAssertEqual(GeneratedGameIndex.speciesIDsByTier[tier - 1],
                           catalog.city.animals.filter { $0.tier == tier }.map(\.id).sorted())
        }
        XCTAssertEqual(GeneratedGameIndex.guardianIDs, catalog.guardians.map(\.id))
        XCTAssertEqual(GeneratedGameIndex.upgradeCountsByItem.values.reduce(0,+), 1320)
        XCTAssertEqual(GeneratedGameIndex.waveCounts, catalog.reef.waves.map { $0.events.count })
        XCTAssertEqual(GeneratedGameIndex.waveCounts.reduce(0,+), 351)
        XCTAssertFalse(GeneratedGameIndex.modelsImported)
        for (generated, wave) in zip(GeneratedGameIndex.waveSpawns, catalog.reef.waves) {
            let lanes = ["A","B"]
            let enemies = ["A","B","C","D","E","F","G"]
            let expected = wave.events.flatMap { event in
                [event.tick, lanes.firstIndex(of: event.lane) ?? -1, enemies.firstIndex(of: event.enemy) ?? -1]
            }
            XCTAssertEqual(generated, expected)
        }
        for cheese in catalog.city.cheeses {
            XCTAssertEqual(GeneratedGameIndex.recipeCumulativeWeights[cheese.key]?.last, 10000)
        }
    }
}
