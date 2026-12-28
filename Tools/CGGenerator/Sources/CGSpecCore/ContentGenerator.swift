import Foundation
import CryptoKit

public enum ContentGenerator {
    public static let outputFilename = "GeneratedContentManifest.swift"

    public static func source(from spec: Spec, input: Data) throws -> String {
        try Validator.validate(spec)
        guard spec.state == "approved", spec.authorizedMilestone == "M0" else {
            throw SpecError.invalid("M0 generation requires explicit approval.")
        }
        let c = spec.catalog
        let r = spec.reef
        let sourceHash = SHA256.hash(data: input).map { String(format: "%02x", $0) }.joined()
        // Only validated fixed-format IDs and numeric values are interpolated as Swift source.
        let ids = c.firstPlayableGuardianIDs.map { "\"\($0)\"" }.joined(separator: ", ")
        let events = r.eventsPerWave.map(String.init).joined(separator: ", ")
        return """
        // Generated from CHEESEGUARDIANS_V1_SPEC.md by CGGenerator schema 1.
        // M0 contract expectations ONLY: do not infer that assets or gameplay are implemented.
        enum GeneratedContentManifest {
            static let schemaVersion = \(spec.schemaVersion)
            static let milestone = "M0"
            static let specificationSHA256 = "\(sourceHash)"
            static let resourcesImported = false
            static let expectedAnimals = \(c.cityAnimals)
            static let expectedArenaItems = \(c.arenaItems)
            static let expectedGuardians = \(c.guardianSpecies)
            static let expectedFormsPerGuardian = \(c.forms.count)
            static let firstPlayableGuardianIDs: [String] = [\(ids)]
            static let expectedUpgradeTransitions = \(c.upgradeTransitions)
            static let expectedLocalizedKeys = \(c.localizedCatalogKeys)
            static let expectedModels = \(c.referenceModels)
            static let expectedPortraits = \(c.referencePortraits)
            static let expectedWaves = \(r.waves)
            static let expectedSpawns = \(r.spawnEvents)
            static let expectedEventsPerWave: [Int] = [\(events)]
            static let tickMilliseconds = \(r.tickMilliseconds)
            static let initialPearls = \(r.initialPearls)
            static let initialEnergy = \(r.initialEnergy)
            static let initialEggs = \(r.initialEggs)
            static let maxUnits = \(r.maxUnits)
            static let workshopSeconds = \(spec.workshop.referenceSessionSeconds)
        }

        """
    }

    /// The caller supplies the repo root, never an arbitrary output path.
    /// Disallow symlinks in existing output components (even symlinks resolving inside the repo).
    public static func write(_ source: String, root: URL) throws -> URL {
        let fm = FileManager.default
        let canonicalRoot = root.standardizedFileURL.resolvingSymlinksInPath()
        var parent = canonicalRoot
        for component in ["CheeseGuardians", "Generated"] {
            parent = parent.appendingPathComponent(component, isDirectory: true)
            if (try? fm.destinationOfSymbolicLink(atPath: parent.path)) != nil {
                throw SpecError.invalid("Symlink in generated directory.")
            }
            var directory: ObjCBool = false
            if fm.fileExists(atPath: parent.path, isDirectory: &directory) {
                guard directory.boolValue else { throw SpecError.invalid("Generated path is not a directory.") }
            } else {
                try fm.createDirectory(at: parent, withIntermediateDirectories: false)
            }
        }
        let destination = parent.appendingPathComponent(outputFilename, isDirectory: false)
        if (try? fm.destinationOfSymbolicLink(atPath: destination.path)) != nil {
            throw SpecError.invalid("Symlink at generated file.")
        }
        guard destination.resolvingSymlinksInPath().path.hasPrefix(canonicalRoot.path + "/") else {
            throw SpecError.invalid("Generated file escapes the repository.")
        }
        try Data(source.utf8).write(to: destination, options: .atomic)
        return destination
    }
}
