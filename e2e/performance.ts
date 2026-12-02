import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { resolve } from 'node:path';

/**
 * Device performance benchmark plumbing.
 *
 * `tests/performance.e2e.ts` measures cold-start and tab-switch latency on an
 * installed build, and this module turns the raw samples into the medians the
 * budgets are compared against. The same module is used by the reporter
 * (`performance-reporter.ts`) and by `unit/performance.test.ts`, so the
 * thresholds in `tool/performance_budgets.json` have one parser and one
 * evaluation path.
 */

/** The device budgets read from `tool/performance_budgets.json`. */
export interface PerformanceBudgets {
  /** Maximum median cold-start latency, launch to home visible, in ms. */
  readonly coldStartMsMax: number;
  /** Maximum median tab-switch transition, tap to selected, in ms. */
  readonly tabSwitchMsMax: number;
  /** How many samples each metric takes before the median is computed. */
  readonly samples: number;
}

/** One measured transition per destination tab. */
export type TabSwitchSamples = Readonly<Record<string, readonly number[]>>;

/** The JSON document written to `.e2e/performance-metrics.json`. */
export interface PerformanceMetrics {
  readonly generatedAt: string;
  readonly platform: string;
  readonly samples: number;
  readonly coldStartMs: readonly number[];
  readonly tabSwitchMs: TabSwitchSamples;
  readonly medians: {
    readonly coldStartMs: number;
    /** Median across every tab-switch sample. */
    readonly tabSwitchMs: number;
    /** Median per destination tab. */
    readonly tabSwitchByTabMs: Readonly<Record<string, number>>;
  };
  readonly budgets: PerformanceBudgets;
  readonly passed: boolean;
  readonly failures: readonly string[];
}

export interface PerformanceEvaluation {
  readonly passed: boolean;
  readonly failures: readonly string[];
}

function asRecord(value: unknown, what: string): Record<string, unknown> {
  if (typeof value !== 'object' || value === null || Array.isArray(value)) {
    throw new Error(`${what} must be an object`);
  }
  return value as Record<string, unknown>;
}

function asPositiveNumber(value: unknown, what: string): number {
  if (typeof value !== 'number' || !Number.isFinite(value) || value <= 0) {
    throw new Error(`${what} must be a positive finite number`);
  }
  return value;
}

function asNonNegativeNumber(value: unknown, what: string): number {
  if (typeof value !== 'number' || !Number.isFinite(value) || value < 0) {
    throw new Error(`${what} must be a non-negative finite number`);
  }
  return value;
}

function asNonEmptyString(value: unknown, what: string): string {
  if (typeof value !== 'string' || value.trim() === '') {
    throw new Error(`${what} must be a non-empty string`);
  }
  return value;
}

function asNumberArray(value: unknown, what: string): number[] {
  if (!Array.isArray(value) || value.length === 0) {
    throw new Error(`${what} must be a non-empty array of numbers`);
  }
  return value.map((sample, index) =>
    asNonNegativeNumber(sample, `${what}[${index}]`),
  );
}

/** Parses and validates the device budget keys. */
export function parsePerformanceBudgets(raw: unknown): PerformanceBudgets {
  const budgets = asRecord(raw, 'performance budgets');
  const samples = asPositiveNumber(
    budgets['device_performance_samples'],
    'device_performance_samples',
  );
  if (!Number.isInteger(samples)) {
    throw new Error('device_performance_samples must be an integer');
  }
  return {
    coldStartMsMax: asPositiveNumber(
      budgets['device_cold_start_ms_max'],
      'device_cold_start_ms_max',
    ),
    tabSwitchMsMax: asPositiveNumber(
      budgets['device_tab_switch_ms_max'],
      'device_tab_switch_ms_max',
    ),
    samples,
  };
}

/** Loads the device budgets from `tool/performance_budgets.json`. */
export function loadPerformanceBudgets(
  rootDir: string = resolve(import.meta.dirname, '..'),
): PerformanceBudgets {
  const path = resolve(rootDir, 'tool', 'performance_budgets.json');
  return parsePerformanceBudgets(JSON.parse(readFileSync(path, 'utf8')));
}

/** Median of the samples, without mutating the input. */
export function median(values: readonly number[]): number {
  if (values.length === 0) {
    throw new Error('median needs at least one sample');
  }
  const sorted = [...values].sort((a, b) => a - b);
  const middle = Math.floor(sorted.length / 2);
  return sorted.length % 2 === 0
    ? (sorted[middle - 1] + sorted[middle]) / 2
    : sorted[middle];
}

/** Keeps the report readable while preserving sub-millisecond precision. */
export function roundMillis(value: number): number {
  return Math.round(value * 10) / 10;
}

/** Compares the median metrics against the budgets. */
export function evaluatePerformance(
  medians: {
    readonly coldStartMs: number;
    readonly tabSwitchByTabMs: Readonly<Record<string, number>>;
  },
  budgets: PerformanceBudgets,
): PerformanceEvaluation {
  const failures: string[] = [];

  if (medians.coldStartMs > budgets.coldStartMsMax) {
    failures.push(
      `cold start median ${roundMillis(medians.coldStartMs)} ms exceeds ` +
        `${budgets.coldStartMsMax} ms`,
    );
  }

  for (const [tab, value] of Object.entries(medians.tabSwitchByTabMs)) {
    if (value > budgets.tabSwitchMsMax) {
      failures.push(
        `${tab} tab-switch median ${roundMillis(value)} ms exceeds ` +
          `${budgets.tabSwitchMsMax} ms`,
      );
    }
  }

  return { passed: failures.length === 0, failures };
}

/** Builds the report document from raw samples and the loaded budgets. */
export function buildPerformanceMetrics(input: {
  readonly platform: string;
  readonly coldStartMs: readonly number[];
  readonly tabSwitchMs: TabSwitchSamples;
  readonly budgets: PerformanceBudgets;
  readonly generatedAt?: string;
}): PerformanceMetrics {
  const tabSwitchByTabMs = Object.fromEntries(
    Object.entries(input.tabSwitchMs).map(([tab, samples]) => [
      tab,
      roundMillis(median(samples)),
    ]),
  );
  const everyTabSwitchSample = Object.values(input.tabSwitchMs).flat();
  const medians = {
    coldStartMs: roundMillis(median(input.coldStartMs)),
    tabSwitchMs: roundMillis(median(everyTabSwitchSample)),
    tabSwitchByTabMs,
  };
  const evaluation = evaluatePerformance(medians, input.budgets);

  return {
    generatedAt: input.generatedAt ?? new Date().toISOString(),
    platform: input.platform,
    samples: input.budgets.samples,
    coldStartMs: input.coldStartMs.map(roundMillis),
    tabSwitchMs: Object.fromEntries(
      Object.entries(input.tabSwitchMs).map(([tab, samples]) => [
        tab,
        samples.map(roundMillis),
      ]),
    ),
    medians,
    budgets: input.budgets,
    passed: evaluation.passed,
    failures: evaluation.failures,
  };
}

/** Parses the budgets as they are serialized inside the metrics document. */
function parseSerializedBudgets(raw: unknown): PerformanceBudgets {
  const budgets = asRecord(raw, 'performance metrics budgets');
  const samples = asPositiveNumber(
    budgets['samples'],
    'performance metrics budgets.samples',
  );
  if (!Number.isInteger(samples)) {
    throw new Error('performance metrics budgets.samples must be an integer');
  }
  return {
    coldStartMsMax: asPositiveNumber(
      budgets['coldStartMsMax'],
      'performance metrics budgets.coldStartMsMax',
    ),
    tabSwitchMsMax: asPositiveNumber(
      budgets['tabSwitchMsMax'],
      'performance metrics budgets.tabSwitchMsMax',
    ),
    samples,
  };
}

/** Parses the report document the reporter reads after the run. */
export function parsePerformanceMetrics(raw: unknown): PerformanceMetrics {
  const metrics = asRecord(raw, 'performance metrics');
  const medians = asRecord(metrics['medians'], 'performance metrics medians');
  const budgets = parseSerializedBudgets(metrics['budgets']);
  const tabSwitchByTabMs = asRecord(
    medians['tabSwitchByTabMs'],
    'performance metrics medians.tabSwitchByTabMs',
  );
  const failures = metrics['failures'];
  if (!Array.isArray(failures) || failures.some((failure) => typeof failure !== 'string')) {
    throw new Error('performance metrics failures must be a list of strings');
  }
  if (typeof metrics['passed'] !== 'boolean') {
    throw new Error('performance metrics passed must be a boolean');
  }

  return {
    generatedAt: asNonEmptyString(
      metrics['generatedAt'],
      'performance metrics generatedAt',
    ),
    platform: asNonEmptyString(
      metrics['platform'],
      'performance metrics platform',
    ),
    samples: asPositiveNumber(
      metrics['samples'],
      'performance metrics samples',
    ),
    coldStartMs: asNumberArray(
      metrics['coldStartMs'],
      'performance metrics coldStartMs',
    ),
    tabSwitchMs: Object.fromEntries(
      Object.entries(
        asRecord(metrics['tabSwitchMs'], 'performance metrics tabSwitchMs'),
      ).map(([tab, samples]) => [
        tab,
        asNumberArray(samples, `performance metrics tabSwitchMs.${tab}`),
      ]),
    ),
    medians: {
      coldStartMs: asNonNegativeNumber(
        medians['coldStartMs'],
        'performance metrics medians.coldStartMs',
      ),
      tabSwitchMs: asNonNegativeNumber(
        medians['tabSwitchMs'],
        'performance metrics medians.tabSwitchMs',
      ),
      tabSwitchByTabMs: Object.fromEntries(
        Object.entries(tabSwitchByTabMs).map(([tab, value]) => [
          tab,
          asNonNegativeNumber(
            value,
            `performance metrics medians.tabSwitchByTabMs.${tab}`,
          ),
        ]),
      ),
    },
    budgets,
    passed: metrics['passed'],
    failures,
  };
}

function status(passed: boolean): string {
  return passed ? '✅' : '❌';
}

/** Human-readable report written to `.e2e/performance.md`. */
export function renderPerformanceMarkdown(metrics: PerformanceMetrics): string {
  const rows: { label: string; value: number; budget: number }[] = [
    {
      label: 'Cold start (launch → home visible)',
      value: metrics.medians.coldStartMs,
      budget: metrics.budgets.coldStartMsMax,
    },
    ...Object.entries(metrics.medians.tabSwitchByTabMs).map(([tab, value]) => ({
      label: `Tab switch → ${tab}`,
      value,
      budget: metrics.budgets.tabSwitchMsMax,
    })),
  ];

  return [
    '## Device performance benchmark',
    '',
    `Platform: ${metrics.platform} · ` +
      `${metrics.samples} samples per metric · medians absorb emulator variance`,
    '',
    '| Metric | Median | Budget | Status |',
    '| --- | --- | --- | --- |',
    ...rows.map(
      ({ label, value, budget }) =>
        `| ${label} | ${roundMillis(value)} ms | ${budget} ms | ${status(value <= budget)} |`,
    ),
    '',
    ...(metrics.passed
      ? ['All device performance budgets hold.']
      : [
          '**Device performance budgets failed:**',
          '',
          ...metrics.failures.map((failure) => `- ${failure}`),
        ]),
    '',
    `Generated: ${metrics.generatedAt}`,
    '',
  ].join('\n');
}

/** Summary rows shown by the interactive reporter. */
export function performanceSummaryRows(
  metrics: PerformanceMetrics,
): { label: string; text: string }[] {
  return [
    {
      label: 'Cold start median',
      text:
        `${metrics.medians.coldStartMs} ms ` +
        `(budget ${metrics.budgets.coldStartMsMax} ms) ` +
        status(metrics.medians.coldStartMs <= metrics.budgets.coldStartMsMax),
    },
    {
      label: 'Tab switch median',
      text:
        `${metrics.medians.tabSwitchMs} ms ` +
        `(budget ${metrics.budgets.tabSwitchMsMax} ms) ` +
        status(metrics.medians.tabSwitchMs <= metrics.budgets.tabSwitchMsMax),
    },
  ];
}

/** Writes the report document beside the e2e report files. */
export function writePerformanceMetrics(
  metrics: PerformanceMetrics,
  outputDir: string = resolve(import.meta.dirname, '.e2e'),
): string {
  mkdirSync(outputDir, { recursive: true });
  const path = resolve(outputDir, 'performance-metrics.json');
  writeFileSync(path, `${JSON.stringify(metrics, null, 2)}\n`, 'utf8');
  return path;
}
