import { hasWorkerCredentials } from '../worker-accounts.ts';

/**
 * Collection-time gates for the device suites.
 *
 * They are evaluated while the test file loads so a skipped suite never runs
 * its `beforeEach` sign-in first. Keeping them out of the page objects makes
 * the reason a suite is skipped visible in the report without constructing a
 * page.
 */

/** Whether a worker-indexed login account is configured for this run. */
export function hasLoginCredentials(): boolean {
  return hasWorkerCredentials();
}

/** Whether this run may write to the dedicated e2e project. */
export function writesAllowed(): boolean {
  return process.env.E2E_ALLOW_WRITES === '1';
}

/**
 * The skip reason for a write suite, or `false` when it may run.
 *
 * A body-level `test.skip()` would already have run `beforeEach`, which signs
 * in, so the suite passes this value as a test option instead.
 */
export function writeSuiteSkipReason(
  kind: 'note' | 'reminder',
): string | false {
  if (!hasLoginCredentials()) {
    return 'no worker login account is configured';
  }
  if (!writesAllowed()) {
    return `E2E_ALLOW_WRITES is not 1: ${kind} writes need a dedicated e2e project`;
  }
  return false;
}
