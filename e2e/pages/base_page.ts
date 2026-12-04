import { expect } from 'e2e';
import type {
  App,
  Locator,
  Momentum,
  Role,
  RoleAlias,
  Screen,
  ScrollDirection,
  Secret,
  TextMatch,
} from 'e2e';
import type { Device } from '@e2e-dev/mobile';
import { escapeRegExp, scopedName } from '../support/naming.ts';

/**
 * Shared base for the device page objects.
 *
 * Raw locator calls (`getByTestId`, `getByRole`, …) are deliberately confined
 * to `e2e/pages/`: tests compose page objects and assert through the typed
 * locators or action methods they expose. `tool/check_e2e_page_objects.py`
 * fails CI when a test or support module calls a locator directly.
 *
 * The device is small (a 320x640 emulator), so these helpers also own the
 * repeated mechanics the functional flows need: dismissing the keyboard before
 * the next control is scrolled into view, scrolling a control into the
 * viewport, and filling a field in one step.
 */

/** Cold start goes splash -> session recovery -> landing route over the network. */
export const COLD_START = 20_000;

/** Opening an editor or a bottom sheet is local to the app but slower on a cold emulator. */
export const EDITOR_OPEN = 15_000;

/** Login failures round-trip through Supabase before the snackbar shows. */
export const LOGIN_ERROR = 15_000;

/** The three fixtures every page object needs. */
export interface PageFixtures {
  readonly app: App;
  readonly device: Device;
  readonly screen: Screen;
}

/** Options forwarded to `screen.scrollUntilVisible`. */
export interface ScrollTargetOptions {
  readonly direction?: ScrollDirection;
  readonly momentum?: Momentum;
  readonly timeout?: number;
}

export abstract class BasePage {
  protected readonly app: App;
  protected readonly device: Device;
  protected readonly screen: Screen;

  protected constructor(fixtures: PageFixtures) {
    this.app = fixtures.app;
    this.device = fixtures.device;
    this.screen = fixtures.screen;
  }

  /** The only seam where the suite builds a raw test-id locator. */
  protected testId(id: string): Locator {
    return this.screen.getByTestId(id);
  }

  /** A role query, optionally narrowed to one accessible name. */
  protected role(role: Role | RoleAlias, name?: TextMatch): Locator {
    return name === undefined
      ? this.screen.getByRole(role)
      : this.screen.getByRole(role, name);
  }

  /**
   * A merged card is one semantics node, so its accessible name is the whole
   * card text. Matching the unique title keeps the locator locale-independent.
   */
  protected cardNamed(title: string): Locator {
    return this.role('button', new RegExp(escapeRegExp(title)));
  }

  /** Scrolls the viewport until `target` is visible. */
  protected async scrollTo(
    target: Locator,
    options?: ScrollTargetOptions,
  ): Promise<void> {
    await this.screen.scrollUntilVisible(target, options);
  }

  /** Scrolls the viewport until the node with `id` is visible. */
  protected async scrollToTestId(
    id: string,
    options?: ScrollTargetOptions,
  ): Promise<void> {
    await this.scrollTo(this.testId(id), options);
  }

  /** Fills a field and dismisses the keyboard so the next control can scroll in. */
  protected async fillField(
    target: Locator,
    value: string | Secret,
  ): Promise<void> {
    await target.fill(value);
    await this.dismissKeyboard();
  }

  /** Every text field is smaller than the keyboard; dismiss it before the next step. */
  async dismissKeyboard(): Promise<void> {
    await this.device.dismissKeyboard();
  }

  protected async expectVisible(
    target: Locator,
    timeout = COLD_START,
  ): Promise<void> {
    await expect(target).toBeVisible({ timeout });
  }

  protected async expectAbsent(
    target: Locator,
    timeout = COLD_START,
  ): Promise<void> {
    await expect(target).toHaveCount(0, { timeout });
  }

  protected async expectCount(
    target: Locator,
    count: number,
    timeout = COLD_START,
  ): Promise<void> {
    await expect(target).toHaveCount(count, { timeout });
  }

  protected async expectValue(
    target: Locator,
    value: string,
    timeout = EDITOR_OPEN,
  ): Promise<void> {
    await expect(target).toHaveValue(value, { timeout });
  }

  protected async expectSelected(
    target: Locator,
    timeout = COLD_START,
  ): Promise<void> {
    await expect(target).toBeSelected({ timeout });
  }

  /** Restarts the app while keeping persisted state, as a cold relaunch would. */
  async restart(): Promise<void> {
    await this.app.restart();
  }

  /** `e2e-<runId>-<label>`, the enforced name for a test-created row. */
  scopedTitle(label: string): string {
    return scopedName(label);
  }
}
