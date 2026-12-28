import Foundation
import CryptoKit
import CheeseCore

public struct M1Spec: Decodable {
    let schemaVersion: Int
    let milestone: String
    let modules: [String]
    let tables: [String: String]
    let tabIDs: [String]
    let eligibleModelsImported: Bool
    let externalAIAllowed: Bool
    let manualBuildOnly: Bool
    public static let filename = "CHEESEGUARDIANS_M1.md"

    public static func parse(_ text: String) throws -> M1Spec {
        let lines = text.components(separatedBy: .newlines)
        let starts = lines.indices.filter { lines[$0].trimmingCharacters(in: .whitespaces) == "```cg-m1" }
        guard starts.count == 1, let start = starts.first,
              let end = lines.indices.dropFirst(start + 1).first(where: { lines[$0].trimmingCharacters(in: .whitespaces) == "```" }),
              end > start + 1 else { throw SpecError.invalid("M1 requires one structured block.") }
        let bytes = Data(lines[(start+1)..<end].joined(separator: "\n").utf8)
        guard bytes.count <= 16_384 else { throw SpecError.invalid("M1 block too large.") }
        try StrictJSON.rejectDuplicateKeys(bytes)
        let s = try JSONDecoder().decode(M1Spec.self, from: bytes)
        guard s.schemaVersion == 1, s.milestone == "M1",
              s.modules == ["catalog","evolution","economy","levels","navigation","testContract"],
              s.tabIDs == ["home","animals","guardians","reef"],
              !s.eligibleModelsImported, !s.externalAIAllowed, s.manualBuildOnly,
              Set(s.tables.keys) == Set(GameCatalog.jsonFiles + ["Guardians.xcstrings"]),
              s.tables.values.allSatisfy({ $0.count == 64 && $0.utf8.allSatisfy { (48...57).contains($0) || (97...102).contains($0) } })
        else { throw SpecError.invalid("Invalid M1 contract or unauthorized policy.") }
        return s
    }
}

/// A deterministic source emitter. It adds typed indexes and schedules needed
/// by the app, not fabricated game content or natural-language evaluation.
public enum M1Generator {
    public static let filename = "GeneratedGameIndex.swift"
    private static func digest(_ data: Data) -> String {
        SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
    }
    private static func read(_ root: URL, components: [String], maxBytes: Int) throws -> Data {
        var url = root.standardizedFileURL.resolvingSymlinksInPath()
        for component in components {
            guard !component.contains("/"), component != "..", component != "." else {
                throw SpecError.invalid("Invalid resource component.")
            }
            url.appendPathComponent(component)
            if (try? FileManager.default.destinationOfSymbolicLink(atPath: url.path)) != nil {
                throw SpecError.invalid("Symlinks not allowed for generation.")
            }
        }
        let data = try Data(contentsOf: url)
        guard data.count <= maxBytes else { throw SpecError.invalid("Input too large: \(url.lastPathComponent).") }
        return data
    }

    /// JSON string syntax is not Swift string syntax for every character;
    /// emit scalar escapes for any characters outside a constrained ASCII set.
    private static func literal(_ value: String) -> String {
        let body = value.unicodeScalars.map { scalar -> String in
            let n = scalar.value
            if (32...126).contains(n), n != 34, n != 92 { return String(scalar) }
            return "\\u{\(String(n, radix: 16))}"
        }.joined()
        return "\"" + body + "\""
    }
    private static func strings(_ values: [String]) -> String { "[" + values.map(literal).joined(separator: ",") + "]" }
    private static func integers(_ values: [Int]) -> String { "[" + values.map(String.init).joined(separator: ",") + "]" }
    private static func cumulative(_ values: [Int]) -> [Int] {
        var total = 0
        return values.map { total += $0; return total }
    }
    public static func source(root: URL) throws -> String {
        let document = try read(root, components: [M1Spec.filename], maxBytes: 65_536)
        guard let text = String(data: document, encoding: .utf8) else { throw SpecError.invalid("M1 Markdown is not UTF-8.") }
        let spec = try M1Spec.parse(text)
        var tables: [String: Data] = [:]
        for name in spec.tables.keys.sorted() {
            let bytes = try read(root, components: ["CheeseGuardians","Resources","Data",name], maxBytes: 2_000_000)
            guard digest(bytes) == spec.tables[name] else { throw SpecError.invalid("Hash mismatch: \(name)") }
            try StrictJSON.rejectDuplicateKeys(bytes)
            tables[name] = bytes
        }
        func table(_ name: String) throws -> Data {
            guard let bytes = tables[name] else { throw SpecError.invalid("Missing \(name)") }
            return bytes
        }
        let catalog = try GameCatalog(read: table)
        // The string catalog is compiled by Xcode rather than read from the app
        // bundle; check both localized entries here against all actual items.
        let localization = try JSONSerialization.jsonObject(with: table("Guardians.xcstrings")) as? [String: Any]
        guard let entries = localization?["strings"] as? [String: Any], entries.count == 240 else {
            throw SpecError.invalid("The localization catalog must have 240 keys.")
        }
        for item in catalog.arena.items.values {
            for suffix in ["name","effect"] {
                guard let entry = entries["arena.\(item.id).\(suffix)"] as? [String: Any],
                      let languages = entry["localizations"] as? [String: Any],
                      Set(languages.keys) == Set(["es","en"]),
                      languages.values.allSatisfy({ value in
                          guard let info = value as? [String: Any],
                                let unit = info["stringUnit"] as? [String: Any],
                                let translation = unit["value"] as? String else { return false }
                          return !translation.isEmpty
                      }) else { throw SpecError.invalid("Missing localization for \(item.id).\(suffix)") }
            }
        }
        let ids = catalog.city.animals.map(\.id).sorted()
        let guardianIDs = catalog.guardians.map(\.id)
        let upgrades = Dictionary(grouping: catalog.upgrades, by: \.target)
        let upgradeCounts = upgrades.keys.sorted().map { "\(literal($0)):\(upgrades[$0]?.count ?? 0)" }.joined(separator: ",")
        let recipes = catalog.city.cheeses.sorted { $0.key < $1.key }.map {
            "\(literal($0.key)):\(integers(cumulative($0.weights)))"
        }.joined(separator: ",")
        let waves = catalog.reef.waves.map { wave in
            // Explicit sequence: tick, lane index (A=0,B=1), enemy index A=0…G=6.
            let laneIDs = ["A","B"]
            let enemyIDs = ["A","B","C","D","E","F","G"]
            return integers(wave.events.flatMap { event in
                [event.tick, laneIDs.firstIndex(of: event.lane) ?? -1, enemyIDs.firstIndex(of: event.enemy) ?? -1]
            })
        }.joined(separator: ",\n        ")
        let dataHashes = spec.tables.keys.sorted().map { "\(literal($0)):\(literal(spec.tables[$0] ?? ""))" }.joined(separator: ",")
        let grouped = (1...6).map { tier in integers(catalog.city.animals.filter { $0.tier == tier }.map(\.id).sorted()) }.joined(separator: ",")
        return """
        // Generated by CGGenerator M1 from the approved structured Markdown and six original tables.
        // Art and combat handlers are NOT imported by this phase.
        enum GeneratedGameIndex {
            static let milestone = "M1"
            static let specificationSHA256 = "\(digest(document))"
            static let tableSHA256: [String: String] = [\(dataHashes)]
            static let speciesIDs: [Int] = \(integers(ids))
            static let speciesIDsByTier: [[Int]] = [\(grouped)]
            static let guardianIDs: [String] = \(strings(guardianIDs))
            static let upgradeCountsByItem: [String: Int] = [\(upgradeCounts)]
            static let initialCoins = \(catalog.city.initialCash)
            static let recipeCumulativeWeights: [String: [Int]] = [\(recipes)]
            static let rarityCumulativeWeights: [Int] = \(integers(cumulative(catalog.city.rarities.map { Int($0.weight) })))
            static let mutationCumulativeWeights: [Int] = \(integers(cumulative(catalog.city.mutations.map { Int($0.weight) })))
            static let waveSpawns: [[Int]] = [
                \(waves)
            ]
            static let waveCounts: [Int] = waveSpawns.map { $0.count / 3 }
            static let tabIDs: [String] = \(strings(spec.tabIDs))
            static let modelReferences: [String] = \(strings(catalog.expectedModelNames))
            static let modelsImported = false
        }

        """
    }
    public static func write(root: URL) throws -> URL {
        let code = try source(root: root)
        let fm = FileManager.default
        var directory = root.standardizedFileURL.resolvingSymlinksInPath()
        for component in ["CheeseGuardians","Generated"] {
            directory.appendPathComponent(component)
            if (try? fm.destinationOfSymbolicLink(atPath: directory.path)) != nil {
                throw SpecError.invalid("Symlink in M1 output path.")
            }
        }
        try fm.createDirectory(at: directory, withIntermediateDirectories: true)
        let output = directory.appendingPathComponent(filename)
        if (try? fm.destinationOfSymbolicLink(atPath: output.path)) != nil {
            throw SpecError.invalid("Symlink at M1 output.")
        }
        try Data(code.utf8).write(to: output, options: .atomic)
        return output
    }
}
