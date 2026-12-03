#!/usr/bin/env bash
# Enforces startup/APK performance budgets from tool/performance_budgets.json.
#
# Checks (all best-effort, hard-fail only when a measured artifact is over budget):
#   1. Every budget key the job reads exists and has the expected type, including
#      the device_cold_start_ms_max / device_tab_switch_ms_max /
#      device_performance_samples keys read by e2e/tests/performance.e2e.ts.
#   2. The host-side startup constant in the shared critical-path harness
#      (test/support/critical_path_harness.dart) matches test_host_startup_s,
#      and both entrypoints still delegate to that harness.
#   3. Every APK under build/app/outputs/flutter-apk/ is under the matching
#      budget (debug -> apk_debug_mb_max, profile/release -> apk_profile_mb_max).
#   4. Writes a markdown report to stdout (CI redirects it to $GITHUB_STEP_SUMMARY).
#
# The device budgets themselves are measured and asserted by
# e2e/tests/performance.e2e.ts on an Android emulator during the nightly e2e run;
# e2e/unit/performance.test.ts covers its parser/evaluation without a device.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUDGETS="$ROOT/tool/performance_budgets.json"

fail=0
say() { printf '%s\n' "$*"; }

if [[ ! -f "$BUDGETS" ]]; then
  say "::error::Budgets file not found: tool/performance_budgets.json"
  exit 1
fi

# Validate the file before reading any key: a renamed or non-numeric budget must
# fail here with a clear message, not as a Python traceback from a lookup below.
python3 - "$BUDGETS" <<'PY'
import json
import sys

path = sys.argv[1]
try:
    with open(path, encoding="utf-8") as handle:
        budgets = json.load(handle)
except (OSError, json.JSONDecodeError) as error:
    sys.exit(f"::error::{path} is not valid JSON: {error}")

if not isinstance(budgets, dict):
    sys.exit(f"::error::{path} must contain a JSON object")

def positive_number(key):
    value = budgets.get(key)
    if isinstance(value, bool) or not isinstance(value, (int, float)) or value <= 0:
        sys.exit(f"::error::{key} must be a positive number in {path}")
    return value

for key in (
    "test_host_startup_s",
    "apk_debug_mb_max",
    "apk_profile_mb_max",
    "device_cold_start_ms_max",
    "device_tab_switch_ms_max",
):
    positive_number(key)

samples = budgets.get("device_performance_samples")
if isinstance(samples, bool) or not isinstance(samples, int) or samples <= 0:
    sys.exit(f"::error::device_performance_samples must be a positive integer in {path}")
PY

host_budget=$(python3 -c "import json;print(json.load(open('$BUDGETS'))['test_host_startup_s'])")
debug_max=$(python3 -c "import json;print(json.load(open('$BUDGETS'))['apk_debug_mb_max'])")
profile_max=$(python3 -c "import json;print(json.load(open('$BUDGETS'))['apk_profile_mb_max'])")
device_cold_max=$(python3 -c "import json;print(json.load(open('$BUDGETS'))['device_cold_start_ms_max'])")
device_tab_max=$(python3 -c "import json;print(json.load(open('$BUDGETS'))['device_tab_switch_ms_max'])")
device_samples=$(python3 -c "import json;print(json.load(open('$BUDGETS'))['device_performance_samples'])")

say "## Performance budgets"
say ""
say "| Budget | Value |"
say "| --- | --- |"
say "| Host startup (integration asserts) | ${host_budget}s |"
say "| APK debug max | ${debug_max} MB |"
say "| APK profile/release max | ${profile_max} MB |"
say "| Device cold start, median (\`e2e/tests/performance.e2e.ts\`) | ${device_cold_max} ms |"
say "| Device tab switch, median (\`e2e/tests/performance.e2e.ts\`) | ${device_tab_max} ms |"
say "| Device benchmark samples per metric | ${device_samples} |"
say ""

# 1. Startup constant sync (the shared harness owns the constant; both
#    entrypoints must delegate to it so there is a single source of truth).
harness=test/support/critical_path_harness.dart
if grep -q "startupBudget = Duration(seconds: $host_budget)" "$ROOT/$harness"; then
  say "- ✅ \`$harness\` startupBudget matches ${host_budget}s"
else
  say "::error::\`$harness\` startupBudget drifts from budgets file (${host_budget}s)"
  fail=1
fi
for f in test/integration/critical_path_test.dart integration_test/critical_path_test.dart; do
  if [[ -f "$ROOT/$f" ]] && grep -q "critical_path_harness.dart" "$ROOT/$f"; then
    say "- ✅ \`$f\` delegates to the shared harness"
  else
    say "::error::Missing critical-path entrypoint or shared harness import: $f"
    fail=1
  fi
done
say ""

# 2. APK sizes.
shopt -s nullglob
apks=( "$ROOT"/build/app/outputs/flutter-apk/*.apk )
if [[ ${#apks[@]} -eq 0 ]]; then
  say "_No APK built in this job; size check skipped (build jobs report it)._"
else
  say "| APK | Size | Budget | Status |"
  say "| --- | --- | --- | --- |"
  for apk in "${apks[@]}"; do
    name=$(basename "$apk")
    bytes=$(stat -c%s "$apk")
    mb=$(python3 -c 'import sys; print(f"{int(sys.argv[1]) / 1024 / 1024:.1f}")' "$bytes")
    if [[ "$name" == *debug* ]]; then max="$debug_max"; else max="$profile_max"; fi
    over=$(python3 -c 'import sys; print("yes" if int(sys.argv[1]) > float(sys.argv[2]) * 1024 * 1024 else "no")' "$bytes" "$max")
    if [[ "$over" == "yes" ]]; then
      say "| \`$name\` | ${mb} MB | ${max} MB | ❌ OVER |"
      say "::error::APK over budget: $name is ${mb} MB (max ${max} MB)"
      fail=1
    else
      say "| \`$name\` | ${mb} MB | ${max} MB | ✅ |"
    fi
  done
fi

exit "$fail"
