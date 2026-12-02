import type { E2EConfig } from 'e2e';
import { mobile } from '@e2e-dev/mobile';
import { performanceReporter } from './performance-reporter.ts';
import { selectiveTests } from './selective-tests.ts';
import {
  availableWorkers,
  workerEmail,
  workerPassword,
} from './worker-accounts.ts';
import { withWorkerIndex } from './worker-engine.ts';

// The installed build: `applicationId` in android/app/build.gradle.kts and
// `PRODUCT_BUNDLE_IDENTIFIER` in ios/Runner.xcodeproj. The suite never builds
// the app; it drives whatever is installed under this id.
//
// Builds must carry `--dart-define=E2E_MODE=true` (see
// `.agents/plans/e2e-onboarding.md`): it drops the infinite onboarding hero
// animations and page transitions, which otherwise race every snapshot and can
// wedge the iOS automation runner. Persistence, routing and validation are
// identical to a shipped build.
const app = {
  bundleId: 'com.housemira.app',
  // main.dart requests notification permission in a post-frame callback, so a
  // fresh install raises the system dialog on top of onboarding and every tap
  // lands on the dialog. Permissions are applied before launch, so granting up
  // front means no prompt. `deny` is not enough on Android: it revokes, and the
  // OS asks again.
  permissions: { notifications: 'grant' as const },
};

// CI boots two emulators and exports their serials, so the engine's pool has
// one device per worker slot. Locally the variable can stay unset: the engine
// then uses whatever booted device it finds (and with one device the pool caps
// the target at one worker, whatever `workers` says).
const devices = (process.env.E2E_DEVICES ?? '')
  .split(',')
  .map((device) => device.trim())
  .filter((device) => device !== '');

const androidEngine = withWorkerIndex(
  mobile({
    platform: 'android',
    ...(devices.length > 0 ? { device: devices } : {}),
  }),
);

// One credential per seeded worker account. e2e/seed-workers.mjs creates
// `worker-1` and `worker-2` in the dedicated project, each in its own family,
// so parallel browser/device workers never share note rows. The `credentials`
// block is omitted entirely when no login is configured (onboarding-only
// local/fork runs), and login.e2e.ts skips its credential tests with a reason.
const credentials = Object.fromEntries(
  availableWorkers().map((worker) => [
    `worker-${worker}`,
    { username: workerEmail(worker), password: workerPassword(worker) },
  ]),
);

export default {
  targets: [
    { name: 'android', engine: androidEngine, app },
    // Enabled by phase 3 of the plan; harmless until then because a run only
    // touches the targets it is asked for with --target.
    {
      name: 'ios',
      engine: withWorkerIndex(mobile({ platform: 'ios' })),
      app,
    },
  ],
  // Two emulators, two workers, one account/family per worker. A run with a
  // single booted device is capped to one worker by the mobile engine.
  workers: 2,
  // `list` for the terminal; the performance reporter turns the benchmark's
  // metrics file into `.e2e/performance.md` and summary rows. CI passes
  // `--reporter list,junit`, which replaces the built-in ids only, so the
  // reporter object survives and the numbers land in the uploaded artifact.
  reporters: ['list', performanceReporter],
  // Applied only when the run passes `--changed-since` (filtered runs). The
  // nightly and manual runs pass no flag and execute the full suite.
  filters: [selectiveTests],
  ...(Object.keys(credentials).length > 0 ? { credentials } : {}),
} satisfies E2EConfig;
