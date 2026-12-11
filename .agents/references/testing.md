# Testing

Runner: `fvm flutter test` (root shell) or `melos test` (all packages).
Targeted: `melos test:people` (or `cd packages/house_mira_people &&
flutter test`). Coverage: per-package `flutter test --coverage`
(writes `packages/*/coverage/lcov.info` plus root `coverage/lcov.info`).

## Coverage gate (CI-enforced)

`.github/workflows/ci.yml` requires **100% line coverage per file** for
every file under `packages/*/lib/**/domain/` or
`packages/*/lib/**/application/`.
Any new use case, entity branch, or service line must come with a test
in the owning package's `test/`.

## Screenshot gate (CI-enforced)

Any file that can move pixels must come with screenshot evidence in the same
pull request. The gate covers production Dart under
`packages/*/lib/presentation/` (except `cubit/`), `packages/*/lib/theme/`,
`packages/*/lib/widgets/`, the app shell's UI directories, plus
`assets/fonts/` and `assets/images/`. Editing any of those requires at least
one of:

- a changed or added screenshot test (`@Tags(['screenshot'])` or
  `matchesGoldenFile(...)`), or
- a changed or added baseline PNG under `test/goldens/`.

A **new** widget/view/screen/page additionally needs its own screenshot test
that imports the file or names the widget class. Regenerating an unrelated
golden is not enough, and a changed PNG that no screenshot test passes to
`matchesGoldenFile` is rejected as an orphan baseline. A changed test that
calls `matchesGoldenFile` but is not tagged `screenshot` also fails, because
the dedicated CI job would skip it.

```bash
# Locally: compares origin/main (or main) with the working tree, including
# untracked files.
python3 tool/check_screenshot_coverage.py

# Explicit base, useful in a long-lived branch.
python3 tool/check_screenshot_coverage.py --base origin/main
```

CI runs the same script in the `screenshot-guard` job against the pull request
base SHA (`SCREENSHOT_GATE_BASE`). The gate is a guard rail, not a substitute
for judgement: update the screenshot test that actually renders the changed
widget, and inspect the PNG diff.

## Patterns

- **Cubit tests** (`bloc_test`): assert emitted state sequences.
  Fake services by subclassing (e.g. `_FakeAuthService extends AuthService`
  with `stubUser`/`signInError` fields), not mocktail, when the class is
  mockable-by-subclass.
- **Mocktail** (`Mock`, `when`, `verify`): for Supabase clients and
  platform plugins. Named args need `any(named: 'value')` /
  `captureAny(named: ...)`.
- **Widget tests**: pump with `AppLocalizations.localizationsDelegates`
  + `supportedLocales`; find text/icons; tap buttons; assert fake recorded
  the call. Narrow-screen overflow checks: set
  `tester.view.physicalSize` (and reset in tearDown) before pumping.
- Widget tests that need app-shell assets (`assets/images/…`) or goldens
  (`test/goldens/`) stay in the root suite (`test/`); packages own only
  asset-free unit/cubit tests. The app shell owns all image assets.
- Throw only `Exception`/`Error` instances in fakes (`only_throw_errors`).
- Async test setup: `await` everything; `unawaited()` only for
  intentionally fire-and-forget calls (`import 'dart:async'`).

## Golden tests (reference platform)

Goldens under `test/goldens/` are pixel comparisons. Rendering depends on the
Flutter engine, the host platform and the fonts loaded into the test, so the
project has a single reference platform: **Linux** with the Flutter version
pinned in `.fvmrc` (GitHub Actions `ubuntu-latest`). A golden that passes in
CI and fails on macOS or Windows is host drift, not a regression.

### Screenshot suites

Screenshot (`golden`) tests are tagged `screenshot` in `dart_test.yaml`. The
tag has three suites: `test/core/widgets/sand` (design-system widgets),
`test/theme` (theme showcase) and `test/widgets` (feature widgets with fixed
data). Run them through the shared entrypoint:

```bash
bash tool/run_screenshot_tests.sh            # verify baselines
bash tool/run_screenshot_tests.sh --update   # regenerate baselines
```

CI runs the verify form in the dedicated `screenshot-tests` job. On a
mismatch, `tool/screenshot_failure_report.py` turns the Flutter JSON reporter
stream and the `failures/` diff images into a Markdown table in the job's step
summary, `::error` annotations on the failing test file, and the
`screenshot-failures` artifact (master/test/isolated diff PNGs, retained for
7 days). The job still fails after publishing the report, so the pull request
shows exactly which widget drifted instead of only a red check. The regular
`flutter test --coverage` run still executes the same tests for the workspace
suite, so a new baseline must also pass the full run.

### Deterministic fonts

`test/flutter_test_config.dart` loads every family from the app's
`FontManifest.json` (Figtree, Outfit and Material Icons) before the root
suite runs. A test that requests a bundled family therefore uses the exact
TTF bytes committed to the repository, and icons never depend on a host font.
`flutter test` also pins unstyled text to the engine's Ahem test font and
`defaultTargetPlatform` to Android, leaving the engine version as the only
remaining input — keep it in sync with `.fvmrc`.

Do not load fonts from a URL, `google_fonts`, or a system path in tests; that
is what makes goldens differ between a developer machine and CI.

### Updating a reference image

1. Use the reference platform (Linux devcontainer or CI runner) and the
   Flutter version from `.fvmrc`. Never regenerate with a bare `flutter` from
   another SDK or on macOS/Windows.
2. Regenerate only the screenshot suites:
   `bash tool/run_screenshot_tests.sh --update`.
3. Inspect every changed PNG. A golden change must be explained by the code
   change in the same pull request; a diff caused only by a host/engine
   difference is not a reason to update the baseline.
4. Commit the updated PNGs with that code.
5. Run `fvm flutter test` (not only the golden files) to confirm no other
   test depended on the old pixels.

On a mismatch Flutter writes `*_testImage.png`, `*_masterImage.png`,
`*_isolatedDiff.png` and `*_maskedDiff.png` into a `failures/` directory next
to the test. `**/failures/` is gitignored and CI rejects tracked artifacts;
delete the directory and never commit it.

## What to test

- New cubit method → state-sequence tests incl. cancel + failure paths.
- New use case/entity branch → unit test (coverage gate).
- New button/callback wiring → widget test tapping it.
- New or restyled widget → screenshot test under `test/widgets/` (fixed data,
  production light theme) plus a functional assertion where behavior matters.
  Add the baseline PNG with the code in the same pull request; the
  `screenshot-guard` job rejects a UI change without it. A new widget needs a
  test that renders it, not only a regenerated unrelated PNG.
- Bug fix → regression test reproducing it first.
