#!/usr/bin/env bash
# Runs the widget screenshot (golden) suite.
#
# Screenshot tests render real widgets and compare the pixels against the
# baselines committed under `test/goldens/`. They are tagged `screenshot` in
# `dart_test.yaml`, so this script is the single entrypoint used locally and
# by the dedicated CI job in `.github/workflows/ci.yml`.
#
# Usage:
#   bash tool/run_screenshot_tests.sh            # verify against baselines
#   bash tool/run_screenshot_tests.sh --update   # regenerate baselines
#
# Regenerate only on the Linux reference platform with the Flutter version
# from `.fvmrc`; see `.agents/references/testing.md#golden-tests-reference-platform`.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

update=0
for arg in "$@"; do
  case "$arg" in
    --update)
      update=1
      ;;
    -h|--help)
      sed -n '1,20p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
      exit 0
      ;;
    *)
      echo "Unknown argument: $arg" >&2
      exit 2
      ;;
  esac
done

# Prefer the pinned SDK through FVM; CI installs Flutter directly and has no
# FVM, so fall back to the `flutter` on PATH.
flutter_cmd=(flutter)
if command -v fvm >/dev/null 2>&1; then
  flutter_cmd=(fvm flutter)
fi

if [ "$update" -eq 1 ]; then
  if [ "${CI:-}" = "true" ]; then
    echo "Refusing to regenerate screenshot baselines in CI." >&2
    echo "Regenerate locally on the Linux reference platform and commit the PNGs." >&2
    exit 1
  fi
  echo "Regenerating screenshot baselines under test/goldens/..."
  "${flutter_cmd[@]}" test --tags screenshot --update-goldens
else
  echo "Verifying widget screenshots against committed baselines..."
  "${flutter_cmd[@]}" test --tags screenshot
fi
