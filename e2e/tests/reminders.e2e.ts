import { credentials, expect } from 'e2e';
import type { App, Screen, Secret } from 'e2e';
import type { Device } from '@e2e-dev/mobile';
import { test } from '@e2e-dev/mobile';
import {
  activeWorkerCredential,
  hasWorkerCredentials,
} from '../worker-accounts.ts';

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
 *   Each test deletes every reminder it creates, and `beforeEach` sweeps
 *   leftovers from a crashed attempt first.
 *
 * The app is built with `--dart-define=E2E_MODE=true`: tapping the editor's
 * date/time fields applies a value relative to the device clock instead of
 * opening the platform picker, so this suite never drives native date/time UI.
 * The identifiers are pinned by
 * `packages/house_mira_reminders/test/presentation/reminders_semantics_test.dart`.
 */
const COLD_START = 20_000;
const EDITOR_OPEN = 15_000;
const HOME_TAB = /^Home/;
const ACCOUNT_TAB = /^Account/;

/**
 * Every reminder this suite creates starts with this marker, so leftovers from
 * a failed attempt are identifiable and removable before the next test. It is
 * only ever used inside the dedicated e2e account's family.
 */
const TEST_MARKER = 'E2E reminder';

/** Per-run suffix: two runs against the same family never collide. */
const RUN = `${Date.now().toString(36)}${Math.random().toString(36).slice(2, 6)}`;

const hasLoginCredentials = hasWorkerCredentials();
const writesAllowed = process.env.E2E_ALLOW_WRITES === '1';

/**
 * Collection-time skip reason. It has to be a test option, not a `test.skip()`
 * call in the body: `beforeEach` signs in, so a body-level skip would already
 * have run the whole login flow (and failed without credentials).
 */
const skipReason = !hasLoginCredentials
  ? 'no worker login account is configured'
  : !writesAllowed
    ? 'E2E_ALLOW_WRITES is not 1: reminder writes need a dedicated e2e project'
    : false;

function reminderTitle(label: string): string {
  return `${TEST_MARKER} ${RUN} ${label}`;
}

function escapeRegExp(value: string): string {
  return value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

/**
 * The card is one merged semantics node (SandSemantics in ReminderWidget), so
 * its accessible name is the card text: title, repeat/time, body and author.
 * Matching the unique title inside that name is stable across locales.
 */
function reminderCard(screen: Screen, title: string) {
  return screen.getByRole('button', { name: new RegExp(escapeRegExp(title)) });
}

function markerCards(screen: Screen) {
  return screen.getByRole('button', { name: new RegExp(TEST_MARKER) });
}

async function fillLogin(
  device: Device,
  screen: Screen,
  email: string,
  password: string | Secret,
): Promise<void> {
  await screen.getByTestId('account-email-field').fill(email);
  // The keyboard shrinks the scroll view; dismiss it between fields and scroll
  // each remaining control into view (same dance as login.e2e.ts).
  await device.dismissKeyboard();
  await screen.scrollUntilVisible(
    screen.getByTestId('account-password-field'),
  );
  await screen.getByTestId('account-password-field').fill(password);
  await device.dismissKeyboard();
  await screen.scrollUntilVisible(
    screen.getByTestId('account-sign-in-button'),
  );
  await screen.getByTestId('account-sign-in-button').tap();
}

/**
 * Cold start -> onboarding -> sign in. Every test starts signed out because
 * `app.clearState()` wipes the stored session, so a test never inherits state
 * from the one before it.
 */
async function signIn(
  app: App,
  device: Device,
  screen: Screen,
): Promise<void> {
  await app.clearState();
  await app.open();

  await expect(screen.getByTestId('onboarding-slide-1')).toBeVisible({
    timeout: COLD_START,
  });
  await screen.getByTestId('onboarding-skip').tap();
  await expect(screen.getByTestId('onboarding-cta-finish')).toBeVisible();
  await screen.getByTestId('onboarding-cta-finish').tap();

  await expect(screen.getByRole('button', HOME_TAB)).toBeVisible({
    timeout: COLD_START,
  });
  await screen.getByRole('button', ACCOUNT_TAB).tap();
  // The signed-out tab opens on the marketing header; the form starts below
  // the fold on the emulator viewport, so scroll before filling.
  await screen.scrollUntilVisible(
    screen.getByTestId('account-sign-in-button'),
    { timeout: COLD_START },
  );
  const login = credentials.user(activeWorkerCredential());
  await fillLogin(device, screen, login.username, login.password);
  await expect(screen.getByTestId('account-loaded')).toBeVisible({
    timeout: COLD_START,
  });
}

/**
 * The Reminders tab defaults to list mode. The add button and the "All" filter
 * chip are rendered by the header/list regardless of whether the fetch has
 * returned, so they anchor navigation before any card assertion.
 */
async function openReminders(screen: Screen): Promise<void> {
  await screen.getByTestId('nav-reminders').tap();
  await expect(screen.getByTestId('reminders-add-button')).toBeVisible({
    timeout: COLD_START,
  });
  await expect(screen.getByTestId('reminders-filter-chip-all')).toBeVisible({
    timeout: COLD_START,
  });
}

interface ReminderInput {
  readonly title: string;
  readonly body?: string;
  readonly type?: string;
  readonly repeat?: string;
}

/**
 * Creates a reminder through the editor.
 *
 * E2E_MODE replaces both native pickers: tapping the date field applies "today
 * + 2 days" and tapping the time field applies 09:00, both relative to the
 * device clock, so the test never depends on the host or device timezone.
 */
async function createReminder(
  device: Device,
  screen: Screen,
  input: ReminderInput,
): Promise<void> {
  const type = input.type ?? 'appointment';
  const repeat = input.repeat ?? 'never';

  await screen.getByTestId('reminders-add-button').tap();
  await expect(screen.getByTestId('reminder-editor-title')).toBeVisible({
    timeout: EDITOR_OPEN,
  });

  await screen.getByTestId('reminder-editor-title').fill(input.title);
  await device.dismissKeyboard();

  if (input.body !== undefined) {
    await screen.scrollUntilVisible(
      screen.getByTestId('reminder-editor-body'),
    );
    await screen.getByTestId('reminder-editor-body').fill(input.body);
    await device.dismissKeyboard();
  }

  await screen.scrollUntilVisible(screen.getByTestId(`reminder-type-${type}`));
  await screen.getByTestId(`reminder-type-${type}`).tap();

  await screen.scrollUntilVisible(
    screen.getByTestId('reminder-editor-date'),
  );
  // No native date dialog: E2E_MODE applies a relative date immediately.
  await screen.getByTestId('reminder-editor-date').tap();

  await screen.scrollUntilVisible(
    screen.getByTestId('reminder-editor-time'),
  );
  // No native time dialog: E2E_MODE applies a relative time immediately.
  await screen.getByTestId('reminder-editor-time').tap();

  await screen.scrollUntilVisible(
    screen.getByTestId(`reminder-editor-repeat-${repeat}`),
  );
  await screen.getByTestId(`reminder-editor-repeat-${repeat}`).tap();

  await device.dismissKeyboard();
  await screen.getByTestId('reminder-editor-save').tap();
  await expect(screen.getByTestId('reminder-editor-title')).toHaveCount(0, {
    timeout: COLD_START,
  });
  await expect(reminderCard(screen, input.title)).toBeVisible({
    timeout: COLD_START,
  });
}

/** Card -> Remove -> confirm. Used for cleanup and by the delete test. */
async function removeReminder(screen: Screen, title: string): Promise<void> {
  await reminderCard(screen, title).tap();
  await screen.getByTestId('reminder-menu-remove').tap();
  await expect(screen.getByTestId('reminder-delete-confirm')).toBeVisible();
  await screen.getByTestId('reminder-delete-confirm').tap();
  await expect(reminderCard(screen, title)).toHaveCount(0, {
    timeout: COLD_START,
  });
}

/**
 * Removes reminders left behind by a failed attempt. Bounded: every loop
 * iteration deletes one card and waits for the count to drop, so a card that
 * never disappears fails instead of hanging.
 */
async function removeLeftovers(screen: Screen): Promise<void> {
  for (let attempt = 0; attempt < 12; attempt += 1) {
    const leftovers = await markerCards(screen).all();
    if (leftovers.length === 0) return;
    const before = leftovers.length;

    await leftovers[0].tap();
    await screen.getByTestId('reminder-menu-remove').tap();
    await expect(screen.getByTestId('reminder-delete-confirm')).toBeVisible();
    await screen.getByTestId('reminder-delete-confirm').tap();
    await expect(markerCards(screen)).toHaveCount(before - 1, {
      timeout: COLD_START,
    });
  }
}

test.beforeEach(async ({ app, device, screen }) => {
  await signIn(app, device, screen);
  await openReminders(screen);
  await removeLeftovers(screen);
});

test(
  'creating a one-shot reminder shows it in the list',
  { skip: skipReason, timeout: 240_000, tags: ['reminders'] },
  async ({ device, screen }) => {
    const title = reminderTitle('one-shot');

    await createReminder(device, screen, {
      title,
      body: `Created by the e2e suite ${RUN}`,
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
    const title = reminderTitle('recurring');

    await createReminder(device, screen, {
      title,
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
    const original = reminderTitle('update-before');
    const updated = reminderTitle('update-after');

    await createReminder(device, screen, {
      title: original,
      body: 'Body before the edit',
      repeat: 'never',
    });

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
    const title = reminderTitle('delete');

    await createReminder(device, screen, { title });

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
    const title = reminderTitle('view-toggle');

    await createReminder(device, screen, { title });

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
    const chores = reminderTitle('filter-chores');
    const appointment = reminderTitle('filter-appointment');

    await createReminder(device, screen, {
      title: chores,
      type: 'chores',
    });
    await createReminder(device, screen, {
      title: appointment,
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
    const title = reminderTitle('persisted');

    await createReminder(device, screen, {
      title,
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
