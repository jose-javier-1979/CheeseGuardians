import SwiftUI

/// Temporary engineering status screen for Foundation M0, not a game screen.
/// Shows specification expectations, never implies imported or playable content.
struct ContentView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 8) {
                    Image(systemName: "shield.lefthalf.filled")
                        .font(.system(size: 36, weight: .semibold))
                        .foregroundStyle(.orange)
                        .accessibilityHidden(true)
                    Text("CheeseGuardians")
                        .font(.largeTitle.bold())
                        .accessibilityIdentifier("cg.foundation.title")
                    Text("Foundation · \(GeneratedContentManifest.milestone)")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("cg.foundation.phase")
                    Text("Development validation — not a playable release.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                VStack(alignment: .leading, spacing: 14) {
                    Text("Approved content targets").font(.headline)
                    metric("Animals", value: GeneratedContentManifest.expectedAnimals, id: "animals")
                    metric("Guardians", value: GeneratedContentManifest.expectedGuardians, id: "guardians")
                    metric("Reef waves", value: GeneratedContentManifest.expectedWaves, id: "waves")
                    metric("Expected spawns", value: GeneratedContentManifest.expectedSpawns, id: "spawns")
                    Divider()
                    Text(GeneratedContentManifest.resourcesImported ? "Resources imported" : "Resources not imported")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .accessibilityIdentifier("cg.foundation.resources")
                }
                .padding(20)
                .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 18))
                Text("Specification schema \(GeneratedContentManifest.schemaVersion)")
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
                    .accessibilityIdentifier("cg.foundation.schema")
            }
            .padding(28)
            .frame(maxWidth: 560, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .center)
        }
    }

    private func metric(_ title: String, value: Int, id: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(verbatim: String(value))
                .font(.title3.monospacedDigit().weight(.semibold))
                .accessibilityIdentifier("cg.foundation.\(id)")
        }
    }
}
