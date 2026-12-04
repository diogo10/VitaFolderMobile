import assert from 'node:assert/strict';
import test from 'node:test';
import {
  cleanupRunData,
  createFamily,
  createNote,
  createReminder,
} from '../support/data.ts';
import {
  RUN_PREFIX,
  runPattern,
  scopedName,
} from '../support/naming.ts';

/**
 * Unit tests for the data fixture's non-device half.
 *
 * They pin the two contracts a device run cannot cheaply prove on every pull
 * request: every name carries the per-run prefix, and the admin sweep targets
 * exactly those rows with the service-role key.
 */

interface Call {
  readonly url: string;
  readonly init: RequestInit;
}

type Handler = (call: Call) => Response;

function jsonResponse(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}

/**
 * Runs `body` with the dedicated-project env vars and a fake `fetch`, then
 * restores both even when the body throws.
 */
async function withAdminApi<T>(
  handler: Handler,
  body: (calls: Call[]) => Promise<T>,
): Promise<T> {
  const savedUrl = process.env.SUPABASE_URL_E2E;
  const savedKey = process.env.SUPABASE_SERVICE_ROLE_KEY_E2E;
  const savedFetch = globalThis.fetch;

  process.env.SUPABASE_URL_E2E = 'https://e2e.example.test';
  process.env.SUPABASE_SERVICE_ROLE_KEY_E2E = 'service-role-key';

  const calls: Call[] = [];
  globalThis.fetch = (async (input, init) => {
    const call = { url: String(input), init: init ?? {} };
    calls.push(call);
    return handler(call);
  }) as typeof fetch;

  try {
    return await body(calls);
  } finally {
    globalThis.fetch = savedFetch;
    if (savedUrl === undefined) delete process.env.SUPABASE_URL_E2E;
    else process.env.SUPABASE_URL_E2E = savedUrl;
    if (savedKey === undefined) delete process.env.SUPABASE_SERVICE_ROLE_KEY_E2E;
    else process.env.SUPABASE_SERVICE_ROLE_KEY_E2E = savedKey;
  }
}

test('every name is scoped to this run', () => {
  assert.match(RUN_PREFIX, /^e2e-[a-z0-9]+-$/);
  assert.equal(scopedName('note-create'), `${RUN_PREFIX}note-create`);
  assert.equal(runPattern().test(`some text ${scopedName('x')}`), true);
  assert.equal(runPattern().test('e2e-another-run-note-create'), false);
});

test('cleanupRunData is a no-op without the dedicated project', async () => {
  const savedUrl = process.env.SUPABASE_URL_E2E;
  const savedKey = process.env.SUPABASE_SERVICE_ROLE_KEY_E2E;
  delete process.env.SUPABASE_URL_E2E;
  delete process.env.SUPABASE_SERVICE_ROLE_KEY_E2E;
  try {
    assert.deepEqual(await cleanupRunData(), {
      notes: 0,
      reminders: 0,
      families: 0,
    });
  } finally {
    if (savedUrl === undefined) delete process.env.SUPABASE_URL_E2E;
    else process.env.SUPABASE_URL_E2E = savedUrl;
    if (savedKey === undefined) delete process.env.SUPABASE_SERVICE_ROLE_KEY_E2E;
    else process.env.SUPABASE_SERVICE_ROLE_KEY_E2E = savedKey;
  }
});

test('cleanupRunData deletes this run rows through the admin API', async () => {
  await withAdminApi(
    () => jsonResponse([]),
    async (calls) => {
      assert.deepEqual(await cleanupRunData(), {
        notes: 0,
        reminders: 0,
        families: 0,
      });

      assert.equal(calls.length, 3);
      assert.match(calls[0].url, /\/rest\/v1\/notes\?select=id&title=like\./);
      assert.match(
        calls[1].url,
        /\/rest\/v1\/reminders\?select=id&title=like\./,
      );
      assert.match(calls[2].url, /\/rest\/v1\/families\?select=id&name=like\./);

      for (const call of calls) {
        assert.equal(call.init.method, 'DELETE');
        assert.equal(
          (call.init.headers as Record<string, string>).apikey,
          'service-role-key',
        );
        assert.match(call.url, new RegExp(RUN_PREFIX));
      }
    },
  );
});

test('createNote posts a run-scoped title', async () => {
  await withAdminApi(
    () => jsonResponse([{ id: 'note-1', title: scopedName('note-seed') }]),
    async (calls) => {
      const note = await createNote({
        familyId: 'family-1',
        createdBy: 'user-1',
        label: 'note-seed',
        content: 'body',
      });

      assert.equal(note.id, 'note-1');
      assert.equal(calls.length, 1);
      assert.match(calls[0].url, /\/rest\/v1\/notes\?select=id,title$/);
      const body = JSON.parse(String(calls[0].init.body)) as Record<
        string,
        unknown
      >;
      assert.equal(body.title, scopedName('note-seed'));
      assert.equal(body.family_id, 'family-1');
      assert.equal(body.created_by, 'user-1');
      assert.equal(body.content, 'body');
    },
  );
});

test('createReminder posts a run-scoped title', async () => {
  await withAdminApi(
    () =>
      jsonResponse([
        { id: 'reminder-1', title: scopedName('reminder-seed') },
      ]),
    async (calls) => {
      const reminder = await createReminder({
        familyId: 'family-1',
        createdBy: 'user-1',
        label: 'reminder-seed',
        type: 'chores',
      });

      assert.equal(reminder.id, 'reminder-1');
      const body = JSON.parse(String(calls[0].init.body)) as Record<
        string,
        unknown
      >;
      assert.equal(body.title, scopedName('reminder-seed'));
      assert.equal(body.type, 'chores');
      assert.equal(body.status, 'pending');
    },
  );
});

test('createFamily scopes the name and makes the owner a member', async () => {
  await withAdminApi(
    (call) => {
      if (call.url.includes('/rest/v1/families?')) {
        return jsonResponse([{ id: 'family-1', name: scopedName('family') }]);
      }
      if (call.url.includes('/rest/v1/family_memberships')) {
        return new Response('', { status: 201 });
      }
      throw new Error(`unexpected admin call: ${call.url}`);
    },
    async (calls) => {
      const family = await createFamily({
        ownerId: 'user-1',
        label: 'family',
      });

      assert.equal(family.id, 'family-1');
      assert.equal(calls.length, 2);

      const familyBody = JSON.parse(String(calls[0].init.body)) as Record<
        string,
        unknown
      >;
      assert.equal(familyBody.name, scopedName('family'));
      assert.equal(familyBody.created_by, 'user-1');

      const membershipBody = JSON.parse(
        String(calls[1].init.body),
      ) as Record<string, unknown>;
      assert.deepEqual(membershipBody, {
        family_id: 'family-1',
        user_id: 'user-1',
        role: 'owner',
      });
    },
  );
});
