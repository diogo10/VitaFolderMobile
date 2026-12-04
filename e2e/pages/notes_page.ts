import type { Locator } from 'e2e';
import { runPattern } from '../support/naming.ts';
import {
  BasePage,
  COLD_START,
  EDITOR_OPEN,
  type PageFixtures,
} from './base_page.ts';
import { HomeShellPage } from './home_shell_page.ts';

/**
 * The Notes tab, its card menu and the note editor.
 *
 * The ids are pinned by
 * `packages/house_mira_notes/test/presentation/notes_semantics_test.dart`.
 * Cards are one merged semantics node each, so matching their unique title
 * inside the accessible name is stable across locales.
 */

export interface NoteDraft {
  /** Run-scoped by the page object; do not pass a full title. */
  readonly label: string;
  readonly content?: string;
}

export class NotesPage extends BasePage {
  readonly loaded: Locator = this.testId('notes-loaded');
  readonly addButton: Locator = this.testId('notes-add-button');
  readonly editorTitle: Locator = this.testId('note-editor-title');
  readonly editorContent: Locator = this.testId('note-editor-content');
  readonly editorSave: Locator = this.testId('note-editor-save');
  readonly menuEdit: Locator = this.testId('note-menu-edit');
  readonly menuRemove: Locator = this.testId('note-menu-remove');
  readonly deleteConfirm: Locator = this.testId('note-delete-confirm');

  private readonly shell: HomeShellPage;

  constructor(fixtures: PageFixtures) {
    super(fixtures);
    this.shell = new HomeShellPage(fixtures);
  }

  /** Opens the Notes tab and waits for the loaded (empty or populated) list. */
  async open(): Promise<void> {
    await this.shell.openTab('notes');
    await this.expectVisible(this.loaded, COLD_START);
  }

  /** The tappable card carrying this note's unique title. */
  card(title: string): Locator {
    return this.cardNamed(title);
  }

  async expectCardVisible(title: string, timeout = COLD_START): Promise<void> {
    await this.expectVisible(this.card(title), timeout);
  }

  async expectCardAbsent(title: string, timeout = COLD_START): Promise<void> {
    await this.expectAbsent(this.card(title), timeout);
  }

  /** Creates a note through the UI and returns its run-scoped title. */
  async create(draft: NoteDraft): Promise<string> {
    const title = this.scopedTitle(draft.label);

    await this.addButton.tap();
    await this.expectVisible(this.editorTitle, EDITOR_OPEN);

    await this.fillField(this.editorTitle, title);
    await this.scrollTo(this.editorContent);
    await this.fillField(
      this.editorContent,
      draft.content ?? `Created by the e2e suite ${title}`,
    );

    await this.editorSave.tap();
    await this.expectEditorClosed();
    await this.expectCardVisible(title);

    return title;
  }

  async openNote(title: string): Promise<void> {
    await this.card(title).tap();
  }

  async openEditMenu(): Promise<void> {
    await this.menuEdit.tap();
  }

  async openRemoveMenu(): Promise<void> {
    await this.menuRemove.tap();
  }

  /** Edit pre-fills the form from the tapped note; a fresh form means create opened. */
  async expectEditorPrefilled(title: string): Promise<void> {
    await this.expectValue(this.editorTitle, title, EDITOR_OPEN);
  }

  async fillEditorTitle(title: string): Promise<void> {
    await this.fillField(this.editorTitle, title);
  }

  async saveEditor(): Promise<void> {
    await this.editorSave.tap();
    await this.expectEditorClosed();
  }

  async expectEditorClosed(timeout = COLD_START): Promise<void> {
    await this.expectAbsent(this.editorTitle, timeout);
  }

  async expectDeleteConfirmVisible(): Promise<void> {
    await this.expectVisible(this.deleteConfirm);
  }

  async confirmDelete(): Promise<void> {
    await this.deleteConfirm.tap();
  }

  /** Card -> Remove -> confirm. Used for cleanup and by the delete test. */
  async remove(title: string): Promise<void> {
    await this.openNote(title);
    await this.openRemoveMenu();
    await this.expectDeleteConfirmVisible();
    await this.confirmDelete();
    await this.expectCardAbsent(title);
  }

  /**
   * Removes this run's cards left behind by a failed attempt.
   *
   * Bounded: every iteration deletes one card and waits for the count to drop,
   * so a card that never disappears fails instead of hanging. The marker is the
   * per-run prefix, so a sibling worker's cards are never touched.
   */
  async sweepLeftovers(): Promise<void> {
    const query = this.role('button', runPattern());

    for (let attempt = 0; attempt < 12; attempt += 1) {
      const leftovers = await query.all();
      if (leftovers.length === 0) return;
      const before = leftovers.length;

      await leftovers[0].tap();
      await this.openRemoveMenu();
      await this.expectDeleteConfirmVisible();
      await this.confirmDelete();
      await this.expectCount(query, before - 1);
    }
  }
}
