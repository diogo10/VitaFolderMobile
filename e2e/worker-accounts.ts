/**
 * Worker-scoped e2e accounts.
 *
 * A run with `workers: 2` drives two devices at once, so each worker must sign
 * in as a different account (and therefore work in a different family) or the
 * notes suite would create, edit and delete rows underneath its sibling.
 *
 * The account for worker `n` is:
 *
 * - `E2E_WORKER_<n>_LOGIN_EMAIL` when set,
 * - otherwise the base `E2E_LOGIN_EMAIL` for a single-worker run, or its
 *   `+worker-<n>` plus-address for a two-worker run.
 *
 * The password is `E2E_WORKER_<n>_LOGIN_PASSWORD`, then the shared
 * `E2E_WORKER_LOGIN_PASSWORD`, then `E2E_LOGIN_PASSWORD`.
 *
 * `E2E_WORKER_COUNT` says how many accounts exist. It defaults to 1 so a local
 * run against the single configured account keeps working; CI sets it to 2
 * only after e2e/seed-workers.mjs has provisioned both accounts and families.
 */

/** How many worker-indexed accounts this run may use. */
export function workerCount(): number {
  const parsed = Number.parseInt(process.env.E2E_WORKER_COUNT ?? '', 10);
  if (!Number.isInteger(parsed) || parsed < 1) return 1;
  return Math.min(parsed, 32);
}

/** Adds `+worker-<n>` to the local part of an email address. */
function plusAddress(email: string, tag: string): string {
  const at = email.lastIndexOf('@');
  if (at <= 0 || at === email.length - 1) return email;
  return `${email.slice(0, at)}+${tag}${email.slice(at)}`;
}

/** The email for one 1-based worker index, or '' when none is configured. */
export function workerEmail(worker: number): string {
  const explicit = (
    process.env[`E2E_WORKER_${worker}_LOGIN_EMAIL`] ?? ''
  ).trim();
  if (explicit !== '') return explicit;

  const base = (process.env.E2E_LOGIN_EMAIL ?? '').trim();
  if (base === '') return '';
  if (workerCount() === 1) return base;
  return plusAddress(base, `worker-${worker}`);
}

/** The password for one 1-based worker index, or '' when none is configured. */
export function workerPassword(worker: number): string {
  return (
    process.env[`E2E_WORKER_${worker}_LOGIN_PASSWORD`] ??
    process.env.E2E_WORKER_LOGIN_PASSWORD ??
    process.env.E2E_LOGIN_PASSWORD ??
    ''
  );
}

/** Whether a worker has both halves of a login. */
export function workerHasCredentials(worker: number): boolean {
  return (
    worker >= 1 &&
    worker <= workerCount() &&
    workerEmail(worker) !== '' &&
    workerPassword(worker) !== ''
  );
}

/** Every configured 1-based worker index. */
export function availableWorkers(): number[] {
  const workers: number[] = [];
  for (let worker = 1; worker <= workerCount(); worker += 1) {
    if (workerHasCredentials(worker)) workers.push(worker);
  }
  return workers;
}

/** Whether any worker account is configured, so credential tests can run. */
export function hasWorkerCredentials(): boolean {
  return availableWorkers().length > 0;
}

/**
 * The 1-based worker index this process drives. The engine wrapper writes
 * `E2E_WORKER_INDEX` from `EngineInitInfo.workerSlot` before the first test.
 * A run with fewer configured accounts than workers falls back to the first
 * available account instead of failing every login.
 */
export function activeWorker(): number {
  const configured = Number.parseInt(process.env.E2E_WORKER_INDEX ?? '', 10);
  const available = availableWorkers();
  if (available.includes(configured)) return configured;
  return available[0] ?? 1;
}

/** The `credentials` entry name for this worker. */
export function activeWorkerCredential(): string {
  return `worker-${activeWorker()}`;
}
