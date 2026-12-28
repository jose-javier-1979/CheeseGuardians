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

# M1: real content, not a count-only manifest. Generate twice and verify exact bytes.
m1="$root/CheeseGuardians/Generated/GeneratedGameIndex.swift"
xcrun swift run --package-path "$tool" cg-generator --generate-m1 --root "$root"
a="$(/usr/bin/shasum -a 256 "$m1" | /usr/bin/awk '{print $1}')"
xcrun swift run --package-path "$tool" cg-generator --generate-m1 --root "$root"
b="$(/usr/bin/shasum -a 256 "$m1" | /usr/bin/awk '{print $1}')"
[[ "$a" == "$b" ]] || { echo "CG_M1 nondeterministic generation" >&2; exit 1; }
n="$(/usr/bin/wc -c < "$m1" | /usr/bin/tr -d '[:space:]')"
[[ "$n" -gt 0 && "$n" -le 16384 ]] || { echo "CG_M1 output size invalid" >&2; exit 1; }
echo "CG_M1 deterministic SHA256=$b BYTES=$n"
echo "CG_M1_GENERATED_BEGIN GeneratedGameIndex.swift"
/usr/bin/base64 -i "$m1"
echo "CG_M1_GENERATED_END"
