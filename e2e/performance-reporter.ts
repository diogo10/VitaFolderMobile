import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import type { Reporter, ReporterSummary } from 'e2e';
import {
  parsePerformanceMetrics,
  performanceSummaryRows,
  renderPerformanceMarkdown,
  type PerformanceMetrics,
} from './performance.ts';

/**
 * Publishes the device performance benchmark in the e2e report.
 *
 * `tests/performance.e2e.ts` writes `.e2e/performance-metrics.json` before it
 * asserts the budgets, so the numbers survive a red run. This reporter turns
 * that document into `.e2e/performance.md` beside `report.json` and
 * `junit.xml` (both uploaded with the artifact) and into summary rows the
 * `list` reporter prints under the run summary.
 *
 * The benchmark writes into the default `.e2e` output directory. A run that
 * overrides `output` would need this constant updated in one place, which is
 * why the repo keeps the default.
 */
const OUTPUT_DIR = '.e2e';
const METRICS_FILE = 'performance-metrics.json';
const REPORT_FILE = 'performance.md';

function loadMetrics(projectRoot: string): PerformanceMetrics | null {
  const path = resolve(projectRoot, OUTPUT_DIR, METRICS_FILE);
  if (!existsSync(path)) return null;
  try {
    return parsePerformanceMetrics(JSON.parse(readFileSync(path, 'utf8')));
  } catch (error) {
    // A malformed metrics file must not fail a run whose tests already have a
    // verdict. Say why the report is missing instead.
    console.error(
      `performance reporter: cannot read ${path}: ${
        error instanceof Error ? error.message : String(error)
      }`,
    );
    return null;
  }
}

export const performanceReporter: Reporter = {
  name: 'performance',
  async onRunFinished(run): Promise<ReporterSummary | void> {
    const metrics = loadMetrics(run.projectRoot);
    if (metrics === null) return;

    const path = resolve(run.projectRoot, OUTPUT_DIR, REPORT_FILE);
    try {
      mkdirSync(dirname(path), { recursive: true });
      writeFileSync(path, renderPerformanceMarkdown(metrics), 'utf8');
    } catch (error) {
      console.error(
        `performance reporter: cannot write ${path}: ${
          error instanceof Error ? error.message : String(error)
        }`,
      );
      return performanceSummaryRows(metrics);
    }

    return [
      { label: 'Performance', text: `${OUTPUT_DIR}/${REPORT_FILE}` },
      ...performanceSummaryRows(metrics),
    ];
  },
};
