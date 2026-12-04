/**
 * Per-run naming for device e2e fixtures.
 *
 * Every row a test creates is named `e2e-<runId>-<label>`. The run id is
 * generated once per process, so two workers or two runs never collide, and
 * leftovers are identifiable by the prefix. The same helpers are used by the
 * admin seeds in `support/data.ts` and the UI page objects in `pages/`.
 */

/**
 * Per-run id: time-ordered, then random, so two workers starting in the same
 * millisecond still get different prefixes.
 */
export const RUN_ID = `${Date.now().toString(36)}${Math.random()
  .toString(36)
  .slice(2, 8)}`;

/** The prefix every row this run creates must carry. */
export const RUN_PREFIX = `e2e-${RUN_ID}-`;

/** `e2e-<runId>-<label>`: the enforced name for every test-created row. */
export function scopedName(label: string): string {
  return `${RUN_PREFIX}${label}`;
}

/** Escapes a literal string for use inside a RegExp. */
export function escapeRegExp(value: string): string {
  return value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

/** Matches this run's prefix inside a merged card's accessible name. */
export function runPattern(): RegExp {
  return new RegExp(escapeRegExp(RUN_PREFIX));
}
