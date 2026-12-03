#!/usr/bin/env bash
# Restricts BuildFlags.e2eMode to two seams:
#   1. animation/transition timing, and
#   2. deterministic native input in the reminder editor (date/time pickers
#      and the notification permission prompt).
#
# The flag exists so the device suite can drop forever-repeating hero
# animations, skip the 400 ms onboarding page transition, and avoid blocking on
# platform pickers/permission dialogs that a device runner cannot control. It
# must never gate persistence, routing, validation, auth or any other shipped
# behavior: the suite is supposed to exercise the production path. This check
# fails when a reference appears outside the allowlist below, when an
# allowlisted reference stops looking like its permitted shape, or when the
# allowlisted file gains/loses a reference without this list being updated.
#
# Usage: bash tool/check_e2e_mode_usage.sh
#        E2E_MODE_CHECK_ROOT=/tmp/fixture bash tool/check_e2e_mode_usage.sh
set -euo pipefail

ROOT="${E2E_MODE_CHECK_ROOT:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
FLAG_FILE="packages/house_mira_core/lib/config/build_flags.dart"
REF='BuildFlags[[:space:]]*\.[[:space:]]*e2eMode'
fail=0

say() { printf '%s\n' "$*"; }
fail_msg() {
  echo "::error::$*"
  fail=1
}

# Production Dart files: the app shell and every feature package's lib/.
# Tests are intentionally out of scope: they may need to observe the flag
# without shipping a behavior fork.
prod_dart_files() {
  find "$ROOT/lib" "$ROOT"/packages/*/lib \
    -name '*.dart' -type f -print0 2>/dev/null
}

# Counts non-comment references to the flag in a file.
count_refs() {
  { grep -nE "$REF" "$1" 2>/dev/null || true; } |
    { grep -vE '^[0-9]+:[[:space:]]*//' || true; } |
    wc -l |
    tr -d ' '
}

# One allowlist entry per file, with the exact number of expected references.
# Update this list only for a new animation/transition timing use or a new
# deterministic native-input bypass; a reference that can change persistence,
# routing, validation or auth does not qualify.
check_count() {
  local rel="$1"
  local expected="$2"
  local actual
  if [[ ! -f "$ROOT/$rel" ]]; then
    fail_msg "Missing allowlisted e2eMode file: $rel"
    return
  fi
  actual="$(count_refs "$ROOT/$rel")"
  if [[ "$actual" -ne "$expected" ]]; then
    fail_msg "$rel: expected $expected e2eMode branch(es), found $actual. Add/remove it in tool/check_e2e_mode_usage.sh only when the use is animation/transition timing or deterministic native input."
  fi
}

# The single definition seam.
if [[ ! -f "$ROOT/$FLAG_FILE" ]]; then
  fail_msg "Missing flag definition: $FLAG_FILE"
elif ! grep -q "static const e2eMode = bool.fromEnvironment('E2E_MODE');" "$ROOT/$FLAG_FILE"; then
  fail_msg "$FLAG_FILE must define: static const e2eMode = bool.fromEnvironment('E2E_MODE');"
fi

# A raw environment read is the same behavior fork with the allowlist bypassed.
while IFS= read -r -d '' file; do
  rel="${file#"$ROOT"/}"
  [[ "$rel" == "$FLAG_FILE" ]] && continue
  while IFS=: read -r line_no content; do
    # Ignore comment-only lines (doc comments included).
    [[ "$content" =~ ^[[:space:]]*// ]] && continue
    code="${content%%//*}"
    [[ "$code" =~ fromEnvironment\([\'\"]E2E_MODE[\'\"]\) ]] || continue
    fail_msg "$rel:$line_no: read E2E_MODE through BuildFlags.e2eMode only (raw bool.fromEnvironment bypasses the animation allowlist)."
  done < <(grep -nE "fromEnvironment\(['\"]E2E_MODE['\"]\)" "$file" 2>/dev/null || true)
done < <(prod_dart_files)

# Every BuildFlags.e2eMode reference must match one of the allowed shapes.
while IFS= read -r -d '' file; do
  rel="${file#"$ROOT"/}"
  while IFS=: read -r line_no content; do
    # Ignore comment-only lines (doc comments included).
    [[ "$content" =~ ^[[:space:]]*// ]] && continue
    code="${content%%//*}"
    code="${code%"${code##*[![:space:]]}"}" # trim trailing whitespace
    next="$(sed -n "$((line_no + 1))p" "$file")"
    next="${next%%//*}"
    next="${next%"${next##*[![:space:]]}"}"

    case "$rel" in
      packages/house_mira_onboarding/lib/presentation/views/onboarding_view.dart)
        if [[ ! "$code" =~ ^[[:space:]]*if\ \(BuildFlags\.e2eMode\)\ \{$ ]]; then
          fail_msg "$rel:$line_no: e2eMode may only guard the onboarding page transition (found: $code)."
          continue
        fi
        if [[ ! "$next" =~ ^[[:space:]]*_pageController\.jumpToPage\( ]]; then
          fail_msg "$rel:$line_no: the e2eMode branch must be a jumpToPage call, not a behavior fork (found: $next)."
        fi
        ;;
      packages/house_mira_onboarding/lib/presentation/views/onboarding_hero_widget.dart | \
        packages/house_mira_account/lib/presentation/views/account_no_account_header_widget.dart)
        if [[ ! "$code" =~ ^[[:space:]]*if\ \(!BuildFlags\.e2eMode\)\ \{$ ]]; then
          fail_msg "$rel:$line_no: e2eMode may only skip the hero AnimationController (found: $code)."
          continue
        fi
        if [[ ! "$next" =~ ^[[:space:]]*_controller\ =\ AnimationController\( ]]; then
          fail_msg "$rel:$line_no: the e2eMode branch must create the hero AnimationController, not gate another behavior (found: $next)."
        fi
        ;;
      packages/house_mira_reminders/lib/presentation/screens/create_reminder_screen.dart)
        # Deterministic date/time input: tapping a field must apply a relative
        # value with setState instead of opening the platform picker.
        if [[ ! "$code" =~ ^[[:space:]]*if\ \(BuildFlags\.e2eMode\)\ \{$ ]]; then
          fail_msg "$rel:$line_no: e2eMode may only bypass the native date/time pickers (found: $code)."
          continue
        fi
        if [[ ! "$next" =~ ^[[:space:]]*setState\( ]]; then
          fail_msg "$rel:$line_no: the e2eMode branch must apply a deterministic value with setState (found: $next)."
        fi
        ;;
      packages/house_mira_account/lib/application/notification_permission_service.dart)
        # Deterministic permission prompt bypass: claim granted without asking
        # the OS. The permission itself is pre-granted by e2e.config.ts.
        if [[ ! "$code" =~ ^[[:space:]]*if\ \(BuildFlags\.e2eMode\)\ \{$ ]]; then
          fail_msg "$rel:$line_no: e2eMode may only skip the notification permission prompt (found: $code)."
          continue
        fi
        if [[ ! "$next" =~ ^[[:space:]]*return\ NotificationPermissionResult\.granted\; ]]; then
          fail_msg "$rel:$line_no: the e2eMode branch must return granted, not change permission state (found: $next)."
        fi
        ;;
      *)
        fail_msg "$rel:$line_no: BuildFlags.e2eMode is outside the animation/transition allowlist. Never gate persistence, routing, validation or auth on it."
        ;;
    esac
  done < <(grep -nE "$REF" "$file" 2>/dev/null | grep -vE '^[0-9]+:[[:space:]]*//' || true)
done < <(prod_dart_files)

# Keep the allowlist honest when a branch is added or removed.
check_count "packages/house_mira_onboarding/lib/presentation/views/onboarding_view.dart" 2
check_count "packages/house_mira_onboarding/lib/presentation/views/onboarding_hero_widget.dart" 2
check_count "packages/house_mira_account/lib/presentation/views/account_no_account_header_widget.dart" 1
check_count "packages/house_mira_reminders/lib/presentation/screens/create_reminder_screen.dart" 2
check_count "packages/house_mira_account/lib/application/notification_permission_service.dart" 1

if [[ "$fail" -ne 0 ]]; then
  exit 1
fi
say "E2E_MODE references are limited to animation/transition timing and deterministic native input."
