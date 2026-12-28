# M0 — execution contract

The project specification was approved by the owner on 28 December 2026.
The only authorized milestone is M0. The generated Swift manifest contains
contract expectations, NOT imported/implemented game content.

## Cloud

Use workflow **CG V1 Foundation**, branch **development/v1-foundation**,
manual start, one iOS destination, Required to Pass, no distribution.
The executable `ci_scripts/ci_post_clone.sh` runs the two Swift package
test suites, parses the approved Markdown, generates the same Swift file
twice and checks the SHA-256. The app builds the generated manifest.
Unit and UI test targets are included in the shared scheme. The CI worker
has no external AI/API credentials and the packages use no remote dependencies.

The project still has the original entry point and signing/settings.
The two additional test targets and scheme follow the already validated
Xcode project layout. CheeseCore is a local Swift package used by the
generator and tested by CI; connecting it to the app target is reserved for M1.
The M0 status screen is intentionally not a game interface; it will be replaced
by the actual app router once content loading is implemented.

## Mac

From the repository root, before building this first revision locally:

```bash
./ci_scripts/ci_post_clone.sh
open CheeseGuardians.xcodeproj
```

The generated file is not tracked initially: Xcode Cloud must produce it.
Retrieve only the allowlisted generated file from the Apple log
(`CG_M0_GENERATED_BEGIN` through `CG_M0_GENERATED_END`) and verify its
SHA-256 before a later source commit. Do not recover secrets or raw player data.
Do not start M1 until execution results have been reviewed.

## Acceptance

- CLI test suite actually executes against the real Markdown and altered
  negative fixtures (duplicate block/key, missing field, malformed JSON,
  invalid version, traversal, forbidden policy, wrong count, draft gate,
  deterministic output and symlink protection).
- CheeseCore tests its pure data contract.
- Apple Test action executes all three manifest unit tests and the UI smoke
  test, including screenshot. No release or gameplay claim.
- An independent source/hash review is required before accepting M0.
