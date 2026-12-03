import { credentials, expect } from 'e2e';
import type { App, Screen, Secret } from 'e2e';
import type { Device } from '@e2e-dev/mobile';
import {
  activeWorkerCredential,
  hasWorkerCredentials,
} from '../worker-accounts.ts';

/**
 * Shared session bootstrap for the device suites.
 *
 * Every functional test starts from a clean install, completes onboarding (it
 * is the cold-start gate) and, when it needs an account, signs in through the
 * account tab. That dance used to be copied into `login.e2e.ts`,
 * `notes.e2e.ts` and `reminders.e2e.ts`; it lives here so a locator or a
 * timeout changes in one place.
 *
 * The app has no standalone login route: a signed-out account tab is the login
 * screen. The identifiers are pinned by
 * `packages/house_mira_account/test/presentation/views/account_login_semantics_test.dart`
 * and the onboarding ids by
 * `test/features/onboarding/onboarding_semantics_test.dart`.
 */

/**
 * Cold start goes splash -> session recovery -> landing route, all over the
 * network (Supabase, Remote Config), so the first assertion gets headroom.
 */
export const COLD_START = 20_000;

/**
 * Flutter exposes each bottom-bar tab as one node named `Home\nTab 1 of 5`,
 * so match the role and the leading word instead of an exact text.
 */
export const HOME_TAB = /^Home/;
export const ACCOUNT_TAB = /^Account/;

/** Whether a worker-indexed login account is configured for this run. */
export function hasLoginCredentials(): boolean {
  return hasWorkerCredentials();
}

/** Wipes the install and opens the app at the cold-start gate. */
export async function launchFresh(app: App): Promise<void> {
  await app.clearState();
  await app.open();
}

/**
 * Completes onboarding from slide 1 and lands on the home shell.
 *
 * Skipping to the last slide is deliberate: only the final CTA writes the
 * `onboarding_completed` flag, and the suite only needs the flag.
 */
export async function completeOnboarding(screen: Screen): Promise<void> {
  await expect(screen.getByTestId('onboarding-slide-1')).toBeVisible({
    timeout: COLD_START,
  });
  await screen.getByTestId('onboarding-skip').tap();
  await expect(screen.getByTestId('onboarding-cta-finish')).toBeVisible();
  await screen.getByTestId('onboarding-cta-finish').tap();
  await expect(screen.getByRole('button', HOME_TAB)).toBeVisible({
    timeout: COLD_START,
  });
}

/**
 * Cold start -> onboarding -> the account tab's signed-out login form.
 *
 * The signed-out tab opens on the marketing header, which fills the emulator's
 * 320x640 viewport, so the form starts below the fold and is absent from the
 * accessibility tree until the page scrolls. Target the sign-in button (the
 * form's last control) rather than the email field: stopping at the first
 * field leaves the password field and the button below the fold for the fills
 * and the tap.
 */
export async function openLoginForm(
  app: App,
  screen: Screen,
): Promise<void> {
  await launchFresh(app);
  await completeOnboarding(screen);

  await screen.getByRole('button', ACCOUNT_TAB).tap();
  // AccountCubit resolves the profile over the network before it can decide
  // signed-out vs signed-in, so this needs the cold-start budget too.
  await screen.scrollUntilVisible(
    screen.getByTestId('account-sign-in-button'),
    { timeout: COLD_START },
  );
  await expect(screen.getByTestId('account-email-field')).toBeVisible();
}

/**
 * Fills and submits the login form.
 *
 * The keyboard shrinks the scroll view, so dismiss it between fields and scroll
 * each remaining control into view: on a 320x640 screen the form sits close to
 * the fold once the keyboard is up.
 */
export async function fillLogin(
  device: Device,
  screen: Screen,
  email: string,
  password: string | Secret,
): Promise<void> {
  await screen.getByTestId('account-email-field').fill(email);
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
 * Cold start -> onboarding -> sign in as this worker's account.
 *
 * Every test starts signed out because `launchFresh` wipes the stored session,
 * so a test never inherits state from the one before it. The password is an
 * opaque handle the runner fills and redacts.
 */
export async function signIn(
  app: App,
  device: Device,
  screen: Screen,
): Promise<void> {
  await openLoginForm(app, screen);

  const login = credentials.user(activeWorkerCredential());
  await fillLogin(device, screen, login.username, login.password);
  await expect(screen.getByTestId('account-loaded')).toBeVisible({
    timeout: COLD_START,
  });
}

/**
 * Signs the current account out and waits for the signed-out login form.
 *
 * The settings list is long, so the sign-out row is scrolled into view before
 * it is tapped. The signed-out tab opens on the marketing header again, hence
 * the second scroll to the form's last control.
 */
export async function signOut(screen: Screen): Promise<void> {
  await screen.getByRole('button', ACCOUNT_TAB).tap();
  await screen.scrollUntilVisible(screen.getByTestId('account-sign-out'), {
    timeout: COLD_START,
  });
  await screen.getByTestId('account-sign-out').tap();

  await screen.scrollUntilVisible(
    screen.getByTestId('account-sign-in-button'),
    { timeout: COLD_START },
  );
  await expect(screen.getByTestId('account-email-field')).toBeVisible();
  await expect(screen.getByTestId('account-loaded')).toHaveCount(0);
}
