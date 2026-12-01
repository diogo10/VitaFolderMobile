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
 * A copy of the handle with `init` replaced, not a Proxy: `defineEngine`
 * returns a frozen handle, so its members (`observe`, `perform`, ...) are
 * non-writable, non-configurable own data properties. A Proxy `get` trap must
 * return exactly those values, and binding a function to give it `this` makes
 * a different function object, which throws the invariant error the CLI
 * reported:
 *
 *     'get' on proxy: property 'observe' is a read-only and non-configurable
 *     data property on the proxy target but the proxy did not return its
 *     actual value
 *
 * Spreading re-materializes every member (the brand symbol and `capabilities`
 * included, so the handle stays recognisable) with writable descriptors, which
 * lets `init` be overridden. `defineEngine` already binds each member to the
 * engine it describes, so the copy needs no `this` repair, and freezing again
 * keeps the handle as immutable as the contract promises.
 */
export function withWorkerIndex(engine: EngineHandle): EngineHandle {
  return Object.freeze({
    ...engine,
    async init(info: EngineInitInfo): Promise<void> {
      process.env.E2E_WORKER_INDEX = String(info.workerSlot + 1);
      await engine.init?.(info);
    },
  });
}
