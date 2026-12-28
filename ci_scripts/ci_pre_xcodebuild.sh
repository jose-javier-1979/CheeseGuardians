#!/bin/bash
set -euo pipefail
root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$root"
test -s CheeseGuardians/CloudGeneratedRule.swift
test -s CheeseGuardiansTests/CloudGeneratedUnitTests.swift
test -s CheeseGuardiansUITests/CloudGeneratedUITests.swift
echo "CG_GENERATED_FILES_READY"
