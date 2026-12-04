import { test } from '@e2e-dev/mobile';
import { createPages, type Pages } from '../pages/index.ts';
import { cleanupRunData } from '../support/data.ts';
import { writeSuiteSkipReason } from '../support/gates.ts';

/**
 * Reminder lifecycle: create (one-shot and recurring), edit, delete, switch
 * between list and calendar, and filter by type.
 *
 * Like the notes suite this one writes, so it is gated twice: a worker login
 * account must be configured AND `E2E_ALLOW_WRITES=1` must be set. The daily
 * workflow only enables writes when a dedicated e2e Supabase project and its
 * admin key are configured, so a prod-aliased job never writes to prod. See
 * e2e/README.md ("Reminders suite").
 *
 * Prerequisites for the account:
 * - it belongs to a family (a family-less account is redirected to People when
 *   the add button is tapped), and
 * - the family is below the free reminder cap (10), or the account is Pro.
 *
 * Every reminder is titled `e2e-<runId>-<label>` (see `support/naming.ts`).
 * Each test deletes what it creates, `beforeEach` sweeps this run's leftovers
 * and `afterEach` deletes them through the admin API, so a failed attempt cannot
 * consume the free cap.
 *
 * The app is built with `--dart-define=E2E_MODE=true`: tapping the editor's
 * date/time fields applies a value relative to the device clock instead of
 * opening the platform picker, so this suite never drives native date/time UI.
 * `pages/reminders_page.ts` owns those steps; the identifiers are pinned by
 * `packages/house_mira_reminders/test/presentation/reminders_semantics_test.dart`.
 */
let pages: Pages;

/**
 * Collection-time skip reason. It has to be a test option, not a `test.skip()`
 * call in the body: `beforeEach` signs in, so a body-level skip would already
 * have run the whole login flow (and failed without credentials).
 */
const skipReason = writeSuiteSkipReason('reminder');

test.beforeEach(async ({ app, device, screen }) => {
  pages = createPages({ app, device, screen });
  await pages.account.signInWithSeededWorker();
  await pages.reminders.open();
  await pages.reminders.sweepLeftovers();
});

test.afterEach(async () => {
  if (skipReason !== false) return;
  await cleanupRunData();
});

test(
  'creating a one-shot reminder shows it in the list',
  { skip: skipReason, timeout: 240_000, tags: ['reminders'] },
  async () => {
    const title = await pages.reminders.create({
      label: 'reminder-one-shot',
      body: 'Created by the e2e suite',
      type: 'appointment',
      repeat: 'never',
    });

    await pages.reminders.expectCardVisible(title);

    // Leave the family as it was found.
    await pages.reminders.remove(title);
  },
);

test(
  'creating a recurring reminder shows it in the list',
  { skip: skipReason, timeout: 240_000, tags: ['reminders'] },
  async () => {
    const title = await pages.reminders.create({
      label: 'reminder-recurring',
      type: 'chores',
      repeat: 'weekly',
    });

    await pages.reminders.expectCardVisible(title);

    await pages.reminders.remove(title);
  },
);

test(
  'editing a reminder saves the new title',
  { skip: skipReason, timeout: 300_000, tags: ['reminders'] },
  async () => {
    const original = await pages.reminders.create({
      label: 'reminder-update-before',
      body: 'Body before the edit',
      repeat: 'never',
    });
    const updated = pages.reminders.scopedTitle('reminder-update-after');

    await pages.reminders.openReminder(original);
    await pages.reminders.openEditMenu();
    // Edit pre-fills the form from the tapped reminder; a fresh form would
    // mean the tap opened create instead of edit.
    await pages.reminders.expectEditorPrefilled(original);

    await pages.reminders.fillEditorTitle(updated);
    await pages.reminders.selectRepeat('monthly');
    await pages.reminders.saveEditor();

    await pages.reminders.expectCardVisible(updated);
    await pages.reminders.expectCardAbsent(original);

    await pages.reminders.remove(updated);
  },
);

test(
  'deleting a reminder removes it from the list',
  { skip: skipReason, timeout: 240_000, tags: ['reminders'] },
  async () => {
    const title = await pages.reminders.create({
      label: 'reminder-delete',
    });

    await pages.reminders.openReminder(title);
    await pages.reminders.openRemoveMenu();
    // The confirmation dialog is a separate step: tapping Remove in the sheet
    // must not delete on its own.
    await pages.reminders.expectDeleteConfirmVisible();
    await pages.reminders.confirmDelete();

    await pages.reminders.expectCardAbsent(title);
  },
);

test(
  'toggles between list and calendar view',
  { skip: skipReason, timeout: 240_000, tags: ['reminders'] },
  async () => {
    const title = await pages.reminders.create({
      label: 'reminder-view-toggle',
    });

    await pages.reminders.toggleView();
    await pages.reminders.expectCalendarVisible();
    // The list's horizontal filter row is not part of calendar view.
    await pages.reminders.expectFilterChipsAbsent();

    await pages.reminders.toggleView();
    await pages.reminders.expectFilterChipsVisible();
    await pages.reminders.expectCalendarAbsent();

    await pages.reminders.remove(title);
  },
);

test(
  'filter chips narrow the list to one type',
  { skip: skipReason, timeout: 300_000, tags: ['reminders'] },
  async () => {
    const chores = await pages.reminders.create({
      label: 'reminder-filter-chores',
      type: 'chores',
    });
    const appointment = await pages.reminders.create({
      label: 'reminder-filter-appointment',
      type: 'appointment',
    });

    await pages.reminders.filterBy('chores');
    await pages.reminders.expectCardVisible(chores);
    await pages.reminders.expectCardAbsent(appointment);

    // "All" restores the unfiltered list.
    await pages.reminders.filterAll();
    await pages.reminders.expectCardVisible(chores);
    await pages.reminders.expectCardVisible(appointment);

    await pages.reminders.remove(chores);
    await pages.reminders.remove(appointment);
  },
);

test(
  'reminder survives an app restart',
  { skip: skipReason, timeout: 300_000, tags: ['reminders'] },
  async () => {
    const title = await pages.reminders.create({
      label: 'reminder-persisted',
      type: 'renewal',
      repeat: 'monthly',
    });

    // A cold restart reloads the session and the reminders from storage and
    // the backend; the card must be there without re-creating it.
    await pages.reminders.restart();
    await pages.shell.waitForHome();
    await pages.reminders.open();
    await pages.reminders.expectCardVisible(title);

    await pages.reminders.remove(title);
  },
);
