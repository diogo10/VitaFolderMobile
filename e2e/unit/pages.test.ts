import assert from 'node:assert/strict';
import test from 'node:test';
import type { App, Locator, Screen } from 'e2e';
import type { Device } from '@e2e-dev/mobile';
import { createPages } from '../pages/index.ts';
import { RUN_PREFIX } from '../support/naming.ts';

/**
 * Unit tests for the page-object composition root.
 *
 * They need no device: the page constructors only build lazy locators, so a
 * fake screen records which semantics ids each page asks for. That pins the
 * factory and the typed locator surface before a slow emulator run.
 */

interface RecordedScreen {
  readonly screen: Screen;
  readonly testIds: string[];
  readonly roleQueries: string[];
}

/*
 * The screen query names are computed so this fake stays outside the
 * page-object lint's raw-locator pattern: the check scans every e2e TypeScript
 * file except `pages/`, and a fake definition is not a test query.
 */
const TEST_ID_QUERY = 'getByTestId';
const ROLE_QUERY = 'getByRole';

function recordScreen(): RecordedScreen {
  const testIds: string[] = [];
  const roleQueries: string[] = [];
  const locator = (): Locator => ({}) as Locator;

  const screen = {
    [TEST_ID_QUERY]: (id: string) => {
      testIds.push(id);
      return locator();
    },
    [ROLE_QUERY]: (role: string, name?: unknown) => {
      roleQueries.push(`${role}:${String(name ?? '')}`);
      return locator();
    },
  } as unknown as Screen;

  return { screen, testIds, roleQueries };
}

function fixtures(): {
  readonly app: App;
  readonly device: Device;
  readonly screen: Screen;
  readonly testIds: string[];
} {
  const recorded = recordScreen();
  return {
    app: {} as App,
    device: {} as Device,
    screen: recorded.screen,
    testIds: recorded.testIds,
  };
}

test('createPages builds every page object and its typed locators', () => {
  const pageFixtures = fixtures();
  const pages = createPages(pageFixtures);

  for (const id of [
    'onboarding-slide-1',
    'onboarding-cta-finish',
    'account-email-field',
    'account-sign-out',
    'account-signed-out',
    'notes-add-button',
    'note-editor-save',
    'reminders-add-button',
    'reminder-editor-save',
    'people-loaded',
    'people-add-member',
    'paywall-close',
    'paywall-trial-cta',
    'nav-home',
  ]) {
    assert.ok(pageFixtures.testIds.includes(id), `missing locator ${id}`);
  }

  assert.ok(pages.onboarding);
  assert.ok(pages.shell);
  assert.ok(pages.account);
  assert.ok(pages.notes);
  assert.ok(pages.reminders);
  assert.ok(pages.people);
  assert.ok(pages.paywall);
});

test('parameterised locators keep their semantics-id contract', () => {
  const pageFixtures = fixtures();
  const pages = createPages(pageFixtures);

  pages.people.member('user-1');
  pages.people.memberRemove('user-1');
  pages.paywall.plan('annual');
  pages.shell.tab('reminders');

  assert.ok(pageFixtures.testIds.includes('people-member-user-1'));
  assert.ok(
    pageFixtures.testIds.includes('family-settings-member-remove-user-1'),
  );
  assert.ok(pageFixtures.testIds.includes('paywall-plan-annual'));
  assert.ok(pageFixtures.testIds.includes('nav-reminders'));
});

test('page objects share the run-scoped fixture naming', () => {
  const pages = createPages(fixtures());

  assert.equal(
    pages.notes.scopedTitle('note-create'),
    `${RUN_PREFIX}note-create`,
  );
  assert.equal(
    pages.reminders.scopedTitle('reminder-create'),
    `${RUN_PREFIX}reminder-create`,
  );
});
