import { credentials, expect } from 'e2e';
import { test } from '@e2e-dev/mobile';
import {
  COLD_START,
  fillLogin,
  hasLoginCredentials,
  openLoginForm,
  signIn,
  signOut,
} from '../support/session.ts';
import { activeWorkerCredential } from '../worker-accounts.ts';

/**
 * Sign-in from the account tab (the app has no standalone login route: a
 * signed-out account tab is the login screen).
 *
 * The valid account comes from the worker-indexed credentials in
 * e2e.config.ts (`worker-1`, `worker-2`, …), so two parallel workers sign in as
 * different accounts. The password is an opaque handle that the runner fills
 * and redacts. The identifier contract is pinned by
 * `packages/house_mira_account/test/presentation/views/account_login_semantics_test.dart`.
 */
test(
  'invalid email shows the login error and stays on the form',
  { tags: ['login'] },
  async ({ app, device, screen }) => {
    await openLoginForm(app, screen);

    await fillLogin(device, screen, 'not-an-email', 'irrelevant-password');

    await expect(screen.getByTestId('account-login-error')).toBeVisible({
      timeout: 15_000,
    });
    await expect(screen.getByTestId('account-sign-in-button')).toBeVisible();
    await expect(screen.getByTestId('account-loaded')).toHaveCount(0);
  },
);

test(
  'valid email with a wrong password shows the login error',
  { tags: ['login'] },
  async ({ app, device, screen }) => {
    test.skip(
      !hasLoginCredentials(),
      'no worker login account is configured',
    );

    await openLoginForm(app, screen);

    const login = credentials.user(activeWorkerCredential());
    await fillLogin(device, screen, login.username, 'WrongPassword123!');

    await expect(screen.getByTestId('account-login-error')).toBeVisible({
      timeout: 15_000,
    });
    await expect(screen.getByTestId('account-sign-in-button')).toBeVisible();
    await expect(screen.getByTestId('account-loaded')).toHaveCount(0);
  },
);

test(
  'valid credentials sign in and load the account',
  { tags: ['login'] },
  async ({ app, device, screen }) => {
    test.skip(
      !hasLoginCredentials(),
      'no worker login account is configured',
    );

    await signIn(app, device, screen);

    // The signed-in tree is the success anchor; the form must be gone.
    await expect(screen.getByTestId('account-loaded')).toBeVisible({
      timeout: COLD_START,
    });
    await expect(screen.getByTestId('account-sign-in-button')).toHaveCount(0);
  },
);

test(
  'signing out returns to the signed-out form',
  { tags: ['login'] },
  async ({ app, device, screen }) => {
    test.skip(
      !hasLoginCredentials(),
      'no worker login account is configured',
    );

    await signIn(app, device, screen);
    await signOut(screen);

    // signOut already asserts the form and the missing account tree; this
    // keeps the intent of the test readable in the report.
    await expect(screen.getByTestId('account-sign-in-button')).toBeVisible();
    await expect(screen.getByTestId('account-loaded')).toHaveCount(0);
  },
);
