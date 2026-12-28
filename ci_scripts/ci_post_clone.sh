#!/bin/bash
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd -P)"
tool="$root/Tools/CGGenerator"
core="$root/Packages/CheeseCore"
output="$root/CheeseGuardians/Generated/GeneratedContentManifest.swift"

echo "CG_M0 checkout $(git -C "$root" rev-parse HEAD)"
xcrun swift test --package-path "$core"
xcrun swift test --package-path "$tool"
xcrun swift run --package-path "$tool" cg-generator --validate-spec --root "$root"
xcrun swift run --package-path "$tool" cg-generator --generate --root "$root"
first="$(/usr/bin/shasum -a 256 "$output" | /usr/bin/awk '{print $1}')"
xcrun swift run --package-path "$tool" cg-generator --generate --root "$root"
second="$(/usr/bin/shasum -a 256 "$output" | /usr/bin/awk '{print $1}')"
[[ "$first" == "$second" ]] || { echo "CG_M0 nondeterministic generation" >&2; exit 1; }
size="$(/usr/bin/wc -c < "$output" | /usr/bin/tr -d '[:space:]')"
[[ "$size" -gt 0 && "$size" -le 16384 ]] || { echo "CG_M0 generated output size invalid" >&2; exit 1; }

echo "CG_M0 deterministic SHA256=$second BYTES=$size"
/usr/bin/shasum -a 256 "$root/CHEESEGUARDIANS_V1_SPEC.md"
echo "CG_M0_GENERATED_BEGIN GeneratedContentManifest.swift"
/usr/bin/base64 -i "$output"
echo "CG_M0_GENERATED_END"
