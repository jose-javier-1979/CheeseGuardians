#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
echo "CG_CLOUD_BEGIN"
for path in CheeseGuardians/CloudGeneratedRule.swift CheeseGuardiansTests/CloudGeneratedUnitTests.swift CheeseGuardiansUITests/CloudGeneratedUITests.swift; do
  if /usr/bin/git ls-files --error-unmatch "$path" >/dev/null 2>&1; then
    echo "CG_PREEXISTING_FILE $path"; exit 1
  fi
done
/usr/bin/xcrun swift "$root/ci_scripts/Generate.swift" "$root"
for path in CheeseGuardians/CloudGeneratedRule.swift CheeseGuardiansTests/CloudGeneratedUnitTests.swift CheeseGuardiansUITests/CloudGeneratedUITests.swift; do
  test -s "$path"
  printf 'CG_EXPORT %s ' "$path"
  /usr/bin/base64 < "$path" | /usr/bin/tr -d '\n'
  printf '\n'
  /usr/bin/shasum -a 256 "$path"
done
