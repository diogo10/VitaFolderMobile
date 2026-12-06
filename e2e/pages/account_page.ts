import { credentials } from 'e2e';
import type { Locator, Secret } from 'e2e';
import { activeWorkerCredential } from '../worker-accounts.ts';
import {
  BasePage,
  COLD_START,
  LOGIN_ERROR,
  type PageFixtures,
} from './base_page.ts';
import { HomeShellPage } from './home_shell_page.ts';
import { OnboardingPage } from './onboarding_page.ts';

/**
 * The signed-out account tab, its login form and the signed-in settings tree.
 *
 * The app has no standalone login route: a signed-out account tab is the login
 * screen. The signed-out tab opens on the marketing header, which fills the
 * emulator's 320x640 viewport, so the form starts below the fold and is absent
 * from the accessibility tree until the page scrolls. Every wait therefore
 * targets the sign-in button (the form's last control), then checks the first
 * field.
 *
 * The ids are pinned by
 * `packages/house_mira_account/test/presentation/views/account_login_semantics_test.dart`
 * and `account_settings_widget_test.dart`.
 */

/** The worker-indexed account this run should sign in as. */
export interface SeededWorkerAccount {
  readonly credentialName: string;
  readonly username: string;
  readonly password: Secret;
}

/** Reads the `worker-<n>` credential declared in `e2e.config.ts`. */
export function seededWorkerAccount(): SeededWorkerAccount {
  const credentialName = activeWorkerCredential();
  const user = credentials.user(credentialName);
  return {
    credentialName,
    username: user.username,
    password: user.password,
  };
}

export class AccountPage extends BasePage {
  readonly emailField: Locator = this.testId('account-email-field');
  readonly passwordField: Locator = this.testId('account-password-field');
  readonly signInButton: Locator = this.testId('account-sign-in-button');
  readonly loginError: Locator = this.testId('account-login-error');
  readonly loaded: Locator = this.testId('account-loaded');
  readonly signOutRow: Locator = this.testId('account-sign-out');
  readonly signedOutNotice: Locator = this.testId('account-signed-out');

  private readonly onboarding: OnboardingPage;
  private readonly shell: HomeShellPage;

  constructor(fixtures: PageFixtures) {
    super(fixtures);
    this.onboarding = new OnboardingPage(fixtures);
    this.shell = new HomeShellPage(fixtures);
  }

  /** Cold start -> onboarding -> the signed-out account form. */
  async openAuthForm(): Promise<void> {
    await this.onboarding.launchFresh();
    await this.onboarding.skipToLastSlide();
    await this.onboarding.finish();
    await this.shell.waitForHome();
    await this.shell.openTab('account');
    await this.waitForSignedOutForm();
  }

  /** Waits for the login form, scrolling its last control into view first. */
  async waitForSignedOutForm(): Promise<void> {
    await this.scrollTo(this.signInButton, { timeout: COLD_START });
    await this.expectVisible(this.emailField);
  }

  /** Fills both fields, dismissing the keyboard between them. */
  async fillLogin(email: string, password: string | Secret): Promise<void> {
    await this.fillField(this.emailField, email);
    await this.scrollTo(this.passwordField);
    await this.fillField(this.passwordField, password);
    await this.scrollTo(this.signInButton);
  }

  async submit(): Promise<void> {
    await this.signInButton.tap();
  }

  /** The full seeded bootstrap every functional suite starts with. */
  async signInWithSeededWorker(): Promise<void> {
    await this.openAuthForm();

    const worker = seededWorkerAccount();
    await this.fillLogin(worker.username, worker.password);
    await this.submit();

    await this.expectSignedIn();
  }

  /** The signed-in tree is the success anchor; the form must be gone. */
  async expectSignedIn(): Promise<void> {
    await this.expectVisible(this.loaded, COLD_START);
    await this.expectAbsent(this.signInButton);
  }

  /** A rejected sign-in shows the snackbar and leaves the form in place. */
  async expectLoginError(timeout = LOGIN_ERROR): Promise<void> {
    await this.expectVisible(this.loginError, timeout);
    await this.expectVisible(this.signInButton);
    await this.expectAbsent(this.loaded);
  }

  /** Signs the current account out and waits for the signed-out form. */
  async signOut(): Promise<void> {
    await this.shell.openTab('account');
    await this.scrollTo(this.signOutRow, { timeout: COLD_START });
    await this.signOutRow.tap();

    // The "You have been signed out." snackbar is pinned above the bottom bar,
    // right where a viewport scroll gesture starts (agent-device's default
    // amount puts the finger at 80% of the height). While it is up the drag is
    // swallowed and scrollUntilVisible fails with ENGINE_FAILURE ("scroll down
    // moved nothing"), so wait for it to auto-dismiss before scrolling the
    // form into view. It is a transient node, so look for it first: checking
    // only that it is gone would pass in the frame before it appears.
    await this.waitForSignedOutNoticeToClear();

    await this.waitForSignedOutForm();
    await this.expectAbsent(this.loaded);
  }

  /**
   * Waits for the sign-out confirmation snackbar to appear, then auto-dismiss.
   */
  private async waitForSignedOutNoticeToClear(): Promise<void> {
    await this.expectVisible(this.signedOutNotice, COLD_START);
    await this.expectAbsent(this.signedOutNotice, COLD_START);
  }
}
