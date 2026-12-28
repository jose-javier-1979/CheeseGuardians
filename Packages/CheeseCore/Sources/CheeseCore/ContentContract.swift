import Foundation

/// Counts from the approved specification. These are expectations, not loaded assets.
public struct CatalogContract: Decodable, Equatable, Sendable {
    public let cityAnimals: Int
    public let arenaItems: Int
    public let guardianSpecies: Int
    public let forms: [String]
    public let firstPlayableGuardianIDs: [String]
    public let upgradeTransitions: Int
    public let localizedCatalogKeys: Int
    public let referenceModels: Int
    public let referencePortraits: Int
    public let enabledEducationalLessons: Int

    public func validate() throws {
        let counts = [cityAnimals, arenaItems, guardianSpecies, upgradeTransitions,
                      localizedCatalogKeys, referenceModels, referencePortraits]
        guard counts.allSatisfy({ (1...1_000_000).contains($0) }),
              guardianSpecies <= cityAnimals, guardianSpecies <= arenaItems,
              forms == ["I", "II", "A", "B"],
              !firstPlayableGuardianIDs.isEmpty,
              Set(firstPlayableGuardianIDs).count == firstPlayableGuardianIDs.count,
              firstPlayableGuardianIDs.count <= guardianSpecies,
              firstPlayableGuardianIDs.allSatisfy({ id in
                  guard id.hasPrefix("G"), id.utf8.count == 3,
                        id.dropFirst().utf8.allSatisfy({ (48...57).contains($0) }),
                        let number = Int(id.dropFirst()) else { return false }
                  return (1...guardianSpecies).contains(number)
              }),
              (0...1_000_000).contains(enabledEducationalLessons)
        else { throw ContractError.invalidCatalog }
    }
}

public struct ReefContract: Decodable, Equatable, Sendable {
    public let waves: Int
    public let spawnEvents: Int
    public let eventsPerWave: [Int]
    public let enemyTypes: Int
    public let tickMilliseconds: Int
    public let initialPearls: Int
    public let initialEnergy: Int
    public let initialEggs: Int
    public let eggRecoveryTicks: Int
    public let maxUnits: Int
    public let bossWave: Int
    public let bossSpawnTick: Int

    public func validate() throws {
        guard (1...1_000).contains(waves), eventsPerWave.count == waves,
              eventsPerWave.allSatisfy({ (1...10_000).contains($0) }),
              eventsPerWave.reduce(0, +) == spawnEvents,
              (1...1_000).contains(enemyTypes),
              (1...1_000).contains(tickMilliseconds),
              (0...1_000_000).contains(initialPearls),
              (0...1_000_000).contains(initialEnergy),
              (1...1_000).contains(initialEggs),
              (1...1_000_000).contains(eggRecoveryTicks),
              (1...1_000).contains(maxUnits),
              (1...waves).contains(bossWave),
              (0...1_000_000).contains(bossSpawnTick)
        else { throw ContractError.invalidReef }
    }
}

public enum ContractError: LocalizedError, Equatable {
    case invalidCatalog
    case invalidReef
    public var errorDescription: String? {
        switch self {
        case .invalidCatalog: return "Invalid catalog expectations or guardian identifiers."
        case .invalidReef: return "Invalid Reef wave totals, limits or timing."
        }
    }
}
