import type { TestFilter } from 'e2e';

/**
 * Pull-request test filtering.
 *
 * `e2e run --changed-since origin/main` calls this filter with the files a PR
 * changes. The filter keeps only the tests tagged for the feature areas those
 * paths reach, so a notes-only PR does not pay for the six onboarding tests.
 *
 * Safety rules:
 * - a path outside `AREAS` runs every test: a shared file (app shell, core,
 *   Android/iOS project, config, lockfile) can affect any suite;
 * - a test without a known area tag always runs;
 * - the nightly and manual runs pass no `--changed-since`, so no filter runs
 *   and the complete suite executes.
 */
const AREAS: readonly {
  readonly prefix: string;
  readonly tags: readonly string[];
}[] = [
  // Every suite starts by clearing state and completing onboarding, so an
  // onboarding change can break all of them.
  {
    prefix: 'packages/house_mira_onboarding/',
    tags: ['onboarding', 'login', 'notes', 'reminders'],
  },
  // Notes and reminders sign in through the account tab too.
  {
    prefix: 'packages/house_mira_account/',
    tags: ['login', 'notes', 'reminders'],
  },
  { prefix: 'packages/house_mira_login/', tags: ['login'] },
  // Login, notes and reminders all tap the Home tab anchor before switching.
  {
    prefix: 'packages/house_mira_home/',
    tags: ['login', 'notes', 'reminders'],
  },
  { prefix: 'packages/house_mira_notes/', tags: ['notes'] },
  { prefix: 'sqls/notes/', tags: ['notes'] },
  { prefix: 'specs/001-notes/', tags: ['notes'] },
  { prefix: 'packages/house_mira_reminders/', tags: ['reminders'] },
  { prefix: 'sqls/reminders/', tags: ['reminders'] },
  // Notes, reminders and login all start from the family created by people.
  {
    prefix: 'packages/house_mira_people/',
    tags: ['login', 'notes', 'reminders'],
  },
];

const KNOWN_TAGS: ReadonlySet<string> = new Set([
  ...AREAS.flatMap((area) => area.tags),
  // The performance benchmark is not a functional area: a notes-only change
  // does not need a device timing run, and a laptop under load can miss a
  // budget. Full runs (nightly, manual) and any change outside AREAS still
  // execute it, because those paths reach the shell the benchmark measures.
  'performance',
]);

export const selectiveTests: TestFilter = {
  name: 'feature-areas',
  filter(tests, { changes }) {
    if (changes.files.length === 0) {
      return { exclude: {}, note: 'no files changed, so every test runs' };
    }

    const reached = new Set<string>();
    for (const file of changes.files) {
      const area = AREAS.find((candidate) => file.startsWith(candidate.prefix));
      if (area === undefined) {
        return {
          exclude: {},
          note: `${file} is outside the mapped e2e areas, so every test runs`,
        };
      }
      for (const tag of area.tags) reached.add(tag);
    }

    const reachedLabel = [...reached].sort().join(', ');
    const exclude: Record<string, string> = {};
    for (const test of tests) {
      const tags = test.tags.filter((tag) => KNOWN_TAGS.has(tag));
      if (tags.length > 0 && !tags.some((tag) => reached.has(tag))) {
        exclude[test.id] = `the change reaches ${reachedLabel}, not ${tags.join(', ')}`;
      }
    }

    return {
      exclude,
      note: `kept the tests for ${reachedLabel}`,
    };
  },
};
