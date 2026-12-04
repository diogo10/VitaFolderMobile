import { AccountPage } from './account_page.ts';
import { HomeShellPage } from './home_shell_page.ts';
import { NotesPage } from './notes_page.ts';
import { OnboardingPage } from './onboarding_page.ts';
import { PaywallPage } from './paywall_page.ts';
import { PeoplePage } from './people_page.ts';
import { RemindersPage } from './reminders_page.ts';
import type { PageFixtures } from './base_page.ts';

/**
 * The page objects a device test composes.
 *
 * Pages share the test's `app`, `device` and `screen` fixtures, so a page
 * method can scroll, dismiss the keyboard or restart the app without every
 * test repeating those mechanics. Tests never call a raw locator themselves;
 * `tool/check_e2e_page_objects.py` enforces the boundary.
 */
export interface Pages {
  readonly onboarding: OnboardingPage;
  readonly shell: HomeShellPage;
  readonly account: AccountPage;
  readonly notes: NotesPage;
  readonly reminders: RemindersPage;
  readonly people: PeoplePage;
  readonly paywall: PaywallPage;
}

/** Builds the page objects for one test's fixtures. */
export function createPages(fixtures: PageFixtures): Pages {
  return {
    onboarding: new OnboardingPage(fixtures),
    shell: new HomeShellPage(fixtures),
    account: new AccountPage(fixtures),
    notes: new NotesPage(fixtures),
    reminders: new RemindersPage(fixtures),
    people: new PeoplePage(fixtures),
    paywall: new PaywallPage(fixtures),
  };
}

export { AccountPage, seededWorkerAccount } from './account_page.ts';
export {
  BasePage,
  COLD_START,
  EDITOR_OPEN,
  LOGIN_ERROR,
  type PageFixtures,
  type ScrollTargetOptions,
} from './base_page.ts';
export { HomeShellPage, type ShellTab } from './home_shell_page.ts';
export { NotesPage, type NoteDraft } from './notes_page.ts';
export { OnboardingPage } from './onboarding_page.ts';
export { PaywallPage } from './paywall_page.ts';
export { PeoplePage } from './people_page.ts';
export {
  RemindersPage,
  type ReminderDraft,
  type ReminderFilter,
  type ReminderRepeat,
} from './reminders_page.ts';
