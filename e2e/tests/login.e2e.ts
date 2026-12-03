import { test } from '@e2e-dev/mobile';
import {
  createPages,
  seededWorkerAccount,
  type Pages,
} from '../pages/index.ts';
import { hasLoginCredentials } from '../support/gates.ts';

/**
 * Sign-in from the account tab (the app has no standalone login route: a
 * signed-out account tab is the login screen).
 *
 * The valid account comes from the worker-indexed credentials in
 * e2e.config.ts (`worker-1`, `worker-2`, …), so two parallel workers sign in as
 * different accounts. The password is an opaque handle that the runner fills
 * and redacts. The identifier contract is pinned by
 * `packages/house_mira_account/test/presentation/views/account_login_semantics_test.dart`.
 *
 * The bootstrap, form fill, sign-out and seeded-worker fixture live in
 * `pages/account_page.ts`; this suite only composes them.
 */
let pages: Pages;

test.beforeEach(async ({ app, device, screen }) => {
  pages = createPages({ app, device, screen });
});

test(
  'invalid email shows the login error and stays on the form',
  { tags: ['login'] },
  async () => {
    await pages.account.openAuthForm();

    await pages.account.fillLogin('not-an-email', 'irrelevant-password');
    await pages.account.submit();

    await pages.account.expectLoginError();
  },
);

test(
  'valid email with a wrong password shows the login error',
  { tags: ['login'] },
  async () => {
    test.skip(
      !hasLoginCredentials(),
      'no worker login account is configured',
    );

    await pages.account.openAuthForm();

    const login = seededWorkerAccount();
    await pages.account.fillLogin(login.username, 'WrongPassword123!');
    await pages.account.submit();

    await pages.account.expectLoginError();
  },
);

test(
  'valid credentials sign in and load the account',
  { tags: ['login'] },
  async () => {
    test.skip(
      !hasLoginCredentials(),
      'no worker login account is configured',
    );

    await pages.account.signInWithSeededWorker();
  },
);

test(
  'signing out returns to the signed-out form',
  { tags: ['login'] },
  async () => {
    test.skip(
      !hasLoginCredentials(),
      'no worker login account is configured',
    );

    await pages.account.signInWithSeededWorker();
    await pages.account.signOut();
  },
);
