#!/bin/bash
# Enforce the >=90% line-coverage gate over the PokebarCore library
# target. Executable glue (main.swift, AppDelegate) is untestable app wiring
# and intentionally outside the measurement.
set -euo pipefail
cd "$(dirname "$0")/.."

swift test --enable-code-coverage >/dev/null
bin="$(swift build --show-bin-path)"
report="$(
  xcrun llvm-cov report \
    "$bin/PokebarCoreTests.xctest/Contents/MacOS/PokebarCoreTests" \
    -instr-profile "$bin/codecov/default.profdata"
)"
echo "$report"

echo "$report" | python3 -c '
import sys
total = covered = 0
for line in sys.stdin:
    if "PokebarCore/" not in line or ".swift" not in line:
        continue
    parts = line.split()
    for i, p in enumerate(parts):
        if p.endswith("%"):
            lines = int(parts[i - 2])
            missed = int(parts[i - 1])
            total += lines
            covered += lines - missed
            break
if total == 0:
    sys.exit("no core coverage rows found")
pct = covered / total * 100
print(f"core library line coverage: {pct:.2f}% ({covered}/{total})")
sys.exit(0 if pct >= 90.0 else 1)
'
