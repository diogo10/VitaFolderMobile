import assert from 'node:assert/strict';
import test from 'node:test';
import type { EngineHandle, EngineInitInfo } from 'e2e/engine';
import { withWorkerIndex } from '../worker-engine.ts';

/**
 * A stand-in for `defineEngine`'s handle: frozen, so each member is a
 * non-writable, non-configurable own data property, exactly what a Proxy `get`
 * trap cannot rebind (see worker-engine.ts).
 */
function fakeEngine(init: (info: EngineInitInfo) => Promise<void>): EngineHandle {
  return Object.freeze({
    name: 'fake',
    version: '1.0.0',
    spiVersion: 1,
    platform: 'android',
    observe: () => Promise.resolve(),
    perform: () => Promise.resolve(),
    init,
    capabilities: new Set(),
  }) as unknown as EngineHandle;
}

test('wrapping a frozen engine keeps every member and stays immutable', () => {
  const engine = fakeEngine(() => Promise.resolve());

  const wrapped = withWorkerIndex(engine);

  assert.notEqual(wrapped, engine);
  assert.equal(Object.isFrozen(wrapped), true);
  assert.equal(wrapped.observe, engine.observe);
  assert.equal(wrapped.perform, engine.perform);
  assert.equal(wrapped.name, engine.name);
  assert.equal(wrapped.capabilities, engine.capabilities);
});

test('init publishes the 1-based worker slot, then runs the engine init', async () => {
  const previous = process.env.E2E_WORKER_INDEX;
  const slots: number[] = [];
  const engine = fakeEngine(async (info) => {
    slots.push(info.workerSlot);
    // The variable is set before the engine boots, so a fixture a boot reads
    // it from already sees its own worker.
    assert.equal(process.env.E2E_WORKER_INDEX, String(info.workerSlot + 1));
  });

  try {
    const wrapped = withWorkerIndex(engine);
    await wrapped.init?.({ workerSlot: 0 } as EngineInitInfo);
    assert.equal(process.env.E2E_WORKER_INDEX, '1');
    await wrapped.init?.({ workerSlot: 1 } as EngineInitInfo);
    assert.equal(process.env.E2E_WORKER_INDEX, '2');
    assert.deepEqual(slots, [0, 1]);
  } finally {
    if (previous === undefined) delete process.env.E2E_WORKER_INDEX;
    else process.env.E2E_WORKER_INDEX = previous;
  }
});
