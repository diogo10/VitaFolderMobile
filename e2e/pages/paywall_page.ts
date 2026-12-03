import type { Locator } from 'e2e';
import {
  BasePage,
  COLD_START,
  type PageFixtures,
} from './base_page.ts';

/**
 * The paywall screen: plan tiles, the trial CTA, restore and close.
 *
 * The ids are pinned by
 * `packages/house_mira_paywall/test/presentation/views/paywall_semantics_contract_test.dart`.
 * Purchase calls are intentionally thin: the device suite never completes a
 * real purchase, so this page object only names the controls a future suite
 * would drive.
 */
export class PaywallPage extends BasePage {
  readonly closeButton: Locator = this.testId('paywall-close');
  readonly retryButton: Locator = this.testId('paywall-retry');
  readonly trialButton: Locator = this.testId('paywall-trial-cta');
  readonly restoreButton: Locator = this.testId('paywall-restore');

  constructor(fixtures: PageFixtures) {
    super(fixtures);
  }

  /** A plan tile by its store plan id (`annual`, `monthly`, …). */
  plan(id: string): Locator {
    return this.testId(`paywall-plan-${id}`);
  }

  async expectLoaded(timeout = COLD_START): Promise<void> {
    await this.expectVisible(this.closeButton, timeout);
    await this.expectVisible(this.trialButton, timeout);
    await this.expectVisible(this.restoreButton, timeout);
  }

  async expectPlan(id: string, timeout = COLD_START): Promise<void> {
    await this.expectVisible(this.plan(id), timeout);
  }

  async selectPlan(id: string): Promise<void> {
    await this.plan(id).tap();
  }

  async startTrial(): Promise<void> {
    await this.trialButton.tap();
  }

  async restore(): Promise<void> {
    await this.restoreButton.tap();
  }

  async close(): Promise<void> {
    await this.closeButton.tap();
  }

  async expectRetry(): Promise<void> {
    await this.expectVisible(this.retryButton);
  }
}
