import Foundation
import CheeseCore

public struct Spec: Decodable {
    public let schemaVersion: Int
    public let project: String
    public let state: String
    public let authorizedMilestone: String?
    public let baseCommit: String
    public let platformPriority: [String]
    public let minimumIOS: String
    public let externalAIAllowed: Bool
    public let automaticBuildsAllowed: Bool
    public let distributionAllowed: Bool
    public let catalog: CatalogContract
    public let reef: ReefContract
    public let workshop: Workshop
    public let resources: Resources
    public let cloud: Cloud
    public let acceptanceGroups: [String]

    public struct Workshop: Decodable {
        public let referenceSessionSeconds: Int
    }
    public struct Resources: Decodable {
        public let sourceState: String
        public let dataRoot: String
        public let requiredTables: [String]
        public let expectedSha256: [String: String]
        public let generatedRoot: String
    }
    public struct Cloud: Decodable {
        public let scheme: String
        public let requiredAction: String
        public let referenceSimulator: String
        public let referenceRuntime: String
        public let maxInitialDestinations: Int
        public let manualOnly: Bool
    }
    public static let filename = "CHEESEGUARDIANS_V1_SPEC.md"

    public static func parse(_ markdown: String) throws -> Spec {
        let lines = markdown.components(separatedBy: .newlines)
        let openings = lines.indices.filter { lines[$0].trimmingCharacters(in: .whitespaces) == "```cg-spec" }
        guard openings.count == 1, let start = openings.first,
              let end = lines.indices.dropFirst(start + 1).first(where: {
                  lines[$0].trimmingCharacters(in: .whitespaces) == "```"
              }), end > start + 1
        else { throw SpecError.invalid("Expected exactly one nonempty cg-spec fenced block.") }

        let json = Data(lines[(start+1)..<end].joined(separator: "\n").utf8)
        guard json.count <= 64 * 1024 else { throw SpecError.invalid("cg-spec exceeds 64 KiB") }
        // Check syntax using Foundation, then reject duplicate object keys before typed decoding.
        let object = try JSONSerialization.jsonObject(with: json)
        guard let root = object as? [String: Any], root.keys.contains("authorizedMilestone") else {
            throw SpecError.invalid("Missing authorizedMilestone or root object.")
        }
        try StrictJSON.rejectDuplicateKeys(json)
        let specification = try JSONDecoder().decode(Spec.self, from: json)
        try Validator.validate(specification)
        return specification
    }
}

public enum SpecError: LocalizedError {
    case invalid(String)
    public var errorDescription: String? {
        if case let .invalid(message) = self { return message }
        return "Invalid specification."
    }
}
