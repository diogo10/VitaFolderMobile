# HouseMira — Agent Guidelines

Family management app. Flutter 3.47.8 via FVM, Supabase backend,
flutter_bloc Cubits, GetIt DI, go_router. Keep it clean, small, and tested.

References: [architecture](.agents/references/architecture.md) ·
[design system](DESIGN.md) · [cubit](.agents/references/cubit.md) ·
[testing](.agents/references/testing.md) ·
[supabase](.agents/references/supabase.md) · [fonts](.agents/references/fonts.md)

## Commands (always use fvm, never bare flutter or dart)

Quick reference (run from repo root):

- Setup: `fvm flutter pub get`
- Lint command: `fvm flutter analyze`
- Test command: `fvm flutter test`
- Coverage: `fvm flutter test --coverage`

### Setup

```bash
fvm flutter pub get
```

### Lint

Lint command. Must be clean: 0 errors, 0 warnings. Run before pushing:

```bash
fvm flutter analyze
```

### Test

Test command. Full workspace suite, or a selective scope per team:

```bash
fvm flutter test
melos test:people # selective: test:<core|people|reminders|notes|home|account|paywall|onboarding|login>
```

### Coverage

Run before touching business-logic layers:

```bash
melos test # per-package coverage, then:
python3 tool/check_business_logic_coverage.py
```

## Verification

After a change, run in order and expect:

1. `fvm flutter analyze` → `No issues found!`
2. `fvm flutter test` → `All tests passed!`
3. `bash tool/run_screenshot_tests.sh` → `All tests passed!` (widget
   screenshot/golden baselines; CI runs it in the `screenshot-tests` job)
4. `python3 tool/check_screenshot_coverage.py` → `Screenshot gate holds`
   (any UI/layout change must update or add screenshot testing; CI runs it in
   the `screenshot-guard` job)
5. `melos test` (business-logic change only) →
   `python3 tool/check_business_logic_coverage.py` reports 100% per file
   under each package's domain/ and application/ layers.
6. `python3 tool/check_feature_boundaries.py` → `Package boundaries hold`
   (no cross-package data/ imports, core never imports features).
7. `bash tool/check_e2e_mode_usage.sh` → `E2E_MODE references are limited to
   animation/transition timing and deterministic native input.`
8. `python3 tool/check_e2e_page_objects.py` → `E2E locators are encapsulated
   in page objects under e2e/pages/.` (run when touching `e2e/`).
9. `python3 tool/check_design_tokens.py` → `Design tokens hold` (no raw hex,
   no `Colors.*`, no numeric radii/type/font family, even layout gaps).
10. `npx @google/design.md lint DESIGN.md` → `"errors": 0` (run when touching
    `DESIGN.md` or the theme tokens it documents).

CI (`.github/workflows/ci.yml`) runs the same steps with bare flutter/dart
because the runner pre-installs Flutter — locally always use the fvm
commands above, never bare flutter or dart:

```bash
dart analyze --fatal-warnings
flutter analyze --no-fatal-infos --fatal-warnings
flutter test --coverage
bash tool/run_screenshot_tests.sh
python3 tool/check_screenshot_coverage.py
python3 -m unittest tool.test_check_screenshot_coverage -v
python3 -m unittest tool.test_screenshot_failure_report -v
python3 tool/check_layer_boundaries.py
python3 tool/check_feature_boundaries.py
python3 tool/check_business_logic_coverage.py
bash tool/check_e2e_mode_usage.sh
python3 -m unittest tool.test_check_e2e_mode_usage -v
python3 tool/check_e2e_page_objects.py
python3 -m unittest tool.test_check_e2e_page_objects -v
python3 tool/check_design_tokens.py
python3 -m unittest tool.test_check_design_tokens -v
npx --yes @google/design.md lint DESIGN.md
```

The lint set is very_good_analysis with public_member_api_docs off —
fix lints, do not add ignore comments.

## Code rules

- Feature-first packages under packages/house_mira_<feature>/lib/ with
  domain, data, application, and presentation subfolders; shared code in
  `packages/house_mira_core/lib/`; app composition root only in `lib/`
  (main.dart, core/router/*, core/injections/service_locator.dart).
  Concrete examples: `packages/house_mira_reminders/lib/domain`,
  `packages/house_mira_reminders/lib/application`,
  `packages/house_mira_people/lib/data`,
  `packages/house_mira_people/lib/presentation`.
  Each package exposes its public API via its lib/house_mira_<feature>.dart
  file (domain only, e.g. `packages/house_mira_reminders/lib/house_mira_reminders.dart`)
  and its DI graph via its lib/*_service_locator.dart file
  (e.g. `packages/house_mira_reminders/lib/reminder_service_locator.dart`).
  Import rules P1–P6 (`tool/check_feature_boundaries.py`): no
  cross-package data/ imports, core never imports features,
  feature-to-feature via domain/ only.
  Details: [architecture](.agents/references/architecture.md).
- State: one Cubit per concern, sealed states, Loading first then exactly
  one outcome state, services injected, no Supabase imports in cubits.
  Details: [cubit](.agents/references/cubit.md).
- Repositories return Either of Failure or success; entities are immutable
  with copyWith and a from constructor that returns null on bad input.
- Displayed text via AppLocalizations backed by
  `packages/house_mira_core/lib/l10n/app_en.arb`
  (and `packages/house_mira_core/lib/l10n/app_pt.arb`) — never hardcode user-visible strings.
- UI: build every screen, view and widget from the design system — read
  [UI & design system](#ui--design-system) below and `DESIGN.md` first.
- Screenshot rule: any change to a widget, view, screen, page, layout, theme
  token, sand-kit component, font or image asset must update or add a
  screenshot (golden) test and its baseline PNG in the same change. A new
  widget/view/screen needs its own screenshot test, not only a regenerated
  PNG. `tool/check_screenshot_coverage.py` enforces this in CI
  (`screenshot-guard`); see [Screenshot testing](#screenshot-testing-mandatory).
- Naming: suffix View, Widget, Cubit, State, Usecase, Entity, Repository,
  Service, ServiceLocator; files are snake_case.
- Async: await inside async functions; sync callbacks either become async
  with await or use unawaited for fire-and-forget. Catch with on Object
  catch (never a bare catch, never narrow silently).
- Fonts ship in the bundle (never reintroduce a runtime font fetch) and Android
  notification icons use bare drawable names.
  See [fonts](.agents/references/fonts.md).

## UI & design system

[`DESIGN.md`](DESIGN.md) is the design system: colors, typography, spacing,
radii, elevation, motion, voice and component tokens, each tied to the Dart
symbol that implements it. **Read it before building or restyling any widget,
view or screen** — including empty, loading and error states — and follow it
instead of inventing a look.

- Tokens come from code: `SandPalette` and `AppConstants`
  (`packages/house_mira_core/lib/theme/`) plus the sand widget kit
  (`packages/house_mira_core/lib/widgets/sand/`). Reach for those before
  writing a literal hex, radius or font size. `DESIGN.md` mirrors the code: if
  they disagree, the code wins and the doc gets fixed in the same change.
- Compose from the kit: `SandHeader`, `SandPrimaryButton`, `SandLabeledField` /
  `sandInputDecoration()`, `SandSocialButton`, `SandTappable`, keeping the
  `SandSemantics` identifiers the e2e suite depends on.
- Don't use Material defaults on a sand surface (Material `Card`,
  `colorScheme.primary`, `Colors.black54`), don't add a font family, and don't
  add a second primary button style — see DESIGN.md "Do's and Don'ts".
- Reminder types and note tints already have ramps; reuse the same ramp rather
  than picking a new shade.
- New UI copy ships in both `app_en.arb` and `app_pt.arb`, and the Portuguese
  string must still fit at 320dp.
- When a screen needs something the system lacks, extend `DESIGN.md` and the
  tokens/kit together — never a one-off literal.
- Editing `DESIGN.md`: `npx @google/design.md lint DESIGN.md` must report
  **0 errors**; a new warning outside the documented baseline means drift.

## Error handling — never fake data

- Never fall back to defaults on parse/validation failure: return null.
  No silent current-time fallback, empty-string fallback, or placeholders.
  Explicit failure beats wrong data.

## Environments & secrets

- No backend credentials in `lib/` or any package lib/ directory (e.g. `packages/house_mira_core/lib/`): Supabase URL/key arrive via
  dart-define flags (APP_FLAVOR, SUPABASE_URL, SUPABASE_PUBLISHABLE_KEY)
  through AppConfig.fromEnvironment in `packages/house_mira_core/lib/config/app_config.dart`.
  Startup throws StateError on missing/invalid values — never add fallbacks.
- Local: copy an example file from `env/` (e.g.
  `env/dev.example.json`) to a sibling env JSON file, fill in, then run:

```bash
fvm flutter run --dart-define-from-file=env/dev.json
```

  Real env JSON files are gitignored and CI rejects them if committed.
- Firebase: one project today; firebaseOptionsFor in
  `packages/house_mira_core/lib/config/firebase_options_provider.dart` is the per-flavor seam
  (provisioning steps in README "Environments & secrets").
- CI check-no-hardcoded-secrets (`tool/check_no_hardcoded_secrets.sh`)
  fails on publishable/secret key literals, hardcoded Supabase project URLs
  in `lib/` or any package lib/ directory (e.g. `packages/house_mira_core/lib/`), or service_role references in `lib/` or `packages/`. Keep `test/` fakes on
  reserved example hosts with mock anon keys (see test/widget_test.dart).

## Testing

New code ships with tests: cubit state sequences (including cancel and
failure paths), unit tests for use-case and entity branches (coverage
gate), widget tests for button wiring. Feature tests live in
each package test/ directory (e.g. `packages/house_mira_reminders/test/`), core tests in
`packages/house_mira_core/test/`; app-shell tests (router, critical
paths, goldens) stay in `test/`. Throwaway repro tests go in the
system temp directory outside the repo, not in `test/`.
Test runner and coverage gate details live in
`.github/workflows/ci.yml` and `test/`.
Details: [testing](.agents/references/testing.md).

### Screenshot testing (mandatory)

Treat the screenshot suite as part of the change, not an afterthought. When
you touch any file that can move pixels (a widget, view, screen, page,
layout, theme token, sand-kit component, font or image asset):

1. Add a new `testWidgets` screenshot test for a new widget/view/screen, or
   update the existing one to cover the new state. Put feature tests under
   `test/widgets/`, sand-kit tests under `test/core/widgets/sand/` and theme
   tests under `test/theme/`.
2. Tag the file `@Tags(['screenshot'])` (`library;` immediately after) so the
   dedicated CI job runs it.
3. Regenerate the baselines on Linux with the Flutter version from `.fvmrc`:
   `bash tool/run_screenshot_tests.sh --update`.
4. Inspect every changed PNG under `test/goldens/`; the diff must be
   explained by this change. Commit the PNGs with the code.
5. Run `bash tool/run_screenshot_tests.sh` and
   `python3 tool/check_screenshot_coverage.py` before pushing.

`tool/check_screenshot_coverage.py` fails the `screenshot-guard` job when a UI
change has no screenshot test/golden update, when a new widget/view/screen is
not referenced by any screenshot test, when a changed golden PNG is not
rendered by any screenshot test, or when a golden test is missing the
`screenshot` tag. When the pixel comparison fails, the `screenshot-tests` job
publishes a Markdown table in the step summary, `::error` annotations on the
failing test file and the `screenshot-failures` diff artifact
(`tool/screenshot_failure_report.py`).

Device e2e (e2e.com) lives in `e2e/` and is not part of `flutter test`: it
drives an installed build on an emulator/simulator and runs nightly and on
manual `workflow_dispatch` (always the full suite) in
`.github/workflows/e2e-daily.yml`. The suite uses a Page Object model under
`e2e/pages/`: raw locator calls (`getByTestId`, `getByRole`, `device.locator`,
etc.) are allowed only there, and `python3 tool/check_e2e_page_objects.py`
fails CI when a test or support module queries the screen directly. Two
emulators run `workers: 2`; each worker
signs in with its own seeded `worker-<n>` account and family so parallel suites
never share rows. Locators are `Semantics(identifier:)`
values pinned by `test/features/onboarding/onboarding_semantics_test.dart`
(onboarding), `packages/house_mira_account/test/presentation/views/account_login_semantics_test.dart`
(login), `packages/house_mira_notes/test/presentation/notes_semantics_test.dart`
(notes) and `packages/house_mira_reminders/test/presentation/reminders_semantics_test.dart`
(reminders). The nightly build carries `--dart-define=E2E_MODE=true` (no infinite
animations); a second weekly workflow,
`.github/workflows/e2e-production-mode.yml`, runs onboarding and login against
a release build WITHOUT the flag to catch any behavior divergence. The flag is
restricted to animation/transition timing and deterministic native input
(date/time pickers and the notification permission prompt) by
`tool/check_e2e_mode_usage.sh` (CI-enforced), so it must never gate
persistence, routing, validation or auth. The notes and reminders suites write,
so they run only with `E2E_ALLOW_WRITES=1` (CI sets it when a dedicated e2e
Supabase project and its admin key are configured, after
`e2e/seed-workers.mjs` provisions the
worker accounts).
Plan and rationale: [e2e onboarding](.agents/plans/e2e-onboarding.md).

## Supabase & git

- Backend and edge functions: see [supabase](.agents/references/supabase.md);
  function source lives in `supabase/functions/delete-account`,
  `supabase/functions/resend-email-v1`, and its docs
  live in `README.md`. Auth flows live in
  `packages/house_mira_core/lib/auth/auth_service.dart` and per-feature DI
  is wired in each package's lib/*_service_locator.dart file (e.g. `packages/house_mira_reminders/lib/reminder_service_locator.dart`), aggregated in
  `lib/core/injections/service_locator.dart`.
- Supabase project: VitaFolderMobileBackend, project ref
  jheqalwrnztavzxjsdcj, region West EU (Ireland). Link with
  supabase link --project-ref jheqalwrnztavzxjsdcj, then deploy with
  supabase functions deploy <name> (e.g. resend-email-v1).
  Required function secret RESEND_API_KEY is already set on the project.
- Crashlytics: the `firebase` MCP server (opencode.jsonc -> mcp.servers.firebase)
  exposes the Crashlytics tool group for project diogoprojects-617e2
  (Android app id 1:140355243144:android:a6ac1f14183172f272633d, iOS
  1:140355243144:ios:08ceded889bb563c72633d). Use
  crashlytics_get_report / crashlytics_list_events /
  crashlytics_batch_get_events to triage real crashes. The server runs with a
  `--tools` allow-list, so deploy/mutation tools (and crashlytics_update_issue)
  are not exposed. Setup and auth: README "Crashlytics MCP server".
  Credentials: ADC service account at
  ~/.config/gcloud/application_default_credentials.json (copy it there
  from the downloaded key; the MCP server re-reads it per call, no restart
  needed). Active project comes from .firebaserc. If a tool answers
  "The user is not currently logged into the Firebase CLI" the ADC file is
  missing; if it answers "PRECONDITION_FAILED ... requires an active
  project" .firebaserc is missing. The ADC key carries a write role, so
  crashlytics_create_note records the triage note on the issue (verified
  2026-10-28). A key granted only roles/firebase.crashlytics.viewer answers
  "403 PERMISSION_DENIED" on notes - then print the note text for the user.
- Crash review workflow: on a request like "Review the Firebase Crashes",
  load the `firebase-crashlytics` skill (.agents/skills/firebase-crashlytics/)
  and follow it: fetch topIssues via crashlytics_get_report, pull each
  issue's sampleEvent stack trace with crashlytics_batch_get_events, map the
  stack frame to the repo, fix the root cause, then verify per the order
  above. Check the issue's lastSeenVersion against pubspec.yaml first: an
  issue that only affects older builds is stale and needs a note, not a
  code change. iOS report calls 404 today (no data yet) - not an auth
  problem.
- Never expose service-role keys. Commit, push, or open a PR only when
  explicitly asked.
