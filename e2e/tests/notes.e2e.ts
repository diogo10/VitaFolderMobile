import { expect } from 'e2e';
import { test } from '@e2e-dev/mobile';
import {
  cleanupRunData,
  createNoteInApp,
  noteCard,
  openNotes,
  removeNote,
  scopedName,
  sweepRunLeftovers,
} from '../support/data.ts';
import {
  COLD_START,
  hasLoginCredentials,
  signIn,
} from '../support/session.ts';

/**
 * Note lifecycle: create, edit and delete from the Notes tab.
 *
 * This is the first *write* suite in the device e2e run, so it is gated: it
 * runs only when a login account is configured AND `E2E_ALLOW_WRITES=1`.
 * `.github/workflows/e2e-daily.yml` sets that flag only when a dedicated
 * Supabase e2e project is configured, so a prod-aliased job never writes to
 * prod. See e2e/README.md ("Notes suite").
 *
 * Prerequisites for the account:
 * - it belongs to a family (a family-less account is redirected to People when
 *   the add button is tapped), and
 * - that family is below the free note cap (3), or the account is Pro.
 *
 * Every note is titled `e2e-<runId>-<label>` (see `support/data.ts`). The test
 * deletes its own note, `beforeEach` sweeps this run's leftovers and
 * `afterEach` deletes them through the admin API, so a failed assertion cannot
 * consume the free cap.
 *
 * The identifiers are pinned by
 * `packages/house_mira_notes/test/presentation/notes_semantics_test.dart`.
 */
const EDITOR_OPEN = 15_000;

const writesAllowed = process.env.E2E_ALLOW_WRITES === '1';

/**
 * Collection-time skip reason. It has to be a test option, not a `test.skip()`
 * call in the body: `beforeEach` signs in, so a body-level skip would already
 * have run the whole login flow (and failed without credentials).
 */
const skipReason = !hasLoginCredentials()
  ? 'no worker login account is configured'
  : !writesAllowed
    ? 'E2E_ALLOW_WRITES is not 1: note writes need a dedicated e2e project'
    : false;

test.beforeEach(async ({ app, device, screen }) => {
  await signIn(app, device, screen);
  await openNotes(screen);
  await sweepRunLeftovers(screen, 'note');
});

test.afterEach(async () => {
  if (skipReason !== false) return;
  await cleanupRunData();
});

test(
  'creating a note shows it in the list',
  { skip: skipReason, timeout: 180_000, tags: ['notes'] },
  async ({ device, screen }) => {
    const title = await createNoteInApp(device, screen, {
      label: 'note-create',
      content: 'Created by the e2e suite',
    });

    await expect(noteCard(screen, title)).toBeVisible();

    // Leave the family as it was found.
    await removeNote(screen, title);
  },
);

test(
  'editing a note saves the new title',
  { skip: skipReason, timeout: 240_000, tags: ['notes'] },
  async ({ device, screen }) => {
    const original = await createNoteInApp(device, screen, {
      label: 'note-update-before',
      content: 'Body before the edit',
    });
    const updated = scopedName('note-update-after');

    await noteCard(screen, original).tap();
    await screen.getByTestId('note-menu-edit').tap();
    // Edit pre-fills the form from the tapped note; a fresh form would mean
    // the tap opened create instead of edit.
    await expect(screen.getByTestId('note-editor-title')).toHaveValue(
      original,
      { timeout: EDITOR_OPEN },
    );

    await screen.getByTestId('note-editor-title').fill(updated);
    await device.dismissKeyboard();
    await screen.getByTestId('note-editor-save').tap();
    await expect(screen.getByTestId('note-editor-title')).toHaveCount(0, {
      timeout: COLD_START,
    });

    await expect(noteCard(screen, updated)).toBeVisible({
      timeout: COLD_START,
    });
    await expect(noteCard(screen, original)).toHaveCount(0);

    await removeNote(screen, updated);
  },
);

test(
  'deleting a note removes it from the list',
  { skip: skipReason, timeout: 180_000, tags: ['notes'] },
  async ({ device, screen }) => {
    const title = await createNoteInApp(device, screen, {
      label: 'note-delete',
      content: 'Delete me',
    });

    await noteCard(screen, title).tap();
    await screen.getByTestId('note-menu-remove').tap();
    // The confirmation dialog is a separate step: tapping Remove in the sheet
    // must not delete on its own.
    await expect(screen.getByTestId('note-delete-confirm')).toBeVisible();
    await screen.getByTestId('note-delete-confirm').tap();

    await expect(noteCard(screen, title)).toHaveCount(0, {
      timeout: COLD_START,
    });
  },
);
