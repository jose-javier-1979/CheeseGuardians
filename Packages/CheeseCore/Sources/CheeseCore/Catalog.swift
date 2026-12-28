import Foundation

public struct AnimalSpecies: Codable, Identifiable, Equatable, Sendable {
    public let id: Int
    public let nameES: String
    public let body: String
    public let family: String
    public let tier: Int
    public let variant: Int
    public let field: Bool
    public let ritual: String
    public let habitat: String
    public let rank: Int
    public let ability: String
    public let income: Double
    public let mount: Bool
    public let travel: String
}

public struct Rarity: Codable, Sendable {
    public let weight: Double
    public let income: Double
    public let name: String
}
public struct Mutation: Codable, Sendable {
    public let weight: Double
    public let mult: Double
    public let id: String
    public let name: String
}
public struct CheeseRecipe: Codable, Identifiable, Sendable {
    public var id: String { key }
    public let key: String
    public let name: String
    public let cost: Double
    public let unlock: Double
    public let level: Double
    public let bonus: Double
    public let incubate: Double
    public let weights: [Int]
}
public struct WorkshopStation: Codable, Sendable {
    public let key: String
    public let name: String
    public let price: Double
    public let level: Double
    public let tolerance: Double
    public let bonus: Double
}
public struct Farm: Codable, Sendable {
    public let key: String
    public let name: String
    public let price: Double
    public let level: Double
    public let capacity: Double
    public let incubators: Double
}
public struct Ritual: Codable, Sendable {
    public let en: String
    public let es: String
}
public struct CityCatalog: Codable, Sendable {
    public let animals: [AnimalSpecies]
    public let rarities: [Rarity]
    public let mutations: [Mutation]
    public let cheeses: [CheeseRecipe]
    public let stations: [WorkshopStation]
    public let farms: [Farm]
    public let rituals: [String: Ritual]
    public let levels: Int
    public let initialCash: Int
}

public struct GuardianForm: Codable, Sendable {
    public let D: Double
    public let R: Double
    public let T: Double
    public let cost: Int
    public let model: String?
    public let cap: Double?
    public let V: Double?
    public let L: Double?
    public let pierce: Double?
    public let carrier: Double?
    public let area: Double?
    public let reveal: Double?
    public let stun: Double?
    public let stunCD: Double?
    public let aura: Double?
    public let eggSlow: Double?
    public let elite: Double?
    public let block: Double?
    public let line: Double?
    public let carrierSlow: Double?
    public let duration: Double?
    public let slow: Double?
    public let support: Double?
}

public struct ArenaItem: Codable, Identifiable, Sendable {
    public let id: String
    public let key: String
    public let es: String
    public let en: String
    public let effectES: String
    public let effectEN: String
    public let cost: Int
    public let currency: String
    public let damage: Double?
    public let radius: Double?
    public let interval: Double?
    public let family: String?
    public let medium: String?
    public let forms: [String: GuardianForm]?
    public let cooldown: Double?
    public let duration: Double?
    public let abilities: [String: String]?
}
public struct ArenaCatalog: Codable, Sendable {
    public let items: [String: ArenaItem]
    public let start: [String: Int]
    public let loadout: [String]
    public let branchLimits: [Int]
}
public struct UpgradeTransition: Codable, Identifiable, Sendable {
    public let id: String
    public let target: String
    public let branch: String
    public let rank: Int
    public let requires: String?
    public let cost: Int
    public let currency: String
    public let metric: String
    public let before: Double
    public let after: Double
    public let es: String
    public let en: String
}
public struct ReefSpawn: Codable, Hashable, Sendable {
    public let tick: Int
    public let lane: String
    public let enemy: String
}
public struct ReefWave: Codable, Identifiable, Sendable {
    public var id: Int { n }
    public let n: Int
    public let es: String
    public let en: String
    public let interval: Double
    public let bonus: Int
    public let focusES: String
    public let events: [ReefSpawn]
}
public struct ReefEnemy: Codable, Sendable {
    public let es: String
    public let en: String
    public let hp: Int
    public let speed: Double
    public let escapeMultiplier: Double
    public let armor: Double
    public let reward: Int
    public let traitES: String
    public let model: String
}
public struct ReefCatalog: Codable, Sendable {
    public let config: [String: Double]
    public let paths: [String: [[Double]]]
    public let classicAnchors: [String: [Double]]
    public let nest: [Double]
    public let slots: [[Double]]
    public let enemies: [String: ReefEnemy]
    public let waves: [ReefWave]
}
public struct Topic: Codable, Sendable {
    public let domainES: String
    public let topicES: String
}

public enum CatalogError: LocalizedError, Equatable {
    case invalid(String)
    public var errorDescription: String? {
        switch self { case .invalid(let message): return message }
    }
}

/// Immutable decoded source data. Asset references deliberately do not imply
/// verified rendering, ownership, or implemented combat behaviors.
public struct GameCatalog: Sendable {
    public let city: CityCatalog
    public let arena: ArenaCatalog
    public let upgrades: [UpgradeTransition]
    public let reef: ReefCatalog
    public let topics: [String: Topic]
    public var guardians: [ArenaItem] {
        arena.items.values.filter { $0.id.hasPrefix("G") }.sorted { $0.id < $1.id }
    }
    public var expectedModelNames: [String] {
        (guardians.flatMap { $0.forms?.values.compactMap(\.model) ?? [] } +
         reef.enemies.values.map(\.model)).sorted()
    }

    public static let jsonFiles = ["City.json", "Arena.json", "Upgrades.json",
                                  "CoralRefuge.json", "Topics.json"]

    public init(read: (String) throws -> Data) throws {
        let decoder = JSONDecoder()
        city = try decoder.decode(CityCatalog.self, from: read("City.json"))
        arena = try decoder.decode(ArenaCatalog.self, from: read("Arena.json"))
        upgrades = try decoder.decode([UpgradeTransition].self, from: read("Upgrades.json"))
        reef = try decoder.decode(ReefCatalog.self, from: read("CoralRefuge.json"))
        topics = try decoder.decode([String: Topic].self, from: read("Topics.json"))
        try validate()
    }

    private func validate() throws {
        func require(_ condition: Bool, _ why: String) throws {
            if !condition { throw CatalogError.invalid(why) }
        }
        let animals = city.animals
        try require(animals.count == 306 && Set(animals.map(\.id)).count == animals.count,
                    "City: expected 306 unique species.")
        try require(city.initialCash == 300 && city.levels == 5000 && city.rituals.count == 7 &&
                    animals.allSatisfy { $0.id > 0 && (1...6).contains($0.tier) &&
                        !$0.nameES.isEmpty && $0.income.isFinite && $0.income >= 0 &&
                        city.rituals[$0.ritual] != nil },
                    "City: invalid animal, ritual or initial economy.")
        let rarityWeights = city.rarities.map(\.weight)
        let mutationWeights = city.mutations.map(\.weight)
        for weights in [rarityWeights, mutationWeights] {
            try require(weights.allSatisfy { $0.isFinite && $0 >= 0 && $0.rounded() == $0 } &&
                        weights.reduce(0, +) == 10_000, "City: invalid probability table.")
        }
        try require(rarityWeights.count == 6 && mutationWeights.count == 5 &&
                    Set(city.mutations.map(\.id)).count == 5, "City: invalid rarity or mutation count.")
        try require(city.cheeses.count == 8 && Set(city.cheeses.map(\.key)).count == 8 &&
                    city.cheeses.allSatisfy {
                        $0.weights.count == 6 && $0.weights.allSatisfy { (0...10_000).contains($0) } &&
                        $0.weights.reduce(0, +) == 10_000 && $0.cost >= 0 && $0.cost.rounded() == $0.cost &&
                        $0.unlock >= 0 && $0.level >= 1 && $0.incubate > 0
                    }, "City: invalid recipe.")
        try require(city.stations.count == 8 && city.farms.count == 6, "City: invalid station/farm count.")

        let categories = Dictionary(grouping: arena.items.keys, by: { String($0.prefix(1)) }).mapValues(\.count)
        try require(categories == ["G":30,"S":24,"P":24,"T":18,"R":12,"H":12],
                    "Arena: invalid category totals.")
        try require(arena.items.allSatisfy { $0.key == $0.value.id &&
                    $0.value.cost >= 0 && ["pearls","energy"].contains($0.value.currency) &&
                    !$0.value.es.isEmpty && !$0.value.en.isEmpty } &&
                    arena.loadout.allSatisfy { arena.items[$0] != nil }, "Arena: invalid item or loadout.")
        let first = Set(["G07","G08","G09","G10","G11","G12"])
        for guardian in guardians {
            guard let forms = guardian.forms else { throw CatalogError.invalid("Missing guardian forms.") }
            try require(Set(forms.keys) == Set(["I","II","A","B"]), "Arena: incomplete forms for \(guardian.id).")
            try require(forms.values.allSatisfy { $0.D.isFinite && $0.D > 0 && $0.R.isFinite &&
                            $0.R > 0 && $0.T.isFinite && $0.T > 0 && $0.cost >= 0 },
                        "Arena: invalid combat stats.")
            try require(forms["I"]?.cost == guardian.cost, "Arena: inconsistent base cost.")
            try require(forms.values.allSatisfy { first.contains(guardian.id) ? ($0.model?.hasSuffix(".usdz") == true) : $0.model == nil },
                        "Arena: model reference eligibility mismatch.")
        }

        try require(upgrades.count == 1320 && Set(upgrades.map(\.id)).count == upgrades.count,
                    "Upgrades: invalid count or duplicate ID.")
        let byID = Dictionary(uniqueKeysWithValues: upgrades.map { ($0.id, $0) })
        for row in upgrades {
            try require(arena.items[row.target] != nil && row.rank > 0 && row.rank <= 20 &&
                        row.cost >= 0 && row.before.isFinite && row.after.isFinite &&
                        ["pearls","xp"].contains(row.currency), "Upgrades: invalid row \(row.id).")
            if let parentID = row.requires {
                guard let parent = byID[parentID] else { throw CatalogError.invalid("Missing upgrade prerequisite.") }
                // A strictly decreasing rank within the same branch proves the graph is acyclic.
                try require(parent.target == row.target && parent.branch == row.branch &&
                            parent.rank == row.rank - 1, "Upgrades: invalid prerequisite or cycle.")
            } else {
                try require(row.rank == 1, "Upgrades: missing prerequisite.")
            }
        }
        let counts = [7,10,13,24,13,20,19,24,22,26,22,39,34,39,39]
        try require(reef.waves.map(\.n) == Array(1...15) && reef.waves.map { $0.events.count } == counts &&
                    reef.waves.flatMap(\.events).count == 351 && reef.enemies.count == 7 &&
                    Set(reef.paths.keys) == Set(["A","B"]) && reef.classicAnchors.count == 12,
                    "Reef: incorrect wave, route or enemy totals.")
        for path in reef.paths.values {
            try require(path.count >= 2 && path.allSatisfy { $0.count == 2 && $0.allSatisfy(\.isFinite) },
                        "Reef: invalid route coordinate.")
        }
        for wave in reef.waves {
            try require(wave.bonus >= 0 && zip(wave.events, wave.events.dropFirst()).allSatisfy { $0.0.tick <= $0.1.tick } &&
                        Set(wave.events).count == wave.events.count &&
                        wave.events.allSatisfy { $0.tick >= 0 && reef.enemies[$0.enemy] != nil && reef.paths[$0.lane] != nil },
                        "Reef: invalid event in wave \(wave.n).")
        }
        try require(reef.waves.last?.events.filter { $0.enemy == "G" } == [ReefSpawn(tick: 160, lane: "A", enemy: "G")],
                    "Reef: boss event mismatch.")
        try require(reef.config["dt"] == 0.05 && reef.config["pearls"] == 290 &&
                    reef.config["energy"] == 35 && reef.config["eggs"] == 3 &&
                    reef.config["recovery"] == 25 && reef.config["maxUnits"] == 6,
                    "Reef: invalid initial configuration.")
        try require(expectedModelNames.count == 31 && Set(expectedModelNames).count == 31 &&
                    expectedModelNames.allSatisfy { !$0.contains("/") && !$0.contains("..") },
                    "Reef: invalid model reference.")
        try require(topics.count == 100 && topics.values.allSatisfy { !$0.domainES.isEmpty },
                    "Topics: invalid reference labels.")
    }
}
