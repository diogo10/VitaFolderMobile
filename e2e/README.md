# HouseMira device E2E (e2e.com)

Black-box suite that drives an **installed** build on an Android emulator or an
iOS simulator. It is not part of `fvm flutter test`; the Flutter suites stay the
fast layer, this one proves the shipped binary works on a device.

Plan and rationale: [`.agents/plans/e2e-onboarding.md`](../.agents/plans/e2e-onboarding.md).
Framework docs: [e2e.com/docs/mobile](https://e2e.com/docs/mobile).

## Layout

```
e2e.config.ts        targets (bundle id com.housemira.app), workers: 2
ci-android.sh        two-device CI run: pre-checks, install, doctor, run
                     (optional test-file args narrow the run)
performance.ts       budget parsing, medians, evaluation, report rendering
performance-reporter.ts  publishes .e2e/performance.md + summary rows
seed-workers.mjs     provisions worker-indexed accounts + families (CI, idempotent)
pages/               page objects: typed locators + shared device actions
  base_page.ts       fixtures, timeouts, keyboard/scroll/fill helpers
  onboarding_page.ts three-slide gate + Get Started CTA
  account_page.ts    signed-out form, worker login, sign-out
  notes_page.ts      notes list, editor, card delete, run sweep
  reminders_page.ts  reminders list/editor/calendar/filter, run sweep
  people_page.ts     family, invite and settings controls
  paywall_page.ts    plans, trial, restore and close
  home_shell_page.ts bottom-bar navigation and post-onboarding anchor
support/naming.ts    per-run `e2e-<runId>-<label>` naming + regex escaping
support/data.ts      run-prefixed admin seeds + admin cleanup
support/gates.ts     collection-time skips (credentials, write gate)
tests/*.e2e.ts       scenarios only; compose page objects, no raw locators
unit/*.test.ts       Node tests for the non-device plumbing (run pre-emulator)
```

Locators come from `Semantics(identifier:)` in the app, not from visible copy.
They are accessed through the page objects in `pages/`; `tests/` never calls
`getByTestId`, `getByRole`, `getByText`, `getByLabel`, `device.locator` or any
other query directly. `tool/check_e2e_page_objects.py` fails CI when one does,
and `tool/test_check_e2e_page_objects.py` pins the check itself.

| Identifier | Where |
| --- | --- |
| `onboarding-slide-1`…`3` | `OnboardingPageWidget` (`Semantics(container: true)`) |
| `onboarding-skip` | `OnboardingHeaderWidget` |
| `onboarding-cta-next` / `onboarding-cta-finish` | `OnboardingFooterWidget`, id carries the state |
| `account-email-field` / `account-password-field` | `AccountNoAccountAuthWidget` (`SandLabeledField`) |
| `account-sign-in-button` | `AccountNoAccountAuthWidget` (`SandPrimaryButton`) |
| `account-login-error` | `AccountView`, on the failed sign-in snackbar |
| `account-signed-out` | `AccountView`, on the signed-out snackbar |
| `account-loaded` | `AccountLoadedWidget`, the signed-in anchor |
| `account-sign-out` | `AccountSettingsWidget`, the sign-out row |
| `notes-add-button` | `NotesView`, the add FAB |
| `notes-loaded` | `NotesView`, the loaded (empty or populated) list |
| `note-card-<id>` | `NoteCardWidget`, one merged tappable node per card |
| `note-editor-title` / `note-editor-content` | `NoteEditorScreen`, the two fields |
| `note-editor-save` | `NoteEditorScreen` (`SandPrimaryButton(identifier:)`) |
| `note-menu-edit` / `note-menu-remove` | `NotesView`, the card bottom sheet |
| `note-delete-cancel` / `note-delete-confirm` | `NotesView`, the delete dialog |
| `reminders-add-button` | `RemindersHeaderWidget`, the add action |
| `reminders-view-toggle` | `RemindersHeaderWidget`, list/calendar toggle |
| `reminders-filter-button` | `RemindersHeaderWidget`, opens the filter sheet |
| `reminders-filter-chip-all` / `reminders-filter-chip-<type>` | `FilterChipsWidget` |
| `reminders-calendar` | `RemindersCalendarWidget`, the calendar view anchor |
| `reminder-card-<id>` | `ReminderWidget`, one merged tappable node per card |
| `reminder-editor-title` / `reminder-editor-body` | `CreateReminderScreen`, the two fields |
| `reminder-editor-date` / `reminder-editor-time` | `CreateReminderScreen`, the picker fields |
| `reminder-editor-repeat-<rule>` | `CreateReminderScreen`, the repeat selector |
| `reminder-editor-save` | `CreateReminderScreen` (`SandPrimaryButton(identifier:)`) |
| `reminder-menu-edit` / `reminder-menu-remove` | `ReminderWidget`, the card bottom sheet |
| `reminder-delete-cancel` / `reminder-delete-confirm` | `ReminderWidget`, the delete dialog |

The onboarding ids and the three login-form ids are pinned by
`test/features/onboarding/onboarding_semantics_test.dart` and
`packages/house_mira_account/test/presentation/views/account_login_semantics_test.dart`;
`account-sign-out` is pinned by
`packages/house_mira_account/test/presentation/views/account_settings_widget_test.dart`;
`account-signed-out` is pinned by
`packages/house_mira_account/test/presentation/views/account_view_test.dart`.
The note ids are pinned by
`packages/house_mira_notes/test/presentation/notes_semantics_test.dart` and the
reminder ids by
`packages/house_mira_reminders/test/presentation/reminders_semantics_test.dart`.
The bottom-bar ids (`nav-home`, `nav-people`, `nav-notes`, `nav-reminders`,
`nav-account`) and their `selected` state are pinned by `test/widget_test.dart`
and `test/features/shell/main_shell_semantics_test.dart`, which is the contract
the performance benchmark times. Moving one fails fast in `flutter test`
instead of on a device.

`pages/people_page.ts` and `pages/paywall_page.ts` cover the ids pinned by
`packages/house_mira_people/test/presentation/people_semantics_contract_test.dart`
and
`packages/house_mira_paywall/test/presentation/views/paywall_semantics_contract_test.dart`.
No device suite drives those flows yet; the page objects exist so the next
feature suite composes them instead of adding another set of raw locators.

## Run locally (Android)

```bash
# 1. Build an e2e build. E2E_MODE kills the infinite hero animations;
#    env/dev.json already supplies APP_FLAVOR plus the Supabase keys.
fvm flutter build apk --release \
  --dart-define=E2E_MODE=true \
  --dart-define-from-file=env/dev.json

# 2. Boot an emulator, then install that exact build.
fvm flutter emulators
adb install -r build/app/outputs/flutter-apk/app-release.apk

# 3. Run the suite (Node 22.22.3+, 24.8+ or 26+).
cd e2e
npm install
npx e2e doctor
npx e2e run --target android
# Or narrow to the read-only flows used by the production-mode CI job:
npx e2e run --target android tests/onboarding.e2e.ts tests/login.e2e.ts
```

With one booted emulator the mobile engine caps the target at one worker even
though the config asks for two. For the full two-worker local loop, boot a
second emulator and name both:

```bash
E2E_DEVICES=emulator-5554,emulator-5556 E2E_WORKER_COUNT=2 \
  npx e2e run --target android
```

`E2E_WORKER_COUNT=2` is only valid after the two worker accounts and families
exist in the dedicated project; see [Worker isolation](#worker-isolation).

`--dart-define-from-file` and explicit `--dart-define` flags can be mixed only
when they do not repeat a key; here `env/dev.json` supplies the Supabase and
RevenueCat keys, the two defines above add flavor and the e2e switch.

Reports land in `e2e/.e2e/` (gitignored): `report.json`, `junit.xml`,
`performance-metrics.json`, `performance.md` and `results/` with the trace page
and screenshots per test.

## Build mode: release, profile, or debug

All three work — the suite drives an installed build and does not care which
mode produced it. Measured on the same Android 15 emulator, same six tests:

| Mode | APK | Suite | What it adds |
| --- | --- | --- | --- |
| `--release` | 66.7 MB | 6/6, 84 s | R8 + resource shrinking; what users get |
| `--profile` | 97.0 MB | 6/6, 38 s | AOT, standalone, no minification |
| `--debug` | 178 MB | 6/6, 95 s | nothing extra; slowest cold start |

The CI job uses **release** for one reason only: in this repo `release` is the
only build type with `isMinifyEnabled`/`isShrinkResources` on
(`android/app/build.gradle.kts`, plus `proguard-rules.pro`), so a missing keep
rule in a plugin would pass a profile run and ship broken. `profile` is the
better local loop (faster build, faster run); `debug` buys nothing and starts
slowest.

The e2e docs' "make a Release build" rule is aimed at React Native/Expo, where
a debug build loads its JS from Metro and opens on an error screen. Flutter
debug/profile APKs are self-contained, so the rule does not bind us.

Four numbers from one machine, one run each: treat them as indicative, not a
benchmark.

## Two things the first device run taught us

- **The notification prompt owns the screen on a fresh install.** `main.dart`
  requests notification permission in a post-frame callback, so the system
  dialog appears on top of onboarding and every tap lands on it. The target's
  `app.permissions` pre-grants it (`notifications: 'grant'`) because `deny` on
  Android only revokes and the OS asks again. Without that, all six tests fail
  with `no node (match count 0)` and a screenshot of the dialog.
- **The home tab is not reachable by text.** Flutter's `BottomNavigationBar`
  exposes each tab as one node named `Home\nTab 1 of 5`, so the post-onboarding
  anchor is `getByRole('button', /^Home/)`, not `getByText('Home')`. Taps go
  through the `nav-*` id instead: Flutter gives an `identifier` its own node,
  which sits inside the named button, and the runner refuses to tap a container
  whose touch points belong to a descendant ("no parent-owned touch point
  outside its interactive descendants"). `HomeShellPage.openTab` therefore
  asserts the accessible name and taps `nav-<tab>`, the same node the
  performance benchmark times.

## What a green run looks like

Verified on an Android 15 emulator, app built with `E2E_MODE=true` — 6/6 in
release, profile and debug (see the table above for timings):

```
✓ |android| tests/onboarding.e2e.ts (6 tests)
Test Files  1 passed (1)
     Tests  6 passed (6)
```

An `E2E_MODE` build is not required to pass — without it the suite still runs,
but the heroes animate forever and the page transitions are 400 ms, which is
slower and flakier on a cold emulator. The weekly
[`e2e-production-mode.yml`](../.github/workflows/e2e-production-mode.yml) job
proves that: it builds the release APK **without** the define and runs only
onboarding + login, so a behavior fork hidden behind `E2E_MODE` fails there
instead of passing the nightly. The static
[`tool/check_e2e_mode_usage.sh`](../tool/check_e2e_mode_usage.sh) check runs on
every pull request and keeps the flag limited to animation/transition timing
plus the reminder editor's deterministic native-input path (date/time pickers
and the notification permission prompt).

## Login suite

`tests/login.e2e.ts` covers the three email/password paths. The app has no
standalone login route: a signed-out account tab is the login screen, so each
test completes onboarding, taps the `Account` tab and waits for
`account-email-field`.

| Test | Input | Assertion |
| --- | --- | --- |
| Invalid email | `not-an-email` | `account-login-error` appears, form stays, `account-loaded` absent |
| Invalid password | valid email + wrong password | same error and form assertions |
| Valid login | `worker-<n>` account | `account-loaded` appears, sign-in form gone |
| Sign out | valid login, then the `account-sign-out` row | the signed-out form returns, `account-loaded` gone |

The onboarding and form bootstrap (`openAuthForm`, `fillLogin`,
`signInWithSeededWorker`, `signOut`) lives in
[`pages/account_page.ts`](pages/account_page.ts) and is shared with the notes
and reminders suites, so a locator or timeout change happens in one place. The
seeded worker is the `seededWorkerAccount()` fixture in the same module: it
reads `worker-<n>` from `e2e.config.ts` and keeps the password as an opaque
handle. The signed-out account tab opens on the marketing header, which fills
the emulator's 320x640 viewport, so the email/password form starts below the
fold and is absent from the accessibility tree until the page scrolls. The page
object therefore scrolls the sign-in button into view before filling the form —
targeting the button, the form's last control, so the fields above it are on
screen too — and scrolls each field and the button back into view after
dismissing the keyboard. This is why the login tests need the
full cold-start budget: the first scroll waits for `AccountCubit` to finish
resolving the profile and render the signed-out form. The sign-out row sits at
the bottom of the settings list, so `signOut` scrolls it into view too.

The valid accounts are declared in `e2e.config.ts` as `credentials.worker-1`,
`credentials.worker-2`, … (one per seeded worker). The test fills
`credentials.user(activeWorkerCredential()).password`, an opaque handle: the
runner types it, masks the field, and redacts it from reports and traces. The
`process.env` read is only used to decide whether the credential tests can run;
if no account is configured they skip with a reason, so onboarding-only local
runs still work. CI does not rely on that skip: a preflight step fails when the
login pair is missing.

### Credentials in CI

This repository's scheduled pipeline is GitHub Actions, not GitLab. The GitLab
CI/CD variables from the task map to repository secrets:

1. Settings → Secrets and variables → Actions → New repository secret.
2. Add `E2E_LOGIN_EMAIL` (the dedicated test account's email) and
   `E2E_LOGIN_PASSWORD` (its password).
3. Add `SUPABASE_SERVICE_ROLE_KEY_E2E` for the dedicated project. It is used
   only by `e2e/seed-workers.mjs` to provision accounts and families, never by
   the APK.
4. Keep the accounts dedicated to e2e: a shared human account would make runs
   nondeterministic, and two workers sharing one family would corrupt each
   other's note rows.

The workflow derives two worker accounts from that pair. With
`E2E_WORKER_COUNT=2`:

| Worker | Email | Family |
| --- | --- | --- |
| 1 | `E2E_LOGIN_EMAIL` local part + `+worker-1` | `E2E worker 1 family` |
| 2 | `E2E_LOGIN_EMAIL` local part + `+worker-2` | `E2E worker 2 family` |

Override either with `E2E_WORKER_1_LOGIN_EMAIL` / `E2E_WORKER_2_LOGIN_EMAIL`
and a shared `E2E_WORKER_LOGIN_PASSWORD` (or per-worker
`E2E_WORKER_<n>_LOGIN_PASSWORD`). With `E2E_WORKER_COUNT=1` only one account is
declared, so a run is capped to one worker's worth of isolated data; CI enables
the notes writes only after `e2e/seed-workers.mjs` provisioned two accounts, one
family each.

The same names work locally:

```bash
E2E_LOGIN_EMAIL='e2e@example.test' E2E_LOGIN_PASSWORD='…' \
  npx e2e run --target android tests/login.e2e.ts
```

### Worker isolation

`e2e.config.ts` sets `workers: 2`. The mobile engine runs one worker per device
in `E2E_DEVICES` (or per booted device when it is unset), and `worker-engine.ts`
publishes the 1-based slot as `E2E_WORKER_INDEX`; `worker-accounts.ts` turns that
into the `worker-<n>` credential.

`worker-engine.ts` copies the frozen engine handle and replaces `init` rather
than wrapping it in a `Proxy`: a `get` trap must return a frozen member
(`observe`, `perform`, …) unchanged, and binding it throws the invariant error
`'get' on proxy: property 'observe' is a read-only and non-configurable data
property`. `npm run test:unit` (a pre-emulator CI step) pins both the member
copy and the 1-based slot, so that regression cannot reach the emulator again.

Seed (or refresh) both accounts and families in the dedicated project:

```bash
SUPABASE_URL_E2E='https://<project>.supabase.co' \
SUPABASE_SERVICE_ROLE_KEY_E2E='…' \
E2E_LOGIN_EMAIL='e2e@example.test' E2E_LOGIN_PASSWORD='…' \
E2E_WORKER_COUNT=2 \
  node e2e/seed-workers.mjs
```

The script is idempotent: it creates the auth users if missing, refreshes their
passwords, upserts the profile, and reuses (or creates) one family plus an
owner membership per worker. It refuses to run without `SUPABASE_URL_E2E`, so a
prod-aliased invocation cannot seed prod. CI runs it on every dedicated-project
job, before the emulator boots.


## Notes suite

`tests/notes.e2e.ts` covers the note lifecycle from the Notes tab. Each test
signs in fresh (`app.clearState()` wipes the stored session), opens the tab and
starts from whatever notes the family already has:

| Test | Flow | Assertion |
| --- | --- | --- |
| Create | add → fill title + content → Save | the new card is visible in the list |
| Edit | card → Edit → change the title → Save | the new title is visible, the old one gone |
| Delete | card → Remove → confirm | the card is gone from the list |

Every note the suite creates is titled `e2e-<runId>-<label>` (see
[Shared fixtures](#shared-fixtures)). Each test deletes its own note at the end,
`beforeEach` sweeps this run's leftovers before the test starts and `afterEach`
deletes every run-prefixed note through the admin API, so the free-tier cap of
3 notes is not consumed by abandoned rows even when an assertion fails.

### Write gate

The notes and reminders suites write to the backend, so each is opt-in twice:

- a `worker-<n>` login account must be configured, and
- `E2E_ALLOW_WRITES=1` must be set.

Without either, the tests skip at collection with a reason in the report — the
skip is a test option, not a body-level `test.skip()`, because `beforeEach`
signs in and would otherwise fail first. CI enables writes by itself only when
the dedicated e2e project's secrets and admin key exist (see below), so a job
aliased to prod never writes to prod and never runs two workers in one family.

Prerequisites for the account:

- it belongs to a family — a family-less account is redirected to People when
  the add button is tapped, and the editor never opens;
- that family is below the free cap of 3 notes, or the account is Pro. Leftover
  sweep keeps the suite within the cap; a family already full of real notes
  cannot create one, and the test fails with a screenshot of the limit snackbar.

Run it locally against a dedicated project (never prod):

```bash
E2E_LOGIN_EMAIL='e2e@example.test' E2E_LOGIN_PASSWORD='…' E2E_ALLOW_WRITES=1 \
  npx e2e run --target android tests/notes.e2e.ts
```

For two workers, seed both accounts and families with `e2e/seed-workers.mjs`,
set `E2E_WORKER_COUNT=2`, and pass both device serials in `E2E_DEVICES`. Each
worker then works in its own family; the run-prefixed sweep in `beforeEach`
cannot delete a sibling's row.

The cards are one merged semantics node each (`MergeSemantics` in
`NoteCardWidget`), so a card's accessible name is its whole text — timestamp,
title, body and author. `NotesPage.card(title)` therefore matches the unique
title inside that name rather than an exact-text match, which also keeps it
independent of the localized timestamp copy.

## Reminders suite

`tests/reminders.e2e.ts` covers the reminder lifecycle and view controls from
the Reminders tab. Each test signs in fresh, opens the tab and sweeps any
run-prefixed leftovers before it starts:

| Test | Flow | Assertion |
| --- | --- | --- |
| Create one-shot | add → title + type + date/time + Never → Save | the new card is visible |
| Create recurring | add → title + type + Weekly → Save | the new card is visible |
| Edit | card → Edit → change title + repeat → Save | the new title is visible, the old one gone |
| Delete | card → Remove → confirm | the card is gone from the list |
| View toggle | calendar button → calendar button | `reminders-calendar` appears; filter chips disappear; both reverse |
| Filter chips | two types → Chores chip → All chip | only the Chores card remains, then both return |
| Persistence | create → `app.restart()` → reopen the tab | the card is still there without re-creating it |

Every reminder is titled `e2e-<runId>-<label>`, deleted at the end of its test,
and any leftover from a failed attempt is removed in `beforeEach`; `afterEach`
also deletes this run's reminders through the admin API, so the free cap of 10
reminders is not consumed by abandoned rows.

The editor's date/time fields never open a platform picker in an `E2E_MODE`
build: tapping them applies **today + 2 days** and **09:00** relative to the
device clock, so the suite does not depend on the host or device timezone.
Notification permission is pre-granted in `e2e.config.ts` and the startup
prompt is skipped under the same flag, so no OS dialog can steal a tap.

It uses the same write gate as the notes suite: a configured `worker-<n>`
account and `E2E_ALLOW_WRITES=1`. Run it locally with:

```bash
E2E_LOGIN_EMAIL='e2e@example.test' E2E_LOGIN_PASSWORD='…' E2E_ALLOW_WRITES=1 \
  npx e2e run --target android tests/reminders.e2e.ts
```

## Shared fixtures

The page objects and two support modules hold what used to be copied into every
suite:

| Module | Exports |
| --- | --- |
| [`pages/index.ts`](pages/index.ts) | `createPages`, `Pages` |
| [`pages/onboarding_page.ts`](pages/onboarding_page.ts) | `OnboardingPage` (launch, next, skip, finish) |
| [`pages/account_page.ts`](pages/account_page.ts) | `AccountPage`, `seededWorkerAccount` (login form, worker sign-in, sign-out) |
| [`pages/notes_page.ts`](pages/notes_page.ts) | `NotesPage` (open, create, edit, delete, sweep) |
| [`pages/reminders_page.ts`](pages/reminders_page.ts) | `RemindersPage` (open, create, edit, delete, view toggle, filter, sweep) |
| [`pages/people_page.ts`](pages/people_page.ts) | `PeoplePage` (family create/join, invite, settings) |
| [`pages/paywall_page.ts`](pages/paywall_page.ts) | `PaywallPage` (plans, trial, restore, close) |
| [`support/naming.ts`](support/naming.ts) | `RUN_PREFIX`, `RUN_ID`, `scopedName`, `runPattern`, `escapeRegExp` |
| [`support/data.ts`](support/data.ts) | `createFamily`, `createNote`, `createReminder` (admin seeds), `cleanupRunData` |
| [`support/gates.ts`](support/gates.ts) | `hasLoginCredentials`, `writesAllowed`, `writeSuiteSkipReason` |

`createPages({ app, device, screen })` is the composition root: every page shares
the test's fixtures, so navigation, scrolling, keyboard dismissal and restart
are methods instead of duplicated setup. A suite reads as a flow:

```ts
const pages = createPages({ app, device, screen });
await pages.account.signInWithSeededWorker();
await pages.notes.open();
const title = await pages.notes.create({ label: 'note-create' });
await pages.notes.remove(title);
```

The account page owns the cold-start -> onboarding -> login bootstrap every
functional test needs; `signOut` targets the `account-sign-out` row, which is
scrolled into view because the settings list is long.

`naming.ts` and `data.ts` own the write suites' data contract:

- every row a test creates — through a page object's `create` method or the
  admin API (`createFamily`, `createNote`, `createReminder`) — is named
  `e2e-<runId>-<label>`. The run id is generated once per process, so two
  workers or two runs never collide, and leftovers are identifiable;
- `beforeEach` calls the page's `sweepLeftovers()` to remove this run's cards
  left by a failed attempt (the UI path);
- `afterEach` calls `cleanupRunData()`, which deletes every row whose title or
  name starts with this run's prefix through the Supabase admin API. The UI
  deletes stay in the tests because they prove the delete path works; the admin
  sweep is the safety net for a failed assertion.

The admin sweep needs the dedicated e2e project, never prod:

```bash
SUPABASE_URL_E2E='https://<project>.supabase.co' \
SUPABASE_SERVICE_ROLE_KEY_E2E='…' \
E2E_LOGIN_EMAIL='e2e@example.test' E2E_LOGIN_PASSWORD='…' E2E_ALLOW_WRITES=1 \
  npx e2e run --target android tests/notes.e2e.ts
```

Without those two variables the UI helpers still run and `cleanupRunData` logs
one warning and does nothing, so a UI-only local loop works. With them, a failed
delete throws: a leaked row is a real failure, not noise. The key is read only
by the Node test process and is never part of the APK; the daily workflow scopes
it to the seed step and the emulator step.

The write suites use the pattern directly:

```ts
test.afterEach(async () => {
  if (skipReason !== false) return;
  await cleanupRunData();
});
```

## Performance benchmark

`tests/performance.e2e.ts` is the device performance gate. It measures two
latencies on the installed build and fails the run when a median is over
budget:

| Metric | Measured as | Budget key |
| --- | --- | --- |
| Cold start | `app.restart()` to `nav-home` visible, onboarding already done and no stored session | `device_cold_start_ms_max` |
| Tab switch | tap a bottom-bar tab to its `selected` flag, per destination | `device_tab_switch_ms_max` |

Both are medians of `device_performance_samples` samples in one run, read from
[`tool/performance_budgets.json`](../tool/performance_budgets.json) — the same
file that holds the host startup and APK-size budgets. The median absorbs the
emulator's first-launch jitter and background CPU contention; one slow sample
does not fail the gate. The benchmark clears the install and completes
onboarding once in `beforeEach`, so the measured launches are the
returning-user path, not onboarding. It never signs in, so the numbers do not
depend on e2e credentials; the launch includes the same session-recovery path a
signed-out install takes.

The tab-switch measurement stops when the tab's `selected` semantics flag
flips, so it times the navigation commit and not the backend content the
destination loads. The ids and the selected state are pinned by
`test/widget_test.dart` ("exposes the navigation semantics the device e2e suite
taps").

`E2E_MODE` only shortens onboarding transitions, which the benchmark does not
measure, so the nightly (built with the flag) and a production-mode build
report the same launch and tab numbers. That is also why the weekly
production-mode job keeps onboarding + login: a second timing run would not add
signal.

The test writes `.e2e/performance-metrics.json` **before** it asserts, and
`performance-reporter.ts` turns that document into `.e2e/performance.md` plus
two rows in the terminal summary. Both files are in the nightly artifact, and
the daily workflow appends `performance.md` to the run page, so a red run keeps
the numbers that failed.

Run it locally with the emulator booted and the APK installed:

```bash
cd e2e
npx e2e run --target android tests/performance.e2e.ts
```

More samples cost one onboarding plus that many restarts and tab cycles; bump
`device_performance_samples` when a number looks noisy. Bump a budget only with
a justification in the PR, because it weakens the gate. The test declares
`platforms: ['android']`: the budget is calibrated against the nightly's
Android emulator, so an iOS run skips it instead of comparing a simulator
against an Android threshold.

## iOS

The iOS simulator is **debug-only** in Flutter 3.47: `flutter build ios
--simulator` defaults to debug and rejects `--release`/`--profile` with
`"<MODE> mode is not supported for simulators."` (`supportsSimulator` is true
only for `BuildMode.debug` in `build_info.dart`). The e2e docs' "release
simulator `.app`" line is React Native advice and does not apply here, so the
`--dart-define` switches do the work instead of a release build:

```bash
fvm flutter build ios --simulator \
  --dart-define=E2E_MODE=true \
  --dart-define-from-file=env/dev.json
xcrun simctl install booted build/ios/iphonesimulator/Runner.app
npx e2e run --target ios
```

## CI

`.github/workflows/e2e-daily.yml` runs the Android target nightly at 04:00 UTC
(01:00 BRT) and on manual `workflow_dispatch`; pull requests do not run it, so
device minutes are reserved for the nightly signal. It builds the release APK
with the e2e switch, boots two emulators, runs the full suite including the
performance benchmark, and uploads `.e2e/` even when a test fails.

The budget job in `.github/workflows/ci.yml` (`build-budgets`) runs
`npm run test:unit` on every pull request. Those tests need no device: they pin
the device budget keys in `tool/performance_budgets.json` plus the median,
pass/fail evaluation and report rendering, so a drifted budget fails the PR
instead of waiting for the next nightly. Only the measured device run itself is
left to the nightly.

Every workflow run executes the complete suite because neither trigger exports
`E2E_CHANGED_SINCE`. The filter is still available for a local or one-off run:
export `E2E_CHANGED_SINCE=origin/<base>`, `ci-android.sh` passes
`--changed-since`, and `selective-tests.ts` keeps only the tests tagged for the
feature areas the diff reaches (the checkout then needs `fetch-depth: 0` for the
merge base).

Every functional test carries its feature-area tag (`onboarding`, `login`,
`notes`, `reminders`).
`selective-tests.ts` maps changed paths to the tags they can affect — a
`packages/house_mira_notes/` change runs `notes`, a
`packages/house_mira_reminders/` change runs `reminders`,
`packages/house_mira_account/` runs `login`, `notes` and `reminders` (all sign
in through the account tab), onboarding runs all four (every test completes
onboarding first), and so on. Any changed path
outside those areas (app shell, `house_mira_core`, Android/iOS project, lockfile)
runs every test, and an untagged test always runs, so a new suite cannot be
silently filtered out. The performance benchmark carries `performance` and no
area reaches it, so a filtered run skips the timing gate; a full run, or any
change to the shell it measures, still executes it.

Two workers need two devices. The emulator action boots the first AVD;
`ci-android.sh` creates and boots a second on port 5556, installs the APK on
both, and exports `E2E_DEVICES=emulator-5554,emulator-5556` so the mobile engine
has one device per worker slot. It stops the second emulator on exit. Every
`adb` command names a serial: once two devices are up, a bare `adb shell` fails
with "more than one device/emulator".

`.github/workflows/e2e-production-mode.yml` is the weekly functional backstop
for the `E2E_MODE` fork. Every Sunday at 05:00 UTC (02:00 BRT), and on demand,
it builds the same release APK **without** `--dart-define=E2E_MODE=true` and
runs only `tests/onboarding.e2e.ts` and `tests/login.e2e.ts`. If a flow needs
the flag to pass, the flag is hiding a real behavior difference rather than
only dropping animations, and this job goes red. It deliberately does not run
the performance benchmark: that benchmark measures the post-onboarding launch
and the tab commit, neither of which depends on `E2E_MODE`, so a second weekly
measurement would add runner time without signal. It is weekly because a second
emulator job is ~20 minutes of runner time; the static
`tool/check_e2e_mode_usage.sh` check catches the common case on every pull
request. Its report is the `e2e-android-production-mode` artifact.

The device work itself is `e2e/ci-android.sh`, called as one line
(`script: bash e2e/ci-android.sh`). That is not style: the emulator action runs
**every line** of its `script:` input in its own `/usr/bin/sh -c`, so a `cd e2e`
on one line does not apply to the next. Every nightly from 2026-11-12 to 11-15
failed exactly that way — the suite ran at the repo root, found no
`e2e.config.ts` and exited `CONFIG_NOT_FOUND` two seconds after boot. The script
resolves its own directory, so the caller's cwd cannot break it, and it fails
fast (with a `::error::` annotation) when the CLI, config, APK or booted device
is missing. It accepts optional test-file arguments, so the production-mode
job runs `E2E_WORKERS=1 bash e2e/ci-android.sh tests/onboarding.e2e.ts tests/login.e2e.ts`.

Two more guards keep a red run honest:

- the CLI is `e2e/node_modules/.bin/e2e` from `npm ci`, never `npx e2e`: with no
  local install `npx` silently downloads the latest release, so a broken install
  becomes an unreviewed CLI upgrade;
- `doctor`, `list` and `run` all pass `--target android`: `doctor` checks every
  configured target by default and would fail on the iOS target on an ubuntu
  runner. A pre-emulator step runs `e2e list --target android` so a config or
  resolution problem surfaces in seconds, and `ci-android.sh` asserts
  `.e2e/junit.xml` exists after a passing run, so a green job cannot be one that
  never produced a report.

The artifact upload is best effort: the job verdict comes from the run step, so
the upload warns instead of failing when it finds nothing. Two details keep that
honest and useful:

- `include-hidden-files: true` is required — the bundle lives in `.e2e/`, and
  `actions/upload-artifact@v4` skips hidden paths by default. Without it the
  2026-11-17 nightly uploaded nothing (and went red) after the suite had passed
  6/6 and written `.e2e/junit.xml`;
- the report check lives in `ci-android.sh`, not in the upload step, so a run
  that produces no report fails while naming the missing file.

A "Summarize the e2e report" step (also `if: always()`, `continue-on-error`)
adds the junit totals to the run page and appends `.e2e/performance.md`, so a
red nightly can be triaged without downloading the artifact. The artifact stays
the source of truth: `report.json`, `junit.xml`, `performance-metrics.json`,
`performance.md` and `results/` (trace page + screenshots per test), retained
14 days.

Run the same script locally with the emulator booted and the APK built. CI runs
two workers on two devices; a local loop usually has one emulator:

```bash
E2E_WORKERS=1 bash e2e/ci-android.sh
```

With `E2E_WORKERS` at its default of 2 the script boots the second emulator
itself (port 5556) and stops it on exit.

**Read-only suites need no new secrets.** The job prefers a dedicated project
and falls back to the existing prod credentials, so the nightly keeps working
before that project exists:

```yaml
SUPABASE_URL_E2E: ${{ secrets.SUPABASE_URL_E2E || secrets.SUPABASE_URL_PROD }}
SUPABASE_PUBLISHABLE_KEY_E2E: ${{ secrets.SUPABASE_PUBLISHABLE_KEY_E2E || secrets.SUPABASE_PUBLISHABLE_KEY_PROD }}
```

The credentials exist to satisfy the fail-fast startup chain (`AppConfig` →
`Supabase.initialize` → Remote Config → RevenueCat). The login suite adds two
required repository secrets, `E2E_LOGIN_EMAIL` and `E2E_LOGIN_PASSWORD`; the
workflow's preflight step fails, before the emulator boots, if any required
value is empty.

Onboarding and login only read. The notes suite writes, so the job derives the
write gate from the dedicated project **and** its admin key instead of
hardcoding it:

```yaml
E2E_ALLOW_WRITES: ${{ secrets.SUPABASE_URL_E2E != '' && secrets.SUPABASE_PUBLISHABLE_KEY_E2E != '' && secrets.SUPABASE_SERVICE_ROLE_KEY_E2E != '' && '1' || '0' }}
E2E_WORKER_COUNT: ${{ secrets.SUPABASE_URL_E2E != '' && secrets.SUPABASE_PUBLISHABLE_KEY_E2E != '' && secrets.SUPABASE_SERVICE_ROLE_KEY_E2E != '' && '2' || '1' }}
```

A prod-aliased job therefore skips the note tests (the preflight prints a
`::notice::`) and never writes to prod. To run them, create a dedicated
Supabase project and add `SUPABASE_URL_E2E`,
`SUPABASE_PUBLISHABLE_KEY_E2E` and `SUPABASE_SERVICE_ROLE_KEY_E2E` as
repository secrets. The next run switches the build over, seeds the two
worker-indexed accounts and families with `e2e/seed-workers.mjs`, and enables
the note tests, with no workflow edit. Without the admin key the job keeps
working read-only with a single account shared by both workers.

RevenueCat keys are optional in `AppConfig` and are not needed in e2e builds:
billing init is skipped when they are empty. `APP_FLAVOR=dev` with prod
credentials is intentional and inert in a release build: the flavor is read only
by two `kDebugMode` gates and as a trace attribute, so it never changes which
backend the release APK talks to.

## Rules

- **Locators only.** No `agent.act` / `agent.assert` in this project: the suite
  must be free and deterministic. Add the agent layer deliberately if it is ever
  wanted (`AI_GATEWAY_API_KEY`, replay cache committed).
- **Locators live in page objects.** `getByTestId`, `getByRole`, `getByText`,
  `getByLabel`, `getByPlaceholder`, `getByDisplayValue` and `device.locator` are
  only allowed under `e2e/pages/`. Tests compose `createPages({ app, device,
  screen })` and assert through typed locators or named actions.
  `tool/check_e2e_page_objects.py` fails CI otherwise.
- **Never seed via UI shortcuts.** Tests always start from `app.clearState()`;
  a test that depends on another test's state is a bug.
- **One account per worker.** `workers: 2` means two devices and two families.
  Never point both workers at one account while a write suite runs: its
  run-prefixed sweep would delete a sibling's rows. Tag every
  e2e test with its feature area (`onboarding`, `login`, `notes`, `reminders`)
  so a `--changed-since` run stays relevant to a smaller diff.
- **Assert ids, not copy.** Copy lives in `app_en.arb`/`app_pt.arb`; the only
  text assertions allowed are navigation anchors (`Home`) and test-created data
  (a note's unique title).
- **`E2E_MODE` only changes animation timing and native input.** Never gate
  persistence, routing, validation or auth on it. `tool/check_e2e_mode_usage.sh`
  fails CI when a reference appears outside its allowlist, and the weekly
  production-mode job is the functional backstop.
