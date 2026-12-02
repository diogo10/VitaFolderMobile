import assert from 'node:assert/strict';
import test from 'node:test';
import {
  buildPerformanceMetrics,
  evaluatePerformance,
  loadPerformanceBudgets,
  median,
  parsePerformanceBudgets,
  parsePerformanceMetrics,
  performanceSummaryRows,
  renderPerformanceMarkdown,
  roundMillis,
  type PerformanceBudgets,
} from '../performance.ts';

const budgets: PerformanceBudgets = {
  coldStartMsMax: 12_000,
  tabSwitchMsMax: 2_000,
  samples: 5,
};

test('median sorts without mutating and averages the middle pair', () => {
  const even = [9, 1, 5, 3];
  assert.equal(median(even), 4);
  assert.deepEqual(even, [9, 1, 5, 3]);
  assert.equal(median([7]), 7);
  assert.equal(median([3, 1, 2]), 2);
  assert.throws(() => median([]), /at least one sample/);
});

test('roundMillis keeps one decimal', () => {
  assert.equal(roundMillis(12.34), 12.3);
  assert.equal(roundMillis(12.35), 12.4);
});

test('parsePerformanceBudgets reads the device keys and requires an integer sample count', () => {
  assert.deepEqual(
    parsePerformanceBudgets({
      device_cold_start_ms_max: 12_000,
      device_tab_switch_ms_max: 2_000,
      device_performance_samples: 5,
    }),
    budgets,
  );

  assert.throws(
    () =>
      parsePerformanceBudgets({
        device_cold_start_ms_max: 12_000,
        device_tab_switch_ms_max: 2_000,
        device_performance_samples: 2.5,
      }),
    /integer/,
  );
  assert.throws(
    () =>
      parsePerformanceBudgets({
        device_cold_start_ms_max: 12_000,
        device_performance_samples: 5,
      }),
    /device_tab_switch_ms_max/,
  );
  assert.throws(() => parsePerformanceBudgets([]), /must be an object/);
});

test('the committed budgets file parses', () => {
  const loaded = loadPerformanceBudgets();
  assert.ok(loaded.coldStartMsMax > 0);
  assert.ok(loaded.tabSwitchMsMax > 0);
  assert.ok(Number.isInteger(loaded.samples) && loaded.samples > 0);
});

test('evaluatePerformance reports every metric over budget', () => {
  const ok = evaluatePerformance(
    { coldStartMs: 4_000, tabSwitchByTabMs: { People: 600, Notes: 700 } },
    budgets,
  );
  assert.deepEqual(ok, { passed: true, failures: [] });

  const failed = evaluatePerformance(
    {
      coldStartMs: 13_000,
      tabSwitchByTabMs: { People: 2_100, Notes: 700 },
    },
    budgets,
  );
  assert.equal(failed.passed, false);
  assert.equal(failed.failures.length, 2);
  assert.match(failed.failures[0], /cold start median 13000 ms exceeds 12000 ms/);
  assert.match(failed.failures[1], /People tab-switch median 2100 ms exceeds 2000 ms/);
});

test('buildPerformanceMetrics takes medians per metric and per tab', () => {
  const metrics = buildPerformanceMetrics({
    platform: 'android',
    coldStartMs: [4_000, 5_000, 6_000, 7_000, 8_000],
    tabSwitchMs: {
      People: [400, 500, 600, 700, 800],
      Notes: [300, 300, 300, 300, 300],
    },
    budgets,
    generatedAt: '2026-12-02T00:00:00.000Z',
  });

  assert.equal(metrics.medians.coldStartMs, 6_000);
  assert.equal(metrics.medians.tabSwitchByTabMs.People, 600);
  assert.equal(metrics.medians.tabSwitchByTabMs.Notes, 300);
  assert.equal(metrics.medians.tabSwitchMs, 350);
  assert.equal(metrics.passed, true);
  assert.deepEqual(metrics.failures, []);
  assert.equal(metrics.samples, 5);
});

test('parsePerformanceMetrics round-trips the written document', () => {
  const metrics = buildPerformanceMetrics({
    platform: 'android',
    coldStartMs: [4_000, 4_100],
    tabSwitchMs: { Home: [500, 510] },
    budgets,
    generatedAt: '2026-12-02T00:00:00.000Z',
  });

  assert.deepEqual(
    parsePerformanceMetrics(JSON.parse(JSON.stringify(metrics))),
    metrics,
  );

  assert.throws(
    () => parsePerformanceMetrics({ ...metrics, passed: 'yes' }),
    /passed must be a boolean/,
  );
  assert.throws(
    () =>
      parsePerformanceMetrics({
        ...metrics,
        coldStartMs: [-1],
      }),
    /non-negative/,
  );
  assert.throws(
    () => parsePerformanceMetrics({ ...metrics, failures: [1] }),
    /list of strings/,
  );
});

test('renderPerformanceMarkdown shows every budget and the failure list', () => {
  const passing = buildPerformanceMetrics({
    platform: 'android',
    coldStartMs: [4_000],
    tabSwitchMs: { People: [600] },
    budgets,
    generatedAt: '2026-12-02T00:00:00.000Z',
  });
  const page = renderPerformanceMarkdown(passing);
  assert.match(page, /Cold start \(launch → home visible\) \| 4000 ms \| 12000 ms \| ✅/);
  assert.match(page, /Tab switch → People \| 600 ms \| 2000 ms \| ✅/);
  assert.match(page, /All device performance budgets hold\./);

  const failing = buildPerformanceMetrics({
    platform: 'android',
    coldStartMs: [13_000],
    tabSwitchMs: { People: [600] },
    budgets,
    generatedAt: '2026-12-02T00:00:00.000Z',
  });
  const redPage = renderPerformanceMarkdown(failing);
  assert.match(redPage, /Device performance budgets failed:/);
  assert.match(redPage, /- cold start median 13000 ms exceeds 12000 ms/);
});

test('performanceSummaryRows reports both medians', () => {
  const metrics = buildPerformanceMetrics({
    platform: 'android',
    coldStartMs: [4_000],
    tabSwitchMs: { People: [600] },
    budgets,
    generatedAt: '2026-12-02T00:00:00.000Z',
  });

  const rows = performanceSummaryRows(metrics);
  assert.equal(rows.length, 2);
  assert.equal(rows[0]?.label, 'Cold start median');
  assert.match(rows[0]?.text ?? '', /4000 ms \(budget 12000 ms\) ✅/);
  assert.equal(rows[1]?.label, 'Tab switch median');
  assert.match(rows[1]?.text ?? '', /600 ms \(budget 2000 ms\) ✅/);
});
