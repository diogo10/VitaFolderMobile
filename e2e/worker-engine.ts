import type { EngineHandle, EngineInitInfo } from 'e2e/engine';

/**
 * Publishes the engine's 0-based `workerSlot` as the 1-based
 * `E2E_WORKER_INDEX` environment variable.
 *
 * The e2e fixtures do not expose the worker slot to a test, but the config and
 * the worker run in the same process, so a test can read this variable in its
 * body or hooks. `e2e/worker-accounts.ts` turns it into a credential name
 * (`worker-1`, `worker-2`).
 *
 * A Proxy rather than a hand-written wrapper: the mobile engine contributes
 * many optional members (fixtures, tools, doctor, prepare) and every one must
 * keep its identity and `this` binding.
 */
export function withWorkerIndex(engine: EngineHandle): EngineHandle {
  return new Proxy(engine, {
    get(target, property, receiver) {
      if (property === 'init') {
        return async (info: EngineInitInfo): Promise<void> => {
          process.env.E2E_WORKER_INDEX = String(info.workerSlot + 1);
          await target.init?.(info);
        };
      }

      const value = Reflect.get(target, property, receiver);
      return typeof value === 'function' ? value.bind(target) : value;
    },
  }) as EngineHandle;
}
