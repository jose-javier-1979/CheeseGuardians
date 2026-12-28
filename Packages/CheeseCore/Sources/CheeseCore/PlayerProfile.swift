import Foundation

public enum EconomyError: LocalizedError, Equatable {
    case invalidAmount, insufficientFunds, conflictingTransaction, invalidProfile, damagedSave
    public var errorDescription: String? {
        switch self {
        case .invalidAmount: return "Importe no válido."
        case .insufficientFunds: return "Saldo insuficiente."
        case .conflictingTransaction: return "La transacción ya existe con otro importe."
        case .invalidProfile: return "El perfil no es compatible."
        case .damagedSave: return "No se puede recuperar el progreso. Conservamos el archivo original."
        }
    }
}

/// A signed transaction belongs to one wallet; reapplying an ID cannot change money.
public struct Wallet: Codable, Equatable, Sendable {
    public private(set) var balance: Int
    public private(set) var ledger: [UUID: Int] = [:]
    public init(initial: Int) throws {
        guard initial >= 0 else { throw EconomyError.invalidAmount }
        balance = initial
    }
    @discardableResult
    public mutating func apply(id: UUID, amount: Int) throws -> Bool {
        guard amount != 0 else { throw EconomyError.invalidAmount }
        if let previous = ledger[id] {
            guard previous == amount else { throw EconomyError.conflictingTransaction }
            return false
        }
        let (next, overflow) = balance.addingReportingOverflow(amount)
        guard !overflow else { throw EconomyError.invalidAmount }
        guard next >= 0 else { throw EconomyError.insufficientFunds }
        balance = next
        ledger[id] = amount
        return true
    }
}

/// SplitMix64 produces an identical sequence from the same seed. Rejection
/// sampling eliminates modulo bias for weighted rarity/mutation selection.
public struct GameRandom: Codable, Equatable, Sendable {
    public private(set) var state: UInt64
    public init(seed: UInt64) { state = seed }
    public mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        return z ^ (z >> 31)
    }
    public mutating func below(_ upper: UInt64) throws -> UInt64 {
        guard upper > 0 else { throw EconomyError.invalidAmount }
        let threshold = (0 &- upper) % upper
        while true {
            let value = next()
            if value >= threshold { return value % upper }
        }
    }
    public static func weightedIndex(weights: [Int], ticket: Int) throws -> Int {
        guard !weights.isEmpty, weights.allSatisfy({ (0...10_000).contains($0) }),
              weights.count <= 1000, weights.reduce(0, +) == 10_000,
              (0..<10_000).contains(ticket) else { throw EconomyError.invalidAmount }
        var end = 0
        for (index, weight) in weights.enumerated() {
            end += weight
            if ticket < end { return index }
        }
        throw EconomyError.invalidAmount
    }
    public mutating func choose(weights: [Int]) throws -> Int {
        try Self.weightedIndex(weights: weights, ticket: Int(below(10_000)))
    }
}

public struct FixedTickClock: Codable, Equatable, Sendable {
    public private(set) var tick: UInt64 = 0
    public private(set) var paused = false
    public init() {}
    public mutating func setPaused(_ value: Bool) { paused = value }
    public mutating func advance() {
        if !paused && tick < UInt64.max { tick += 1 }
    }
}

/// Favorites are an observation list, not acquired guardians. The real
/// incubation and collection instance model will be added in M2.
public struct PlayerProfile: Codable, Equatable, Sendable {
    public let schemaVersion: Int
    public let id: UUID
    public var coins: Wallet
    public var favoriteSpecies: Set<Int>
    public var favoriteGuardians: Set<String>
    public let createdAt: Date
    public var random: GameRandom

    public init(initialCash: Int, id: UUID = UUID(), now: Date = Date(), seed: UInt64) throws {
        schemaVersion = 1
        self.id = id
        coins = try Wallet(initial: initialCash)
        favoriteSpecies = []
        favoriteGuardians = []
        createdAt = now
        random = GameRandom(seed: seed)
    }

    public func validate(catalog: GameCatalog) throws {
        let species = Set(catalog.city.animals.map(\.id))
        let guardians = Set(catalog.guardians.map(\.id))
        guard schemaVersion == 1, coins.balance >= 0,
              favoriteSpecies.isSubset(of: species), favoriteGuardians.isSubset(of: guardians)
        else { throw EconomyError.invalidProfile }
    }
}

/// The app stores progress in its sandbox only. Decode and validate the primary
/// file; if invalid, try the last known valid backup. Never replace a corrupt
/// primary with a fresh profile silently.
public struct ProfileStore {
    public let directory: URL
    private var primary: URL { directory.appendingPathComponent("profile.json") }
    private var backup: URL { directory.appendingPathComponent("profile.backup.json") }
    public init(directory: URL) { self.directory = directory }
    private func decode(_ url: URL, catalog: GameCatalog) throws -> PlayerProfile {
        let data = try Data(contentsOf: url)
        guard data.count <= 8_000_000 else { throw EconomyError.invalidProfile }
        let result = try JSONDecoder().decode(PlayerProfile.self, from: data)
        try result.validate(catalog: catalog)
        return result
    }

    public func load(catalog: GameCatalog, create: () throws -> PlayerProfile) throws -> (profile: PlayerProfile, recovered: Bool) {
        let fm = FileManager.default
        if !fm.fileExists(atPath: primary.path) && !fm.fileExists(atPath: backup.path) {
            let profile = try create()
            try save(profile, catalog: catalog)
            return (profile, false)
        }
        if let current = try? decode(primary, catalog: catalog) { return (current, false) }
        if let previous = try? decode(backup, catalog: catalog) {
            // Preserve the damaged primary for diagnostics before recovery.
            if fm.fileExists(atPath: primary.path) {
                try fm.copyItem(at: primary, to: directory.appendingPathComponent("profile.corrupt-\(UUID().uuidString).json"))
            }
            try save(previous, catalog: catalog)
            return (previous, true)
        }
        throw EconomyError.damagedSave
    }

    public func save(_ profile: PlayerProfile, catalog: GameCatalog) throws {
        try profile.validate(catalog: catalog)
        let fm = FileManager.default
        try fm.createDirectory(at: directory, withIntermediateDirectories: true)
        if let _ = try? decode(primary, catalog: catalog) {
            let previous = try Data(contentsOf: primary)
            try previous.write(to: backup, options: .atomic)
        }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        try encoder.encode(profile).write(to: primary, options: .atomic)
    }
}
