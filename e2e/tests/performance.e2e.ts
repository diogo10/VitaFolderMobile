import { test } from '@e2e-dev/mobile';
import { expect } from 'e2e';
import type { App, Screen } from 'e2e';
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
 * Anchors are the bottom-bar semantics identifiers pinned by
 * `test/widget_test.dart` ("exposes the navigation semantics the device e2e
 * suite taps").
 */
const COLD_START = 30_000;
const TAB_SWITCH = 10_000;

const HOME_TAB = 'nav-home';

/** The destination tabs, ending back on Home so each sample starts there. */
const TABS = [
  { name: 'People', id: 'nav-people' },
  { name: 'Notes', id: 'nav-notes' },
  { name: 'Reminders', id: 'nav-reminders' },
  { name: 'Account', id: 'nav-account' },
  { name: 'Home', id: 'nav-home' },
] as const;

/**
 * Clears the install, completes onboarding and lands on the home shell. Every
 * sample after this starts from the same persisted state, so a restart
 * measures the shipped launch path rather than onboarding.
 */
async function ensureHome(app: App, screen: Screen): Promise<void> {
  await app.clearState();
  await app.open();

  await expect(screen.getByTestId('onboarding-slide-1')).toBeVisible({
    timeout: COLD_START,
  });
  await screen.getByTestId('onboarding-skip').tap();
  await expect(screen.getByTestId('onboarding-cta-finish')).toBeVisible();
  await screen.getByTestId('onboarding-cta-finish').tap();

  await expect(screen.getByTestId(HOME_TAB)).toBeVisible({
    timeout: COLD_START,
  });
}

/** Fresh process launch to the home shell being visible. */
async function measureColdStart(app: App, screen: Screen): Promise<number> {
  const startedAt = performance.now();
  await app.restart();
  await expect(screen.getByTestId(HOME_TAB)).toBeVisible({
    timeout: COLD_START,
  });
  return performance.now() - startedAt;
}

/** Tap a tab and wait until navigation commits (its selected state flips). */
async function measureTabSwitch(
  screen: Screen,
  tabId: string,
): Promise<number> {
  const startedAt = performance.now();
  await screen.getByTestId(tabId).tap();
  await expect(screen.getByTestId(tabId)).toBeSelected({
    timeout: TAB_SWITCH,
  });
  return performance.now() - startedAt;
}

test.beforeEach(async ({ app, screen }) => {
  await ensureHome(app, screen);
});

test(
  'cold start and tab switches stay within the device budgets',
  { platforms: ['android'], tags: ['performance'], timeout: 300_000 },
  async ({ app, platform, screen }) => {
    const budgets = loadPerformanceBudgets();

    const coldStartMs: number[] = [];
    for (let sample = 0; sample < budgets.samples; sample += 1) {
      coldStartMs.push(await measureColdStart(app, screen));
    }

    const tabSwitchMs: Record<string, number[]> = Object.fromEntries(
      TABS.map((tab) => [tab.name, []]),
    );
    for (let sample = 0; sample < budgets.samples; sample += 1) {
      for (const tab of TABS) {
        tabSwitchMs[tab.name].push(await measureTabSwitch(screen, tab.id));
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
