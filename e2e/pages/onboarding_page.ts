import type { Locator } from 'e2e';
import {
  BasePage,
  COLD_START,
  type PageFixtures,
} from './base_page.ts';

/**
 * The three-slide onboarding flow and its state-carrying CTA.
 *
 * The ids are pinned by `test/features/onboarding/onboarding_semantics_test.dart`.
 * The final CTA is `onboarding-cta-finish` only on slide 3, so its presence is
 * the state marker: Next and Finish are never the same action.
 */
export class OnboardingPage extends BasePage {
  readonly firstSlide: Locator = this.testId('onboarding-slide-1');
  readonly secondSlide: Locator = this.testId('onboarding-slide-2');
  readonly thirdSlide: Locator = this.testId('onboarding-slide-3');
  readonly skipButton: Locator = this.testId('onboarding-skip');
  readonly nextButton: Locator = this.testId('onboarding-cta-next');
  readonly finishButton: Locator = this.testId('onboarding-cta-finish');

  constructor(fixtures: PageFixtures) {
    super(fixtures);
  }

  /** Wipes app data and opens the cold-start gate on slide 1. */
  async launchFresh(timeout = COLD_START): Promise<void> {
    await this.app.clearState();
    await this.app.open();
    await this.expectFirstSlide(timeout);
  }

  async expectFirstSlide(timeout = COLD_START): Promise<void> {
    await this.expectVisible(this.firstSlide, timeout);
  }

  async expectSecondSlide(): Promise<void> {
    await this.expectVisible(this.secondSlide);
  }

  async expectThirdSlide(): Promise<void> {
    await this.expectVisible(this.thirdSlide);
  }

  async expectFirstSlideAbsent(timeout = COLD_START): Promise<void> {
    await this.expectAbsent(this.firstSlide, timeout);
  }

  async expectThirdSlideAbsent(timeout = COLD_START): Promise<void> {
    await this.expectAbsent(this.thirdSlide, timeout);
  }

  async expectSkipAndNextVisible(): Promise<void> {
    await this.expectVisible(this.skipButton);
    await this.expectVisible(this.nextButton);
  }

  async expectNextVisible(): Promise<void> {
    await this.expectVisible(this.nextButton);
  }

  async expectFinishVisible(): Promise<void> {
    await this.expectVisible(this.finishButton);
  }

  async expectFinishAbsent(): Promise<void> {
    await this.expectAbsent(this.finishButton);
  }

  async expectNextAbsent(): Promise<void> {
    await this.expectAbsent(this.nextButton);
  }

  async next(): Promise<void> {
    await this.nextButton.tap();
  }

  /** Skips from slide 1 to the final slide and waits for the Get Started CTA. */
  async skipToLastSlide(): Promise<void> {
    await this.skipButton.tap();
    await this.expectThirdSlide();
    await this.expectFinishVisible();
  }

  /** Taps Get Started on the final slide; this is the only action that persists completion. */
  async finish(): Promise<void> {
    await this.finishButton.tap();
  }
}
