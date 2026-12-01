#!/usr/bin/env node
/**
 * Seeds the dedicated e2e project with one account and one family per worker.
 *
 * A `workers: 2` run drives two devices at once. If both workers signed in as
 * the same account they would share a family, and the notes suite would create,
 * edit and delete rows underneath its sibling. This script gives worker `n` its
 * own account and its own family, so the suites are isolated:
 *
 *   worker 1 -> <base>+worker-1@host  -> "E2E worker 1 family"
 *   worker 2 -> <base>+worker-2@host  -> "E2E worker 2 family"
 *
 * It is idempotent: an existing account is kept (its password and profile are
 * refreshed) and its family/membership is reused. It never prints a password.
 *
 * Requires the dedicated project (never prod):
 *   SUPABASE_URL_E2E, SUPABASE_SERVICE_ROLE_KEY_E2E
 *   E2E_LOGIN_EMAIL, E2E_LOGIN_PASSWORD (or explicit E2E_WORKER_<n>_* values)
 *   E2E_WORKER_COUNT (default 1; CI sets 2 after enabling the dedicated project)
 *
 * Usage:
 *   SUPABASE_URL_E2E=... SUPABASE_SERVICE_ROLE_KEY_E2E=... \
 *   E2E_LOGIN_EMAIL=e2e@example.test E2E_LOGIN_PASSWORD=... \
 *   E2E_WORKER_COUNT=2 node e2e/seed-workers.mjs
 */

const url = (process.env.SUPABASE_URL_E2E ?? '').replace(/\/+$/, '');
const serviceRoleKey = process.env.SUPABASE_SERVICE_ROLE_KEY_E2E ?? '';

if (url === '') {
  fail('SUPABASE_URL_E2E is required; seeding must target the dedicated e2e project.');
}
if (serviceRoleKey === '') {
  fail('SUPABASE_SERVICE_ROLE_KEY_E2E is required to provision e2e accounts.');
}

const workerCount = positiveInteger(process.env.E2E_WORKER_COUNT, 1);

function fail(message) {
  console.error(`seed-workers: ${message}`);
  process.exit(1);
}

function positiveInteger(raw, fallback) {
  const parsed = Number.parseInt(raw ?? '', 10);
  if (!Number.isInteger(parsed) || parsed < 1) return fallback;
  return parsed;
}

function plusAddress(email, tag) {
  const at = email.lastIndexOf('@');
  if (at <= 0 || at === email.length - 1) return email;
  return `${email.slice(0, at)}+${tag}${email.slice(at)}`;
}

function workerEmail(worker) {
  const explicit = (process.env[`E2E_WORKER_${worker}_LOGIN_EMAIL`] ?? '').trim();
  if (explicit !== '') return explicit;

  const base = (process.env.E2E_LOGIN_EMAIL ?? '').trim();
  if (base === '') return '';
  if (workerCount === 1) return base;
  return plusAddress(base, `worker-${worker}`);
}

function workerPassword(worker) {
  return (
    process.env[`E2E_WORKER_${worker}_LOGIN_PASSWORD`] ??
    process.env.E2E_WORKER_LOGIN_PASSWORD ??
    process.env.E2E_LOGIN_PASSWORD ??
    ''
  );
}

async function request(path, { method = 'GET', body, prefer } = {}) {
  const headers = {
    apikey: serviceRoleKey,
    Authorization: `Bearer ${serviceRoleKey}`,
    Accept: 'application/json',
  };
  if (body !== undefined) headers['Content-Type'] = 'application/json';
  if (prefer !== undefined) headers.Prefer = prefer;

  const response = await fetch(`${url}${path}`, {
    method,
    headers,
    body: body === undefined ? undefined : JSON.stringify(body),
    signal: AbortSignal.timeout(30_000),
  });
  const text = await response.text();
  if (!response.ok) {
    const error = new Error(
      `${method} ${path} -> ${response.status} ${text.slice(0, 300)}`,
    );
    error.status = response.status;
    throw error;
  }
  return text === '' ? null : JSON.parse(text);
}

async function findUserByEmail(email) {
  for (let page = 1; page <= 100; page += 1) {
    const payload = await request(
      `/auth/v1/admin/users?page=${page}&per_page=1000`,
    );
    const users = Array.isArray(payload) ? payload : (payload?.users ?? []);
    const found = users.find(
      (user) => (user.email ?? '').toLowerCase() === email.toLowerCase(),
    );
    if (found !== undefined) return found;
    if (users.length < 1000) return null;
  }
  throw new Error('more than 100000 auth users; refusing to scan further');
}

async function ensureUser(email, password, worker) {
  const metadata = { full_name: `E2E worker ${worker}` };
  try {
    const created = await request('/auth/v1/admin/users', {
      method: 'POST',
      body: {
        email,
        password,
        email_confirm: true,
        user_metadata: metadata,
      },
    });
    return created?.user ?? created;
  } catch (error) {
    const alreadyExists =
      error?.status === 422 ||
      error?.status === 409 ||
      /already|exists|registered/i.test(
        error instanceof Error ? error.message : '',
      );
    if (!alreadyExists) throw error;
    const existing = await findUserByEmail(email);
    if (existing === null) {
      throw new Error(
        `account ${email} already exists but could not be listed; check the service-role key`,
      );
    }
    const updated = await request(`/auth/v1/admin/users/${existing.id}`, {
      method: 'PUT',
      body: {
        password,
        email_confirm: true,
        user_metadata: metadata,
      },
    });
    return updated?.user ?? updated;
  }
}

async function ensureProfile(user, email, worker) {
  await request('/rest/v1/profiles?on_conflict=id', {
    method: 'POST',
    body: {
      id: user.id,
      email,
      full_name: `E2E worker ${worker}`,
    },
    prefer: 'resolution=merge-duplicates,return=minimal',
  });
}

async function ensureFamily(user, worker) {
  const name = `E2E worker ${worker} family`;
  const existing = await request(
    `/rest/v1/families?select=id,name&created_by=eq.${encodeURIComponent(user.id)}`,
  );
  if (Array.isArray(existing) && existing.length > 0) {
    const family = existing[0];
    if (family.name !== name) {
      await request(`/rest/v1/families?id=eq.${encodeURIComponent(family.id)}`, {
        method: 'PATCH',
        body: { name },
        prefer: 'return=minimal',
      });
      family.name = name;
    }
    return family;
  }

  const created = await request('/rest/v1/families?select=id,name', {
    method: 'POST',
    body: {
      name,
      created_by: user.id,
      country_code: 'PT',
      // A canonical six-character code; only the e2e project holds these.
      invite_code: `E2EW${String(worker % 100).padStart(2, '0')}`,
    },
    prefer: 'return=representation',
  });
  return created[0];
}

async function ensureMembership(family, user) {
  // The app resolves a single family with `.single()`; a dedicated e2e account
  // that somehow joined a second family would break every notes test. Keep the
  // seeded family as the only membership.
  await request(
    `/rest/v1/family_memberships?user_id=eq.${encodeURIComponent(user.id)}&family_id=neq.${encodeURIComponent(family.id)}`,
    { method: 'DELETE', prefer: 'return=minimal' },
  );
  await request('/rest/v1/family_memberships?on_conflict=family_id,user_id', {
    method: 'POST',
    body: {
      family_id: family.id,
      user_id: user.id,
      role: 'owner',
    },
    prefer: 'resolution=merge-duplicates,return=minimal',
  });
}

for (let worker = 1; worker <= workerCount; worker += 1) {
  const email = workerEmail(worker);
  const password = workerPassword(worker);
  if (email === '') {
    fail(
      `no email for worker ${worker}; set E2E_WORKER_${worker}_LOGIN_EMAIL or E2E_LOGIN_EMAIL`,
    );
  }
  if (password.length < 6) {
    fail(
      `no password (at least 6 characters) for worker ${worker}; set E2E_WORKER_LOGIN_PASSWORD or E2E_WORKER_${worker}_LOGIN_PASSWORD`,
    );
  }

  const user = await ensureUser(email, password, worker);
  if (!user?.id) fail(`auth returned no user id for worker ${worker}`);

  await ensureProfile(user, email, worker);
  const family = await ensureFamily(user, worker);
  await ensureMembership(family, user);

  console.log(
    `worker ${worker}: account ${email} and family "${family.name}" are ready`,
  );
}

console.log(`seed-workers: ${workerCount} worker account(s) ready`);
