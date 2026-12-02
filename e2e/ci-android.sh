#!/usr/bin/env bash
#
# Android device e2e, as run by .github/workflows/e2e-daily.yml and by anyone
# reproducing a red nightly locally.
#
# Why a script instead of an inline `script:` block: the emulator action runs
# every *line* of its `script:` input in its own `/usr/bin/sh -c`. A `cd e2e` on
# one line therefore does not apply to the next one, so the 2026-11-12..15
# nightlies ran `e2e doctor` at the repo root, found no config, and died with
# CONFIG_NOT_FOUND (exit 2) before a single test executed. One
# `bash e2e/ci-android.sh` line keeps one shell, one cwd, and one fail-fast path.
#
# Two workers need two devices. The emulator action boots the first one; this
# script creates and boots a second AVD on port 5556, installs the same APK on
# both, and exports E2E_DEVICES so e2e.config.ts gives each worker its own
# device. The second emulator is stopped on exit.
#
# Fail fast: every pre-condition below is checked in seconds and reports a
# `::error::` annotation instead of an opaque exit code deep inside a run.
#
# Usage (from the repo root, with the emulator booted and the APK built):
#   bash e2e/ci-android.sh                 # two workers, boots a second emulator
#   E2E_WORKERS=1 bash e2e/ci-android.sh   # one worker on the booted device
#
# Set E2E_CHANGED_SINCE=origin/main to run the filtered subset, E2E_WORKERS=1 to keep
# a single device, and E2E_SECONDARY_* to override the second emulator's defaults.
# Optional test-file arguments narrow the run to those paths.
set -euo pipefail

# Locate the repo from this file, so the script does not depend on the caller's
# cwd (which is exactly the bug this script exists to avoid).
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd "$script_dir/.." && pwd)"
apk="$repo_root/build/app/outputs/flutter-apk/app-release.apk"
config="$script_dir/e2e.config.ts"
# The CLI installed by `npm ci` from e2e/package-lock.json. Never `npx e2e`:
# with no local install npx silently downloads the latest release, so a broken
# install turns into an unreviewed CLI upgrade instead of a failure.
cli="$script_dir/node_modules/.bin/e2e"

die() {
  echo "::error::$*" >&2
  exit 1
}

# --- Worker configuration -----------------------------------------------------
E2E_WORKERS="${E2E_WORKERS:-2}"
case "$E2E_WORKERS" in
  '' | *[!0-9]*) die "E2E_WORKERS must be a positive integer (got '$E2E_WORKERS')." ;;
esac
[ "$E2E_WORKERS" -ge 1 ] || die "E2E_WORKERS must be at least 1 (got '$E2E_WORKERS')."

secondary_serial=""
secondary_pid=""
secondary_log=""

cleanup_secondary() {
  if [ -n "$secondary_pid" ]; then
    echo "== stopping secondary emulator $secondary_serial"
    adb -s "$secondary_serial" emu kill >/dev/null 2>&1 || true
    kill "$secondary_pid" >/dev/null 2>&1 || true
    wait "$secondary_pid" 2>/dev/null || true
    secondary_pid=""
  fi
}
trap cleanup_secondary EXIT

boot_secondary_emulator() {
  local sdk_root emulator_bin avdmanager_bin system_image avd_name
  local port deadline setting

  sdk_root="${ANDROID_SDK_ROOT:-${ANDROID_HOME:-}}"
  [ -n "$sdk_root" ] ||
    die "ANDROID_SDK_ROOT/ANDROID_HOME is not set; cannot boot the second emulator."
  emulator_bin="$sdk_root/emulator/emulator"
  [ -x "$emulator_bin" ] ||
    die "Android emulator binary missing at $emulator_bin."

  avdmanager_bin="$(command -v avdmanager || true)"
  if [ -z "$avdmanager_bin" ]; then
    avdmanager_bin="$(
      find "$sdk_root/cmdline-tools" -maxdepth 3 -type f -name avdmanager \
        2>/dev/null | head -n 1 || true
    )"
  fi
  [ -x "$avdmanager_bin" ] ||
    die "avdmanager is missing; install Android command-line tools on the runner."

  port="${E2E_SECONDARY_PORT:-5556}"
  secondary_serial="emulator-$port"
  system_image="${E2E_SECONDARY_SYSTEM_IMAGE:-system-images;android-35;google_apis;x86_64}"
  avd_name="${E2E_SECONDARY_AVD:-e2e-worker-2}"

  # The emulator action has already installed this system image for its own
  # AVD. --force makes a retried job replace a half-created AVD instead of
  # failing on the name.
  echo "== creating secondary AVD $avd_name ($system_image)"
  if ! echo no | "$avdmanager_bin" create avd --force --name "$avd_name" \
    --package "$system_image" >/dev/null; then
    die "could not create secondary AVD $avd_name from $system_image."
  fi

  secondary_log="${TMPDIR:-/tmp}/e2e-emulator-2.log"
  echo "== booting secondary emulator $secondary_serial (log: $secondary_log)"
  "$emulator_bin" -avd "$avd_name" -port "$port" \
    -no-window -no-audio -no-boot-anim -no-snapshot \
    -gpu swiftshader_indirect -wipe-data >"$secondary_log" 2>&1 &
  secondary_pid=$!

  timeout 120 adb -s "$secondary_serial" wait-for-device ||
    die "secondary emulator $secondary_serial did not attach within 120s."

  deadline=$((SECONDS + ${E2E_SECONDARY_BOOT_TIMEOUT:-300}))
  while [ "$(adb -s "$secondary_serial" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" != "1" ]; do
    if ! kill -0 "$secondary_pid" 2>/dev/null; then
      echo "--- secondary emulator log ---" >&2
      tail -n 50 "$secondary_log" >&2 || true
      die "secondary emulator exited before boot completed."
    fi
    if [ "$SECONDS" -ge "$deadline" ]; then
      echo "--- secondary emulator log ---" >&2
      tail -n 50 "$secondary_log" >&2 || true
      die "secondary emulator did not finish booting before the timeout."
    fi
    sleep 2
  done

  # The action's disable-animations covers its own AVD only. A 150 ms settle
  # window cannot see a transition still running on the second device.
  for setting in window_animation_scale transition_animation_scale animator_duration_scale; do
    adb -s "$secondary_serial" shell settings put global "$setting" 0 >/dev/null 2>&1 || true
  done
  echo "== secondary emulator $secondary_serial is booted"
}

# --- Pre-conditions -----------------------------------------------------------
[ -x "$cli" ] || die "e2e CLI missing at $cli - run 'npm ci' in e2e/ first."
[ -f "$config" ] || die "e2e.config.ts missing from $script_dir."
[ -f "$apk" ] || die "APK missing at $apk - build it with 'flutter build apk --release ...' first (add --dart-define=E2E_MODE=true only for the animation-free nightly)."
command -v adb >/dev/null 2>&1 || die "adb is not on PATH."

# The action boots the primary emulator; resolve it explicitly because every
# adb command below names a serial: once the second device is up, a bare
# `adb shell` fails with "more than one device/emulator".
primary_serial="${E2E_PRIMARY_DEVICE:-}"
if [ -z "$primary_serial" ]; then
  primary_serial="$(
    adb devices | awk 'NR > 1 && $2 == "device" { print $1; exit }'
  )"
fi
[ -n "$primary_serial" ] ||
  die "no booted Android device found; wait for the emulator action's device."

adb -s "$primary_serial" wait-for-device
boot_completed="$(adb -s "$primary_serial" shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')"
[ "$boot_completed" = "1" ] ||
  die "device $primary_serial is not booted (sys.boot_completed='$boot_completed')."

if [ "$E2E_WORKERS" -ge 2 ]; then
  secondary_serial="${E2E_SECONDARY_DEVICE:-emulator-${E2E_SECONDARY_PORT:-5556}}"
  if adb devices | awk -v serial="$secondary_serial" \
    'NR > 1 && $1 == serial && $2 == "device" { found = 1 } END { exit !found }'; then
    echo "== secondary device $secondary_serial is already connected"
  else
    boot_secondary_emulator
  fi
else
  echo "== single-worker run: skipping the second emulator"
fi

cd "$script_dir"

# --- Discovery ---------------------------------------------------------------
# Loading the suite proves the config resolves from this directory, the
# TypeScript compiles and the tests are discovered - all before the run spends
# the device's time on them. The whole suite is listed even when the caller
# narrows the run: discovery is a config/typecheck guard, not the selection.
echo "== e2e test discovery"
discovery="$("$cli" list --target android)"
printf '%s\n' "$discovery"
discovered="$(printf '%s\n' "$discovery" | grep -c '\[android\]' || true)"
[ "$discovered" -gt 0 ] || die "no android tests discovered - check e2e.config.ts targets and tests/*.e2e.ts."
echo "discovered $discovered android test(s)"

# --- Device pool --------------------------------------------------------------
# Take the primary first, then any other booted device, so the selected pool is
# stable across reruns. E2E_DEVICES is what e2e.config.ts hands to the mobile
# engine as its pool: worker slot n drives the nth entry.
mapfile -t booted < <(adb devices | awk 'NR > 1 && $2 == "device" { print $1 }')
[ "${#booted[@]}" -ge "$E2E_WORKERS" ] ||
  die "requested $E2E_WORKERS worker(s) but only ${#booted[@]} booted device(s) found."

ordered=("$primary_serial")
for serial in "${booted[@]}"; do
  if [ "$serial" != "$primary_serial" ]; then
    ordered+=("$serial")
  fi
done
selected=("${ordered[@]:0:$E2E_WORKERS}")
E2E_DEVICES="$(IFS=,; echo "${selected[*]}")"
export E2E_DEVICES
echo "== $E2E_WORKERS worker(s) on $E2E_DEVICES"

# --- Install -----------------------------------------------------------------
# Installed here rather than via config `app.appPath` so the artifact under test
# is the one this job built. `doctor` then verifies the bundle id is present on
# each device in the pool.
for serial in "${selected[@]}"; do
  echo "== install $apk on $serial"
  adb -s "$serial" install -r "$apk"
done

# --- Environment check -------------------------------------------------------
# Validates the node runtime, the config, the mobile engine and the installed
# app on every device the target names. A failure here is an environment
# problem, not a product regression.
# --target is not optional: doctor checks every configured target by default,
# and the iOS target cannot pass on an ubuntu runner (no simulator), which
# would turn a healthy Android run red.
echo "== e2e doctor"
"$cli" doctor --target android

# --- Run ---------------------------------------------------------------------
# junit.xml + report.json + results/ land in .e2e/ for the workflow artifact.
# E2E_CHANGED_SINCE is opt-in (local or one-off runs); the workflow's nightly
# and manual runs do not set it, so they always execute the complete suite.
run_args=(run --target android --workers "$E2E_WORKERS" --reporter list,junit --max-failures 3)
if [ -n "${E2E_CHANGED_SINCE:-}" ]; then
  echo "== e2e run (filtered: --changed-since $E2E_CHANGED_SINCE)"
  run_args+=(--changed-since "$E2E_CHANGED_SINCE")
else
  echo "== e2e run (full suite)"
fi
if [ "$#" -gt 0 ]; then
  echo "selected tests: $*"
  run_args+=("$@")
fi
"$cli" "${run_args[@]}"

# --- Report ------------------------------------------------------------------
# The artifact upload is best effort (a missing bundle must not fail a run whose
# tests passed), so "a green run produced a report" is asserted here instead:
# junit.xml is written by a reporter this script asked for, and without it the
# upload would have nothing to attach to a red or green nightly.
echo "== verify report artifacts"
[ -s "$script_dir/.e2e/junit.xml" ] ||
  die "the e2e run finished but .e2e/junit.xml is missing or empty - check the --reporter flags."
ls -1 "$script_dir/.e2e"
