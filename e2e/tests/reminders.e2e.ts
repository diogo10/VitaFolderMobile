import { expect } from 'e2e';
import { test } from '@e2e-dev/mobile';
import {
  cleanupRunData,
  createReminderInApp,
  openReminders,
  reminderCard,
  removeReminder,
  scopedName,
  sweepRunLeftovers,
} from '../support/data.ts';
import {
  COLD_START,
  hasLoginCredentials,
  signIn,
} from '../support/session.ts';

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
 * Every reminder is titled `e2e-<runId>-<label>` (see `support/data.ts`). Each
 * test deletes what it creates, `beforeEach` sweeps this run's leftovers and
 * `afterEach` deletes them through the admin API, so a failed attempt cannot
 * consume the free cap.
 *
 * The app is built with `--dart-define=E2E_MODE=true`: tapping the editor's
 * date/time fields applies a value relative to the device clock instead of
 * opening the platform picker, so this suite never drives native date/time UI.
 * The identifiers are pinned by
 * `packages/house_mira_reminders/test/presentation/reminders_semantics_test.dart`.
 */
const EDITOR_OPEN = 15_000;
const HOME_TAB = /^Home/;

const writesAllowed = process.env.E2E_ALLOW_WRITES === '1';

/**
 * Collection-time skip reason. It has to be a test option, not a `test.skip()`
 * call in the body: `beforeEach` signs in, so a body-level skip would already
 * have run the whole login flow (and failed without credentials).
 */
const skipReason = !hasLoginCredentials()
  ? 'no worker login account is configured'
  : !writesAllowed
    ? 'E2E_ALLOW_WRITES is not 1: reminder writes need a dedicated e2e project'
    : false;

test.beforeEach(async ({ app, device, screen }) => {
  await signIn(app, device, screen);
  await openReminders(screen);
  await sweepRunLeftovers(screen, 'reminder');
});

test.afterEach(async () => {
  if (skipReason !== false) return;
  await cleanupRunData();
});

test(
  'creating a one-shot reminder shows it in the list',
  { skip: skipReason, timeout: 240_000, tags: ['reminders'] },
  async ({ device, screen }) => {
    const title = await createReminderInApp(device, screen, {
      label: 'reminder-one-shot',
      body: 'Created by the e2e suite',
      type: 'appointment',
      repeat: 'never',
    });

    await expect(reminderCard(screen, title)).toBeVisible();

    // Leave the family as it was found.
    await removeReminder(screen, title);
  },
);

test(
  'creating a recurring reminder shows it in the list',
  { skip: skipReason, timeout: 240_000, tags: ['reminders'] },
  async ({ device, screen }) => {
    const title = await createReminderInApp(device, screen, {
      label: 'reminder-recurring',
      type: 'chores',
      repeat: 'weekly',
    });

    await expect(reminderCard(screen, title)).toBeVisible();

    await removeReminder(screen, title);
  },
);

test(
  'editing a reminder saves the new title',
  { skip: skipReason, timeout: 300_000, tags: ['reminders'] },
  async ({ device, screen }) => {
    const original = await createReminderInApp(device, screen, {
      label: 'reminder-update-before',
      body: 'Body before the edit',
      repeat: 'never',
    });
    const updated = scopedName('reminder-update-after');

    await reminderCard(screen, original).tap();
    await screen.getByTestId('reminder-menu-edit').tap();
    // Edit pre-fills the form from the tapped reminder; a fresh form would
    // mean the tap opened create instead of edit.
    await expect(screen.getByTestId('reminder-editor-title')).toHaveValue(
      original,
      { timeout: EDITOR_OPEN },
    );

    await screen.getByTestId('reminder-editor-title').fill(updated);
    await device.dismissKeyboard();
    await screen.scrollUntilVisible(
      screen.getByTestId('reminder-editor-repeat-monthly'),
    );
    await screen.getByTestId('reminder-editor-repeat-monthly').tap();
    await screen.getByTestId('reminder-editor-save').tap();

    await expect(reminderCard(screen, updated)).toBeVisible({
      timeout: COLD_START,
    });
    await expect(reminderCard(screen, original)).toHaveCount(0);

    await removeReminder(screen, updated);
  },
);

test(
  'deleting a reminder removes it from the list',
  { skip: skipReason, timeout: 240_000, tags: ['reminders'] },
  async ({ device, screen }) => {
    const title = await createReminderInApp(device, screen, {
      label: 'reminder-delete',
    });

    await reminderCard(screen, title).tap();
    await screen.getByTestId('reminder-menu-remove').tap();
    // The confirmation dialog is a separate step: tapping Remove in the sheet
    // must not delete on its own.
    await expect(screen.getByTestId('reminder-delete-confirm')).toBeVisible();
    await screen.getByTestId('reminder-delete-confirm').tap();

    await expect(reminderCard(screen, title)).toHaveCount(0, {
      timeout: COLD_START,
    });
  },
);

test(
  'toggles between list and calendar view',
  { skip: skipReason, timeout: 240_000, tags: ['reminders'] },
  async ({ device, screen }) => {
    const title = await createReminderInApp(device, screen, {
      label: 'reminder-view-toggle',
    });

    await screen.getByTestId('reminders-view-toggle').tap();
    await expect(screen.getByTestId('reminders-calendar')).toBeVisible({
      timeout: COLD_START,
    });
    // The list's horizontal filter row is not part of calendar view.
    await expect(screen.getByTestId('reminders-filter-chip-all')).toHaveCount(
      0,
    );

    await screen.getByTestId('reminders-view-toggle').tap();
    await expect(screen.getByTestId('reminders-filter-chip-all')).toBeVisible({
      timeout: COLD_START,
    });
    await expect(screen.getByTestId('reminders-calendar')).toHaveCount(0);

    await removeReminder(screen, title);
  },
);

test(
  'filter chips narrow the list to one type',
  { skip: skipReason, timeout: 300_000, tags: ['reminders'] },
  async ({ device, screen }) => {
    const chores = await createReminderInApp(device, screen, {
      label: 'reminder-filter-chores',
      type: 'chores',
    });
    const appointment = await createReminderInApp(device, screen, {
      label: 'reminder-filter-appointment',
      type: 'appointment',
    });

    await screen.getByTestId('reminders-filter-chip-chores').tap();
    await expect(reminderCard(screen, chores)).toBeVisible({
      timeout: COLD_START,
    });
    await expect(reminderCard(screen, appointment)).toHaveCount(0, {
      timeout: COLD_START,
    });

    // "All" restores the unfiltered list.
    await screen.getByTestId('reminders-filter-chip-all').tap();
    await expect(reminderCard(screen, chores)).toBeVisible({
      timeout: COLD_START,
    });
    await expect(reminderCard(screen, appointment)).toBeVisible({
      timeout: COLD_START,
    });

    await removeReminder(screen, chores);
    await removeReminder(screen, appointment);
  },
);

test(
  'reminder survives an app restart',
  { skip: skipReason, timeout: 300_000, tags: ['reminders'] },
  async ({ app, device, screen }) => {
    const title = await createReminderInApp(device, screen, {
      label: 'reminder-persisted',
      type: 'renewal',
      repeat: 'monthly',
    });

    // A cold restart reloads the session and the reminders from storage and
    // the backend; the card must be there without re-creating it.
    await app.restart();
    await expect(screen.getByRole('button', HOME_TAB)).toBeVisible({
      timeout: COLD_START,
    });
    await openReminders(screen);
    await expect(reminderCard(screen, title)).toBeVisible({
      timeout: COLD_START,
    });

    await removeReminder(screen, title);
  },
);
