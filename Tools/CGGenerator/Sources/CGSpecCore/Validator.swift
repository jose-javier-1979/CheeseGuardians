import Foundation

public enum Validator {
    public static func validate(_ s: Spec) throws {
        guard s.schemaVersion == 1, s.project == "CheeseGuardians",
              isLowerHex(s.baseCommit, count: 40),
              ["draft", "approved"].contains(s.state),
              (s.state == "draft" && s.authorizedMilestone == nil)
                || (s.state == "approved" && s.authorizedMilestone == "M0")
        else { throw SpecError.invalid("Unknown schema, project, commit or milestone.") }
        guard s.platformPriority == ["iOS","macOS","visionOS"],
              s.minimumIOS == "27.2", !s.externalAIAllowed,
              !s.automaticBuildsAllowed, !s.distributionAllowed
        else { throw SpecError.invalid("Unauthorized platform or execution policy.") }
        guard s.resources.sourceState == "notImported",
              s.resources.dataRoot == "CheeseGuardians/Resources/Data",
              s.resources.generatedRoot == "CheeseGuardians/Generated",
              s.resources.requiredTables == ["City.json","Arena.json","Upgrades.json","CoralRefuge.json"],
              Set(s.resources.expectedSha256.keys) == Set(s.resources.requiredTables),
              s.resources.expectedSha256.values.allSatisfy({ isLowerHex($0, count: 64) })
        else { throw SpecError.invalid("Invalid or unauthorized M0 resource paths/hashes.") }
        guard s.cloud.scheme == s.project, s.cloud.requiredAction == "Test - iOS",
              s.cloud.manualOnly, s.cloud.maxInitialDestinations == 1,
              !s.cloud.referenceSimulator.isEmpty, !s.cloud.referenceRuntime.isEmpty,
              (1...300).contains(s.workshop.referenceSessionSeconds),
              s.acceptanceGroups == ["SPEC","DATA","CORE","WORKSHOP","COLLECTION","BATTLE","UI","SAVE","PERF","RELEASE"]
        else { throw SpecError.invalid("Invalid cloud, workshop or acceptance configuration.") }
        try s.catalog.validate()
        try s.reef.validate()
    }

    private static func isLowerHex(_ value: String, count: Int) -> Bool {
        value.utf8.count == count && value.utf8.allSatisfy {
            (48...57).contains($0) || (97...102).contains($0)
        }
    }
}
