import type { Locator } from 'e2e';
import {
  BasePage,
  COLD_START,
  type PageFixtures,
} from './base_page.ts';

/**
 * The post-onboarding shell and its bottom bar.
 *
 * Flutter's `BottomNavigationBar` exposes each tab as one node named
 * `Home\nTab 1 of 5`, so navigation matches the role plus the leading word,
 * while the `nav-*` semantics ids anchor performance measurements.
 */

export type ShellTab = 'home' | 'people' | 'notes' | 'reminders' | 'account';

const TAB_NAMES: Readonly<Record<ShellTab, RegExp>> = {
  home: /^Home/,
  people: /^People/,
  notes: /^Notes/,
  reminders: /^Reminders/,
  account: /^Account/,
};

export class HomeShellPage extends BasePage {
  readonly homeTab: Locator = this.tab('home');

  constructor(fixtures: PageFixtures) {
    super(fixtures);
  }

  /** The bottom-bar destination by its stable `nav-*` semantics id. */
  tab(tab: ShellTab): Locator {
    return this.testId(`nav-${tab}`);
  }

  /** Waits for the shell after onboarding. Home content needs a backend; the bar does not. */
  async waitForHome(timeout = COLD_START): Promise<void> {
    await this.expectVisible(this.role('button', TAB_NAMES.home), timeout);
  }

  /** Waits for one destination by its `nav-*` semantics id. */
  async waitForTab(tab: ShellTab, timeout = COLD_START): Promise<void> {
    await this.expectVisible(this.tab(tab), timeout);
  }

  /** Taps a destination by its accessible tab name. */
  async openTab(tab: ShellTab): Promise<void> {
    await this.role('button', TAB_NAMES[tab]).tap();
  }

  /** Taps a destination by its semantics id (the path the performance test times). */
  async tapTab(tab: ShellTab): Promise<void> {
    await this.tab(tab).tap();
  }

  async expectTabSelected(tab: ShellTab, timeout = COLD_START): Promise<void> {
    await this.expectSelected(this.tab(tab), timeout);
  }
}
