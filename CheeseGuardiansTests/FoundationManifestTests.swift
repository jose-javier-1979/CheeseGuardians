import XCTest
@testable import CheeseGuardians

final class FoundationManifestTests: XCTestCase {
    @MainActor
    func testManifestRepresentsApprovedScopeNotLoadedAssets() throws {
        XCTAssertEqual(GeneratedContentManifest.schemaVersion, 1)
        XCTAssertEqual(GeneratedContentManifest.milestone, "M0")
        XCTAssertEqual(GeneratedContentManifest.expectedAnimals, 306)
        XCTAssertEqual(GeneratedContentManifest.expectedGuardians, 30)
        XCTAssertEqual(GeneratedContentManifest.expectedFormsPerGuardian, 4)
        XCTAssertFalse(GeneratedContentManifest.resourcesImported)
        XCTAssertEqual(GeneratedContentManifest.specificationSHA256.count, 64)
    }

    @MainActor
    func testReefContractTotals() throws {
        XCTAssertEqual(GeneratedContentManifest.expectedEventsPerWave.count,
                       GeneratedContentManifest.expectedWaves)
        XCTAssertEqual(GeneratedContentManifest.expectedEventsPerWave.reduce(0, +),
                       GeneratedContentManifest.expectedSpawns)
        XCTAssertEqual(GeneratedContentManifest.expectedSpawns, 351)
        XCTAssertEqual(GeneratedContentManifest.tickMilliseconds, 50)
    }

    @MainActor
    func testInitialPlayableSubsetAndUpgradeExpectations() throws {
        let ids = GeneratedContentManifest.firstPlayableGuardianIDs
        XCTAssertEqual(ids, ["G07", "G08", "G09", "G10", "G11", "G12"])
        XCTAssertEqual(Set(ids).count, ids.count)
        XCTAssertEqual(GeneratedContentManifest.expectedUpgradeTransitions, 1320)
        XCTAssertEqual(GeneratedContentManifest.expectedModels, 31)
    }
}
