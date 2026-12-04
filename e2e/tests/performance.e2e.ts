import { test } from '@e2e-dev/mobile';
import { expect } from 'e2e';
import {
  createPages,
  type Pages,
  type ShellTab,
} from '../pages/index.ts';
import {
  buildPerformanceMetrics,
  loadPerformanceBudgets,
  renderPerformanceMarkdown,
  writePerformanceMetrics,
} from '../performance.ts';

/**
 * Device performance benchmark: cold start and tab-switch transitions.
 *
 * Cold start is the wall clock from issuing a fresh process launch to the home
 * tab being visible, with onboarding already completed — the launch a returning
 * user gets, measured signed out so it never depends on test credentials. Tab
 * switch is the wall clock from tapping a bottom-bar tab to its `selected`
 * state flipping, which is the navigation commit and does not depend on
 * backend data (home, notes and people content load over the network).
 *
 * Both metrics are medians of several samples in one run, which absorbs the
 * emulator's first-launch jitter and background CPU contention. The thresholds
 * live in `tool/performance_budgets.json`, the same file the host startup and
 * APK-size budgets use.
 *
 * The nightly build carries `--dart-define=E2E_MODE=true`, but that flag only
 * shortens onboarding page transitions (see `tool/check_e2e_mode_usage.sh`).
 * Onboarding runs once in `beforeEach` and is not measured, so the numbers here
 * describe the shipped launch and tab transitions.
 *
 * `pages/onboarding_page.ts` and `pages/home_shell_page.ts` own the anchors; the
 * bottom-bar ids and their `selected` state are pinned by `test/widget_test.dart`.
 */
const COLD_START = 30_000;
const TAB_SWITCH = 10_000;

/** The destination tabs, ending back on Home so each sample starts there. */
const TABS: readonly { name: string; tab: ShellTab }[] = [
  { name: 'People', tab: 'people' },
  { name: 'Notes', tab: 'notes' },
  { name: 'Reminders', tab: 'reminders' },
  { name: 'Account', tab: 'account' },
  { name: 'Home', tab: 'home' },
];

let pages: Pages;

/**
 * Clears the install, completes onboarding and lands on the home shell. Every
 * sample after this starts from the same persisted state, so a restart
 * measures the shipped launch path rather than onboarding.
 */
async function ensureHome(current: Pages): Promise<void> {
  await current.onboarding.launchFresh(COLD_START);
  await current.onboarding.skipToLastSlide();
  await current.onboarding.finish();
  await current.shell.waitForTab('home', COLD_START);
}

/** Fresh process launch to the home shell being visible. */
async function measureColdStart(current: Pages): Promise<number> {
  const startedAt = performance.now();
  await current.shell.restart();
  await current.shell.waitForTab('home', COLD_START);
  return performance.now() - startedAt;
}

/** Tap a tab and wait until navigation commits (its selected state flips). */
async function measureTabSwitch(
  current: Pages,
  tab: ShellTab,
): Promise<number> {
  const startedAt = performance.now();
  await current.shell.tapTab(tab);
  await current.shell.expectTabSelected(tab, TAB_SWITCH);
  return performance.now() - startedAt;
}

test.beforeEach(async ({ app, device, screen }) => {
  pages = createPages({ app, device, screen });
  await ensureHome(pages);
});

test(
  'cold start and tab switches stay within the device budgets',
  { platforms: ['android'], tags: ['performance'], timeout: 300_000 },
  async ({ platform }) => {
    const budgets = loadPerformanceBudgets();

    const coldStartMs: number[] = [];
    for (let sample = 0; sample < budgets.samples; sample += 1) {
      coldStartMs.push(await measureColdStart(pages));
    }

    const tabSwitchMs: Record<string, number[]> = Object.fromEntries(
      TABS.map((tab) => [tab.name, []]),
    );
    for (let sample = 0; sample < budgets.samples; sample += 1) {
      for (const tab of TABS) {
        tabSwitchMs[tab.name].push(await measureTabSwitch(pages, tab.tab));
      }
    }

    const metrics = buildPerformanceMetrics({
      platform,
      coldStartMs,
      tabSwitchMs,
      budgets,
    });

    // Write before asserting: a red run keeps the numbers in the artifact.
    const metricsPath = writePerformanceMetrics(metrics);
    console.log(renderPerformanceMarkdown(metrics));
    console.log(`device performance metrics: ${metricsPath}`);

    expect(metrics.passed, metrics.failures.join('; ')).toBe(true);
  },
);
