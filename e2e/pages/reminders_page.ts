import type { Locator } from 'e2e';
import type { ReminderType } from '../support/data.ts';
import { runPattern } from '../support/naming.ts';
import {
  BasePage,
  COLD_START,
  EDITOR_OPEN,
  type PageFixtures,
} from './base_page.ts';
import { HomeShellPage } from './home_shell_page.ts';

/**
 * The Reminders tab, its editor, card menu, view toggle and filter chips.
 *
 * The ids are pinned by
 * `packages/house_mira_reminders/test/presentation/reminders_semantics_test.dart`.
 * In an `E2E_MODE` build, tapping the date/time fields applies a deterministic
 * value relative to the device clock instead of opening a platform picker, so
 * this page object never drives native date/time UI.
 */

export type ReminderRepeat =
  | 'never'
  | 'daily'
  | 'weekly'
  | 'monthly'
  | 'yearly';

/** A filter chip: every reminder type plus the unfiltered "all" chip. */
export type ReminderFilter = ReminderType | 'all';

export interface ReminderDraft {
  /** Run-scoped by the page object; do not pass a full title. */
  readonly label: string;
  readonly body?: string;
  readonly type?: ReminderType;
  readonly repeat?: ReminderRepeat;
}

export class RemindersPage extends BasePage {
  readonly addButton: Locator = this.testId('reminders-add-button');
  readonly viewToggle: Locator = this.testId('reminders-view-toggle');
  readonly calendar: Locator = this.testId('reminders-calendar');
  readonly editorTitle: Locator = this.testId('reminder-editor-title');
  readonly editorBody: Locator = this.testId('reminder-editor-body');
  readonly editorDate: Locator = this.testId('reminder-editor-date');
  readonly editorTime: Locator = this.testId('reminder-editor-time');
  readonly editorSave: Locator = this.testId('reminder-editor-save');
  readonly menuEdit: Locator = this.testId('reminder-menu-edit');
  readonly menuRemove: Locator = this.testId('reminder-menu-remove');
  readonly deleteConfirm: Locator = this.testId('reminder-delete-confirm');

  private readonly shell: HomeShellPage;

  constructor(fixtures: PageFixtures) {
    super(fixtures);
    this.shell = new HomeShellPage(fixtures);
  }

  /** Opens the Reminders tab and waits for the list anchors. */
  async open(): Promise<void> {
    await this.shell.tapTab('reminders');
    await this.expectVisible(this.addButton, COLD_START);
    await this.expectFilterChipsVisible();
  }

  /** The tappable card carrying this reminder's unique title. */
  card(title: string): Locator {
    return this.cardNamed(title);
  }

  async expectCardVisible(title: string, timeout = COLD_START): Promise<void> {
    await this.expectVisible(this.card(title), timeout);
  }

  async expectCardAbsent(title: string, timeout = COLD_START): Promise<void> {
    await this.expectAbsent(this.card(title), timeout);
  }

  /** Creates a reminder through the UI and returns its run-scoped title. */
  async create(draft: ReminderDraft): Promise<string> {
    const title = this.scopedTitle(draft.label);
    const type = draft.type ?? 'appointment';
    const repeat = draft.repeat ?? 'never';

    await this.addButton.tap();
    await this.expectVisible(this.editorTitle, EDITOR_OPEN);

    await this.fillField(this.editorTitle, title);

    if (draft.body !== undefined) {
      await this.scrollTo(this.editorBody);
      await this.fillField(this.editorBody, draft.body);
    }

    await this.selectType(type);

    await this.scrollTo(this.editorDate);
    // No native date dialog: E2E_MODE applies a relative date immediately.
    await this.editorDate.tap();

    await this.scrollTo(this.editorTime);
    // No native time dialog: E2E_MODE applies a relative time immediately.
    await this.editorTime.tap();

    await this.selectRepeat(repeat);

    await this.dismissKeyboard();
    await this.editorSave.tap();
    await this.expectEditorClosed();
    await this.expectCardVisible(title);

    return title;
  }

  async selectType(type: ReminderType): Promise<void> {
    const selector = this.testId(`reminder-type-${type}`);
    await this.scrollTo(selector);
    await selector.tap();
  }

  async selectRepeat(repeat: ReminderRepeat): Promise<void> {
    const selector = this.testId(`reminder-editor-repeat-${repeat}`);
    await this.scrollTo(selector);
    await selector.tap();
  }

  async openReminder(title: string): Promise<void> {
    await this.card(title).tap();
  }

  async openEditMenu(): Promise<void> {
    await this.menuEdit.tap();
  }

  async openRemoveMenu(): Promise<void> {
    await this.menuRemove.tap();
  }

  /** Edit pre-fills the form from the tapped reminder; a fresh form means create opened. */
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
    await this.openReminder(title);
    await this.openRemoveMenu();
    await this.expectDeleteConfirmVisible();
    await this.confirmDelete();
    await this.expectCardAbsent(title);
  }

  /** Toggles between the list and calendar views. */
  async toggleView(): Promise<void> {
    await this.viewToggle.tap();
  }

  async expectCalendarVisible(timeout = COLD_START): Promise<void> {
    await this.expectVisible(this.calendar, timeout);
  }

  async expectCalendarAbsent(timeout = COLD_START): Promise<void> {
    await this.expectAbsent(this.calendar, timeout);
  }

  async expectFilterChipsVisible(timeout = COLD_START): Promise<void> {
    await this.expectVisible(this.filterChip('all'), timeout);
  }

  async expectFilterChipsAbsent(timeout = COLD_START): Promise<void> {
    await this.expectAbsent(this.filterChip('all'), timeout);
  }

  /** Narrows the list to one reminder type. */
  async filterBy(type: ReminderFilter): Promise<void> {
    await this.filterChip(type).tap();
  }

  /** Restores the unfiltered list. */
  async filterAll(): Promise<void> {
    await this.filterBy('all');
  }

  private filterChip(type: ReminderFilter): Locator {
    return this.testId(`reminders-filter-chip-${type}`);
  }

  /**
   * Removes this run's reminders left behind by a failed attempt.
   *
   * Bounded like the Notes sweep, and scoped to this run's prefix so a sibling
   * worker's reminders are never touched.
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
