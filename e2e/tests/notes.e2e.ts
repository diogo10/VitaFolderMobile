import { test } from '@e2e-dev/mobile';
import { createPages, type Pages } from '../pages/index.ts';
import { cleanupRunData } from '../support/data.ts';
import { writeSuiteSkipReason } from '../support/gates.ts';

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
 * Every note is titled `e2e-<runId>-<label>` (see `support/naming.ts`). The
 * test deletes its own note, `beforeEach` sweeps this run's leftovers and
 * `afterEach` deletes them through the admin API, so a failed assertion cannot
 * consume the free cap.
 *
 * The card menu, editor and sweep live in `pages/notes_page.ts`; the ids are
 * pinned by
 * `packages/house_mira_notes/test/presentation/notes_semantics_test.dart`.
 */
let pages: Pages;

/**
 * Collection-time skip reason. It has to be a test option, not a `test.skip()`
 * call in the body: `beforeEach` signs in, so a body-level skip would already
 * have run the whole login flow (and failed without credentials).
 */
const skipReason = writeSuiteSkipReason('note');

test.beforeEach(async ({ app, device, screen }) => {
  pages = createPages({ app, device, screen });
  await pages.account.signInWithSeededWorker();
  await pages.notes.open();
  await pages.notes.sweepLeftovers();
});

test.afterEach(async () => {
  if (skipReason !== false) return;
  await cleanupRunData();
});

test(
  'creating a note shows it in the list',
  { skip: skipReason, timeout: 180_000, tags: ['notes'] },
  async () => {
    const title = await pages.notes.create({
      label: 'note-create',
      content: 'Created by the e2e suite',
    });

    await pages.notes.expectCardVisible(title);

    // Leave the family as it was found.
    await pages.notes.remove(title);
  },
);

test(
  'editing a note saves the new title',
  { skip: skipReason, timeout: 240_000, tags: ['notes'] },
  async () => {
    const original = await pages.notes.create({
      label: 'note-update-before',
      content: 'Body before the edit',
    });
    const updated = pages.notes.scopedTitle('note-update-after');

    await pages.notes.openNote(original);
    await pages.notes.openEditMenu();
    await pages.notes.expectEditorPrefilled(original);

    await pages.notes.fillEditorTitle(updated);
    await pages.notes.saveEditor();

    await pages.notes.expectCardVisible(updated);
    await pages.notes.expectCardAbsent(original);

    await pages.notes.remove(updated);
  },
);

test(
  'deleting a note removes it from the list',
  { skip: skipReason, timeout: 180_000, tags: ['notes'] },
  async () => {
    const title = await pages.notes.create({
      label: 'note-delete',
      content: 'Delete me',
    });

    await pages.notes.openNote(title);
    await pages.notes.openRemoveMenu();
    // The confirmation dialog is a separate step: tapping Remove in the sheet
    // must not delete on its own.
    await pages.notes.expectDeleteConfirmVisible();
    await pages.notes.confirmDelete();

    await pages.notes.expectCardAbsent(title);
  },
);
