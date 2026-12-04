import { test } from '@e2e-dev/mobile';
import { createPages, type Pages } from '../pages/index.ts';

/**
 * Onboarding: the first screen of a fresh install and the only pre-auth flow.
 *
 * The completion flag lives in shared_preferences (`onboarding_completed`, see
 * OnboardingLocalDatasource), so every test starts from a device with no app
 * data — that is what makes "first launch" real rather than assumed.
 *
 * Locators and the cold-start bootstrap live in `pages/onboarding_page.ts` and
 * `pages/home_shell_page.ts`; this suite only composes them. The shell's bottom
 * bar is the post-onboarding anchor because home content needs a backend and
 * onboarding does not.
 */
let pages: Pages;

test.beforeEach(async ({ app, device, screen }) => {
  pages = createPages({ app, device, screen });
  await pages.onboarding.launchFresh();
});

test(
  'first launch shows slide 1 with skip and a next CTA',
  { tags: ['onboarding'] },
  async () => {
    await pages.onboarding.expectFirstSlide();
    await pages.onboarding.expectSkipAndNextVisible();
    // The final CTA must not exist yet: it is the state marker for slide 3.
    await pages.onboarding.expectFinishAbsent();
  },
);

test(
  'next walks all three slides and the CTA becomes Get Started',
  { tags: ['onboarding'] },
  async () => {
    await pages.onboarding.expectFirstSlide();

    await pages.onboarding.next();
    await pages.onboarding.expectSecondSlide();
    await pages.onboarding.expectNextVisible();

    await pages.onboarding.next();
    await pages.onboarding.expectThirdSlide();
    await pages.onboarding.expectFinishVisible();
    await pages.onboarding.expectNextAbsent();
  },
);

test(
  'skip jumps to the last slide',
  { tags: ['onboarding'] },
  async () => {
    await pages.onboarding.expectFirstSlide();

    // skipToLastSlide waits for both the final slide and the Get Started CTA.
    await pages.onboarding.skipToLastSlide();
  },
);

test(
  'get started completes onboarding and lands on home',
  { tags: ['onboarding'] },
  async () => {
    await pages.onboarding.expectFirstSlide();

    await pages.onboarding.skipToLastSlide();
    await pages.onboarding.finish();

    // The shell's bottom bar is the post-onboarding anchor.
    await pages.shell.waitForHome();
    await pages.onboarding.expectThirdSlideAbsent();
  },
);

test(
  'completion survives a cold restart',
  { tags: ['onboarding'] },
  async () => {
    await pages.onboarding.expectFirstSlide();

    await pages.onboarding.skipToLastSlide();
    await pages.onboarding.finish();
    await pages.shell.waitForHome();

    // The point of the suite: the flag was written, not just navigated away from.
    await pages.onboarding.restart();
    await pages.shell.waitForHome();
    await pages.onboarding.expectFirstSlideAbsent();
  },
);

test(
  'skip does not persist completion',
  { tags: ['onboarding'] },
  async () => {
    await pages.onboarding.expectFirstSlide();

    await pages.onboarding.skipToLastSlide();

    // Only "Get Started" completes onboarding. Skipping to the last slide must
    // not write the flag, or the gate silently opens for anyone who bails out.
    await pages.onboarding.restart();
    await pages.onboarding.expectFirstSlide();
  },
);
