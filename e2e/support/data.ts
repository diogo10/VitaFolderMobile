import { expect } from 'e2e';
import type { Screen } from 'e2e';
import type { Device } from '@e2e-dev/mobile';
import { COLD_START } from './session.ts';

/**
 * Shared test-data lifecycle for the device suites.
 *
 * Two rules keep the write suites safe when two workers run at once:
 *
 * 1. Every row a test creates is named `e2e-<runId>-<label>`. The run id is
 *    generated once per process, so two runs (or two workers) against the same
 *    family never collide, and leftovers are identifiable.
 * 2. `cleanupRunData()` deletes this run's rows through the Supabase admin API
 *    in `afterEach`, so a failed assertion cannot leave a note or reminder
 *    behind and consume the free-tier cap. UI deletes stay in the tests: they
 *    prove the delete path works; the admin sweep is the safety net.
 *
 * The admin API needs the dedicated e2e project's URL and service-role key:
 *
 *   SUPABASE_URL_E2E, SUPABASE_SERVICE_ROLE_KEY_E2E
 *
 * Without them the helpers still run (UI-only local loop), and the admin
 * functions fail loudly rather than pretending a write succeeded. The key is
 * never part of the APK: only the Node test process reads it.
 */

/**
 * Per-run id: time-ordered, then random, so two workers starting in the same
 * millisecond still get different prefixes.
 */
const RUN_ID = `${Date.now().toString(36)}${Math.random()
  .toString(36)
  .slice(2, 8)}`;

/** The prefix every row this run creates must carry. */
export const RUN_PREFIX = `e2e-${RUN_ID}-`;

/** `e2e-<runId>-<label>`: the enforced name for every test-created row. */
export function scopedName(label: string): string {
  return `${RUN_PREFIX}${label}`;
}

/** Escapes a literal string for use inside a RegExp. */
export function escapeRegExp(value: string): string {
  return value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

/** Matches this run's prefix inside a merged card's accessible name. */
export function runPattern(): RegExp {
  return new RegExp(escapeRegExp(RUN_PREFIX));
}

// --- Admin API ---------------------------------------------------------------

interface AdminApi {
  readonly url: string;
  readonly serviceRoleKey: string;
}

interface AdminRequestInit {
  readonly method?: string;
  readonly body?: unknown;
  readonly prefer?: string;
}

/** The admin connection, or null when the dedicated project is not configured. */
function adminApi(): AdminApi | null {
  const url = (process.env.SUPABASE_URL_E2E ?? '').replace(/\/+$/, '');
  const serviceRoleKey = process.env.SUPABASE_SERVICE_ROLE_KEY_E2E ?? '';
  if (url === '' || serviceRoleKey === '') return null;
  return { url, serviceRoleKey };
}

/** Whether `cleanupRunData` and the seed helpers can reach the admin API. */
export function adminApiConfigured(): boolean {
  return adminApi() !== null;
}

let warnedMissingAdmin = false;

function requireAdminApi(operation: string): AdminApi {
  const api = adminApi();
  if (api === null) {
    throw new Error(
      `${operation} needs SUPABASE_URL_E2E and SUPABASE_SERVICE_ROLE_KEY_E2E ` +
        '(the dedicated e2e project, never prod).',
    );
  }
  return api;
}

async function adminRequest<T>(
  api: AdminApi,
  path: string,
  init: AdminRequestInit = {},
): Promise<T> {
  const headers: Record<string, string> = {
    apikey: api.serviceRoleKey,
    Authorization: `Bearer ${api.serviceRoleKey}`,
    Accept: 'application/json',
  };
  if (init.body !== undefined) headers['Content-Type'] = 'application/json';
  if (init.prefer !== undefined) headers.Prefer = init.prefer;

  const response = await fetch(`${api.url}${path}`, {
    method: init.method ?? 'GET',
    headers,
    body: init.body === undefined ? undefined : JSON.stringify(init.body),
    signal: AbortSignal.timeout(15_000),
  });
  const text = await response.text();
  if (!response.ok) {
    throw new Error(
      `${init.method ?? 'GET'} ${path} -> ${response.status} ${text.slice(0, 300)}`,
    );
  }
  return (text === '' ? null : JSON.parse(text)) as T;
}

/** A canonical six-character invite code, unique per run and label. */
function runInviteCode(label: string): string {
  return `${RUN_ID}${label}`.replace(/[^a-z0-9]/gi, '').slice(-6).toUpperCase();
}

export interface FamilySeed {
  /** Owner of the new family; it must be an auth user in the e2e project. */
  readonly ownerId: string;
  /** Run-scoped by the helper; do not pass a full name. */
  readonly label: string;
  readonly countryCode?: string;
  readonly inviteCode?: string;
}

export interface SeededFamily {
  readonly id: string;
  readonly name: string;
}

/**
 * Creates a family through the admin API and makes `ownerId` its owner.
 *
 * The name is always `e2e-<runId>-<label>`, so `cleanupRunData` can remove the
 * family (and cascade its memberships) even when the test that created it
 * failed before its UI cleanup.
 */
export async function createFamily(seed: FamilySeed): Promise<SeededFamily> {
  const api = requireAdminApi('createFamily');
  const name = scopedName(seed.label);

  const families = await adminRequest<SeededFamily[]>(
    api,
    '/rest/v1/families?select=id,name',
    {
      method: 'POST',
      body: {
        name,
        created_by: seed.ownerId,
        country_code: seed.countryCode ?? 'PT',
        // Six alphanumeric characters, the canonical app format; derived from
        // the run id and label so two seeded families never share a code.
        invite_code: seed.inviteCode ?? runInviteCode(seed.label),
      },
      prefer: 'return=representation',
    },
  );
  const family = families[0];
  if (family === undefined) {
    throw new Error(`createFamily: the admin API returned no family for ${name}`);
  }

  await adminRequest<null>(
    api,
    '/rest/v1/family_memberships?on_conflict=family_id,user_id',
    {
      method: 'POST',
      body: {
        family_id: family.id,
        user_id: seed.ownerId,
        role: 'owner',
      },
      prefer: 'resolution=merge-duplicates,return=minimal',
    },
  );
  return family;
}

export interface NoteSeed {
  readonly familyId: string;
  readonly createdBy: string;
  /** Run-scoped by the helper; do not pass a full title. */
  readonly label: string;
  readonly content?: string;
  readonly color?: 'yellow' | 'pink' | 'blue' | 'green' | 'orange';
}

export interface SeededNote {
  readonly id: string;
  readonly title: string;
}

/** Creates a note through the admin API with a run-scoped title. */
export async function createNote(seed: NoteSeed): Promise<SeededNote> {
  const api = requireAdminApi('createNote');
  const title = scopedName(seed.label);

  const notes = await adminRequest<SeededNote[]>(
    api,
    '/rest/v1/notes?select=id,title',
    {
      method: 'POST',
      body: {
        family_id: seed.familyId,
        created_by: seed.createdBy,
        title,
        content: seed.content ?? `Created by the e2e suite ${title}`,
        color: seed.color ?? 'yellow',
      },
      prefer: 'return=representation',
    },
  );
  const note = notes[0];
  if (note === undefined) {
    throw new Error(`createNote: the admin API returned no note for ${title}`);
  }
  return note;
}

export type ReminderType =
  | 'renewal'
  | 'appointment'
  | 'vaccine'
  | 'reimbursement'
  | 'birthday'
  | 'chores'
  | 'custom';

export interface ReminderSeed {
  readonly familyId: string;
  readonly createdBy: string;
  /** Run-scoped by the helper; do not pass a full title. */
  readonly label: string;
  readonly body?: string;
  readonly type?: ReminderType;
  readonly dueAt?: string;
  readonly repeatRule?: string;
  readonly remindBefore?: string;
}

export interface SeededReminder {
  readonly id: string;
  readonly title: string;
}

/** Creates a reminder through the admin API with a run-scoped title. */
export async function createReminder(
  seed: ReminderSeed,
): Promise<SeededReminder> {
  const api = requireAdminApi('createReminder');
  const title = scopedName(seed.label);

  const reminders = await adminRequest<SeededReminder[]>(
    api,
    '/rest/v1/reminders?select=id,title',
    {
      method: 'POST',
      body: {
        family_id: seed.familyId,
        created_by: seed.createdBy,
        title,
        body: seed.body ?? '',
        type: seed.type ?? 'custom',
        due_at: seed.dueAt ?? null,
        repeat_rule: seed.repeatRule ?? 'never',
        remind_before: seed.remindBefore ?? null,
        status: 'pending',
      },
      prefer: 'return=representation',
    },
  );
  const reminder = reminders[0];
  if (reminder === undefined) {
    throw new Error(
      `createReminder: the admin API returned no reminder for ${title}`,
    );
  }
  return reminder;
}

export interface CleanupSummary {
  readonly notes: number;
  readonly reminders: number;
  readonly families: number;
}

async function deleteMatching(
  api: AdminApi,
  path: string,
): Promise<number> {
  const rows = await adminRequest<Array<{ id: string }> | null>(api, path, {
    method: 'DELETE',
    prefer: 'return=representation',
  });
  return Array.isArray(rows) ? rows.length : 0;
}

/**
 * Deletes every row this run created, through the admin API.
 *
 * Call it from `afterEach` in a write suite. It is a no-op when the dedicated
 * project is not configured (local UI-only runs) and throws when it is
 * configured but a delete fails: a leaked row is a real failure, not noise.
 */
export async function cleanupRunData(): Promise<CleanupSummary> {
  const api = adminApi();
  if (api === null) {
    if (!warnedMissingAdmin) {
      warnedMissingAdmin = true;
      console.warn(
        'e2e cleanup: SUPABASE_URL_E2E/SUPABASE_SERVICE_ROLE_KEY_E2E are not set; ' +
          'run-prefixed rows are not swept through the admin API.',
      );
    }
    return { notes: 0, reminders: 0, families: 0 };
  }

  // PostgREST `like` uses `*` as the wildcard; the prefix itself is escaped so
  // a future label cannot turn into a pattern. The three deletes run together
  // to stay inside the runner's per-hook budget; a family delete cascades its
  // own rows, and deleting an already-removed row is a no-op.
  const prefix = `like.${encodeURIComponent(RUN_PREFIX)}*`;
  const [notes, reminders, families] = await Promise.all([
    deleteMatching(api, `/rest/v1/notes?select=id&title=${prefix}`),
    deleteMatching(api, `/rest/v1/reminders?select=id&title=${prefix}`),
    deleteMatching(api, `/rest/v1/families?select=id&name=${prefix}`),
  ]);

  const summary = { notes, reminders, families };
  if (notes + reminders + families > 0) {
    console.log(
      `e2e cleanup: removed ${notes} note(s), ${reminders} reminder(s) and ` +
        `${families} family/families for ${RUN_PREFIX}`,
    );
  }
  return summary;
}

// --- UI helpers --------------------------------------------------------------

const EDITOR_OPEN = 15_000;
const NOTES_TAB = /^Notes/;
const REMINDERS_TAB = /^Reminders/;

/** Opens the Notes tab and waits for the loaded list. */
export async function openNotes(screen: Screen): Promise<void> {
  await screen.getByRole('button', NOTES_TAB).tap();
  await expect(screen.getByTestId('notes-loaded')).toBeVisible({
    timeout: COLD_START,
  });
}

/** Opens the Reminders tab and waits for the list anchors. */
export async function openReminders(screen: Screen): Promise<void> {
  await screen.getByTestId('nav-reminders').tap();
  await expect(screen.getByTestId('reminders-add-button')).toBeVisible({
    timeout: COLD_START,
  });
  await expect(screen.getByTestId('reminders-filter-chip-all')).toBeVisible({
    timeout: COLD_START,
  });
}

/**
 * The card is one merged semantics node, so its accessible name is the whole
 * card text. Matching the unique title inside that name is stable across
 * locales.
 */
export function noteCard(screen: Screen, title: string) {
  return screen.getByRole('button', { name: new RegExp(escapeRegExp(title)) });
}

export function reminderCard(screen: Screen, title: string) {
  return screen.getByRole('button', { name: new RegExp(escapeRegExp(title)) });
}

export interface NoteDraft {
  /** Run-scoped by the helper; do not pass a full title. */
  readonly label: string;
  readonly content?: string;
}

/**
 * Creates a note through the UI and returns its run-scoped title.
 *
 * Fails at the editor, with a screenshot, when the add button showed a snackbar
 * instead: either the account has no family (redirect to People) or the family
 * hit the free note cap.
 */
export async function createNoteInApp(
  device: Device,
  screen: Screen,
  draft: NoteDraft,
): Promise<string> {
  const title = scopedName(draft.label);

  await screen.getByTestId('notes-add-button').tap();
  await expect(screen.getByTestId('note-editor-title')).toBeVisible({
    timeout: EDITOR_OPEN,
  });
  await screen.getByTestId('note-editor-title').fill(title);
  await device.dismissKeyboard();
  await screen.scrollUntilVisible(screen.getByTestId('note-editor-content'));
  await screen
    .getByTestId('note-editor-content')
    .fill(draft.content ?? `Created by the e2e suite ${title}`);
  await device.dismissKeyboard();
  await screen.getByTestId('note-editor-save').tap();
  await expect(screen.getByTestId('note-editor-title')).toHaveCount(0, {
    timeout: COLD_START,
  });
  await expect(noteCard(screen, title)).toBeVisible({ timeout: COLD_START });

  return title;
}

/** Card -> Remove -> confirm. Used for cleanup and by the delete test. */
export async function removeNote(
  screen: Screen,
  title: string,
): Promise<void> {
  await noteCard(screen, title).tap();
  await screen.getByTestId('note-menu-remove').tap();
  await expect(screen.getByTestId('note-delete-confirm')).toBeVisible();
  await screen.getByTestId('note-delete-confirm').tap();
  await expect(noteCard(screen, title)).toHaveCount(0, {
    timeout: COLD_START,
  });
}

export interface ReminderDraft {
  /** Run-scoped by the helper; do not pass a full title. */
  readonly label: string;
  readonly body?: string;
  readonly type?: string;
  readonly repeat?: string;
}

/**
 * Creates a reminder through the UI and returns its run-scoped title.
 *
 * E2E_MODE replaces both native pickers: tapping the date field applies
 * "today + 2 days" and tapping the time field applies 09:00, both relative to
 * the device clock, so the test never depends on the host or device timezone.
 */
export async function createReminderInApp(
  device: Device,
  screen: Screen,
  draft: ReminderDraft,
): Promise<string> {
  const title = scopedName(draft.label);
  const type = draft.type ?? 'appointment';
  const repeat = draft.repeat ?? 'never';

  await screen.getByTestId('reminders-add-button').tap();
  await expect(screen.getByTestId('reminder-editor-title')).toBeVisible({
    timeout: EDITOR_OPEN,
  });

  await screen.getByTestId('reminder-editor-title').fill(title);
  await device.dismissKeyboard();

  if (draft.body !== undefined) {
    await screen.scrollUntilVisible(
      screen.getByTestId('reminder-editor-body'),
    );
    await screen.getByTestId('reminder-editor-body').fill(draft.body);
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
  await expect(reminderCard(screen, title)).toBeVisible({
    timeout: COLD_START,
  });

  return title;
}

/** Card -> Remove -> confirm. Used for cleanup and by the delete test. */
export async function removeReminder(
  screen: Screen,
  title: string,
): Promise<void> {
  await reminderCard(screen, title).tap();
  await screen.getByTestId('reminder-menu-remove').tap();
  await expect(screen.getByTestId('reminder-delete-confirm')).toBeVisible();
  await screen.getByTestId('reminder-delete-confirm').tap();
  await expect(reminderCard(screen, title)).toHaveCount(0, {
    timeout: COLD_START,
  });
}

export type CardKind = 'note' | 'reminder';

/**
 * Removes this run's cards left behind by a failed attempt.
 *
 * Bounded: every iteration deletes one card and waits for the count to drop,
 * so a card that never disappears fails instead of hanging. The marker is the
 * per-run prefix, so a sibling worker's cards are never touched.
 */
export async function sweepRunLeftovers(
  screen: Screen,
  kind: CardKind,
): Promise<void> {
  const query = screen.getByRole('button', { name: runPattern() });

  for (let attempt = 0; attempt < 12; attempt += 1) {
    const leftovers = await query.all();
    if (leftovers.length === 0) return;
    const before = leftovers.length;

    await leftovers[0].tap();
    await screen.getByTestId(`${kind}-menu-remove`).tap();
    await expect(screen.getByTestId(`${kind}-delete-confirm`)).toBeVisible();
    await screen.getByTestId(`${kind}-delete-confirm`).tap();
    await expect(query).toHaveCount(before - 1, { timeout: COLD_START });
  }
}
