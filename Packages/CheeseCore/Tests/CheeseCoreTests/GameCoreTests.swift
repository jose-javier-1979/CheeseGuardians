import Foundation
import XCTest
@testable import CheeseCore

final class GameCoreTests: XCTestCase {
    private func catalog() throws -> GameCatalog {
        var root = URL(fileURLWithPath: #filePath)
        for _ in 0..<5 { root.deleteLastPathComponent() }
        let directory = root.appendingPathComponent("CheeseGuardians/Resources/Data")
        return try GameCatalog(read: { try Data(contentsOf: directory.appendingPathComponent($0)) })
    }

    func testRealCatalogAndReef() throws {
        let c = try catalog()
        XCTAssertEqual(c.city.animals.count, 306)
        XCTAssertEqual(c.guardians.count, 30)
        XCTAssertEqual(c.upgrades.count, 1320)
        XCTAssertEqual(c.expectedModelNames.count, 31)
        XCTAssertEqual(c.reef.waves.flatMap(\.events).count, 351)
        XCTAssertEqual(c.reef.waves.last?.events.filter { $0.enemy == "G" }.first?.tick, 160)
    }

    func testSwordfishStatisticsAndEconomy() throws {
        let c = try catalog()
        let fish = try XCTUnwrap(c.arena.items["G11"])
        let second = try XCTUnwrap(fish.forms?["II"])
        XCTAssertEqual(second.D, 24)
        XCTAssertEqual(second.R, 38)
        XCTAssertEqual(second.T, 0.95)
        var wallet = try Wallet(initial: 290)
        XCTAssertTrue(try wallet.apply(id: UUID(), amount: -fish.cost))
        XCTAssertTrue(try wallet.apply(id: UUID(), amount: -second.cost))
        XCTAssertEqual(wallet.balance, 15)
    }

    func testWalletRejectsOverdraftAndDuplicateCredit() throws {
        var wallet = try Wallet(initial: 300)
        let id = UUID()
        XCTAssertTrue(try wallet.apply(id: id, amount: -150))
        XCTAssertFalse(try wallet.apply(id: id, amount: -150))
        XCTAssertThrowsError(try wallet.apply(id: id, amount: 150))
        XCTAssertThrowsError(try wallet.apply(id: UUID(), amount: -151))
        XCTAssertEqual(wallet.balance, 150)
        let reward = UUID()
        XCTAssertTrue(try wallet.apply(id: reward, amount: 20))
        XCTAssertFalse(try wallet.apply(id: reward, amount: 20))
        XCTAssertEqual(wallet.balance, 170)
    }

    func testWeightedSelectionAtEveryBoundary() throws {
        let weights = [6000,2500,1000,400,90,10]
        let tickets = [0,5999,6000,8499,8500,9499,9500,9899,9900,9989,9990,9999]
        let expected = [0,0,1,1,2,2,3,3,4,4,5,5]
        for (ticket,index) in zip(tickets, expected) {
            XCTAssertEqual(try GameRandom.weightedIndex(weights: weights, ticket: ticket), index)
        }
        XCTAssertThrowsError(try GameRandom.weightedIndex(weights: weights, ticket: 10000))
        XCTAssertThrowsError(try GameRandom.weightedIndex(weights: [1,2], ticket: 1))
    }

    func testSeedAndFixedTickRepeatability() throws {
        var a = GameRandom(seed: 273), b = GameRandom(seed: 273)
        for _ in 0..<200 { XCTAssertEqual(a.next(), b.next()) }
        var clock = FixedTickClock()
        for _ in 0..<20 { clock.advance() }
        clock.setPaused(true)
        for _ in 0..<10 { clock.advance() }
        XCTAssertEqual(clock.tick, 20)
        clock.setPaused(false)
        clock.advance()
        XCTAssertEqual(clock.tick, 21)
    }

    func testProfilePersistenceAndBackupRecovery() throws {
        let catalog = try catalog()
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = ProfileStore(directory: directory)
        let initial = try store.load(catalog: catalog) { try PlayerProfile(initialCash: 300, seed: 1) }.profile
        var mid = initial
        mid.favoriteSpecies.insert(271)
        try store.save(mid, catalog: catalog)
        var latest = mid
        latest.favoriteGuardians.insert("G09")
        try store.save(latest, catalog: catalog)
        let loaded = try store.load(catalog: catalog) { throw EconomyError.invalidProfile }
        XCTAssertEqual(loaded.profile, latest)
        XCTAssertFalse(loaded.recovered)
        try Data("bad".utf8).write(to: directory.appendingPathComponent("profile.json"))
        let recovered = try store.load(catalog: catalog) { throw EconomyError.invalidProfile }
        XCTAssertTrue(recovered.recovered)
        XCTAssertEqual(recovered.profile, mid)
        XCTAssertEqual(recovered.profile.id, initial.id)
    }

    func testDamagedSaveNeverSilentlyCreatesProfile() throws {
        let catalog = try catalog()
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        let file = directory.appendingPathComponent("profile.json")
        let bytes = Data("corrupt".utf8)
        try bytes.write(to: file)
        XCTAssertThrowsError(try ProfileStore(directory: directory).load(catalog: catalog) {
            XCTFail("Must preserve damaged user save.")
            return try PlayerProfile(initialCash: 300, seed: 1)
        })
        XCTAssertEqual(try Data(contentsOf: file), bytes)
    }
}
