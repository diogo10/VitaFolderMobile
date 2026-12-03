import type { Locator } from 'e2e';
import {
  BasePage,
  COLD_START,
  type PageFixtures,
} from './base_page.ts';
import { HomeShellPage } from './home_shell_page.ts';

/**
 * The People tab: empty-state family creation/join, the loaded family view,
 * invite management and the family settings screen.
 *
 * The ids are pinned by
 * `packages/house_mira_people/test/presentation/people_semantics_contract_test.dart`.
 * Member-scoped ids include the member id, so the page object exposes them as
 * typed locators instead of duplicating the string in a suite.
 */
export class PeoplePage extends BasePage {
  readonly loaded: Locator = this.testId('people-loaded');
  readonly emptyState: Locator = this.testId('people-empty-state');
  readonly retry: Locator = this.testId('people-retry');

  readonly createFamilyButton: Locator = this.testId('people-create-family');
  readonly createFamilyField: Locator = this.testId(
    'people-create-family-field',
  );
  readonly createFamilyCancel: Locator = this.testId(
    'people-create-family-cancel',
  );
  readonly createFamilyConfirm: Locator = this.testId(
    'people-create-family-confirm',
  );

  readonly joinCodeField: Locator = this.testId('people-join-code-field');
  readonly joinFamilyButton: Locator = this.testId('people-join-family');

  readonly addMember: Locator = this.testId('people-add-member');
  readonly headerNotifications: Locator = this.testId(
    'people-header-notifications',
  );
  readonly headerProfile: Locator = this.testId('people-header-profile');

  readonly inviteCodeCard: Locator = this.testId('people-invite-code-card');
  readonly inviteCopy: Locator = this.testId('people-invite-copy');
  readonly inviteShare: Locator = this.testId('people-invite-share');
  readonly inviteClose: Locator = this.testId('people-invite-close');
  readonly pendingInviteResend: Locator = this.testId(
    'people-pending-invite-resend',
  );

  readonly inviteEmailField: Locator = this.testId('invite-email-field');
  readonly inviteSendButton: Locator = this.testId('invite-send-button');
  readonly inviteError: Locator = this.testId('invite-error');

  readonly familyNameField: Locator = this.testId('family-settings-name');
  readonly settingsSave: Locator = this.testId('family-settings-save');
  readonly settingsRetry: Locator = this.testId('family-settings-retry');
  readonly settingsDeleteFamily: Locator = this.testId(
    'family-settings-delete-family',
  );
  readonly settingsDeleteCancel: Locator = this.testId(
    'family-settings-delete-cancel',
  );
  readonly settingsDeleteConfirm: Locator = this.testId(
    'family-settings-delete-confirm',
  );
  readonly settingsLeaveFamily: Locator = this.testId(
    'family-settings-leave-family',
  );
  readonly settingsLeaveCancel: Locator = this.testId(
    'family-settings-leave-cancel',
  );
  readonly settingsLeaveConfirm: Locator = this.testId(
    'family-settings-leave-confirm',
  );

  private readonly shell: HomeShellPage;

  constructor(fixtures: PageFixtures) {
    super(fixtures);
    this.shell = new HomeShellPage(fixtures);
  }

  /** Opens the People tab. Loaded vs empty depends on the account's family. */
  async open(): Promise<void> {
    await this.shell.openTab('people');
  }

  async expectLoaded(timeout = COLD_START): Promise<void> {
    await this.expectVisible(this.loaded, timeout);
  }

  async expectEmpty(timeout = COLD_START): Promise<void> {
    await this.expectVisible(this.emptyState, timeout);
  }

  async expectRetry(timeout = COLD_START): Promise<void> {
    await this.expectVisible(this.retry, timeout);
  }

  /** The member card with this user id. */
  member(id: string): Locator {
    return this.testId(`people-member-${id}`);
  }

  async expectMemberVisible(id: string, timeout = COLD_START): Promise<void> {
    await this.expectVisible(this.member(id), timeout);
  }

  /** The family-settings removal control for one member. */
  memberRemove(id: string): Locator {
    return this.testId(`family-settings-member-remove-${id}`);
  }

  /** Empty state -> Create family -> name -> confirm. */
  async createFamily(name: string): Promise<void> {
    await this.createFamilyButton.tap();
    await this.expectVisible(this.createFamilyField);
    await this.fillField(this.createFamilyField, name);
    await this.createFamilyConfirm.tap();
  }

  /** Empty state -> invite code -> Join family. */
  async joinFamily(inviteCode: string): Promise<void> {
    await this.fillField(this.joinCodeField, inviteCode);
    await this.joinFamilyButton.tap();
  }

  /** Opens the invite screen from the add-member card. */
  async openInvite(): Promise<void> {
    await this.addMember.tap();
    await this.expectVisible(this.inviteEmailField);
  }

  /** Invites one email address from the invite screen. */
  async invite(email: string): Promise<void> {
    await this.fillField(this.inviteEmailField, email);
    await this.inviteSendButton.tap();
  }

  async expectInviteError(): Promise<void> {
    await this.expectVisible(this.inviteError);
  }

  async closeInviteCodeCard(): Promise<void> {
    await this.inviteClose.tap();
  }

  /** Resends the pending invite card's email. */
  async resendPendingInvite(): Promise<void> {
    await this.pendingInviteResend.tap();
  }

  /** Family settings: edit the family name and save. */
  async renameFamily(name: string): Promise<void> {
    await this.fillField(this.familyNameField, name);
    await this.settingsSave.tap();
  }

  /** Family settings: queue one member removal. */
  async removeMember(id: string): Promise<void> {
    await this.memberRemove(id).tap();
    await this.expectVisible(
      this.testId(`family-settings-member-remove-confirm-${id}`),
    );
  }

  async confirmRemoveMember(id: string): Promise<void> {
    await this.testId(`family-settings-member-remove-confirm-${id}`).tap();
  }

  /** Family settings: delete the family after the confirmation dialog. */
  async deleteFamily(): Promise<void> {
    await this.settingsDeleteFamily.tap();
    await this.expectVisible(this.settingsDeleteConfirm);
    await this.settingsDeleteConfirm.tap();
  }

  /** Family settings: leave the family after the confirmation dialog. */
  async leaveFamily(): Promise<void> {
    await this.settingsLeaveFamily.tap();
    await this.expectVisible(this.settingsLeaveConfirm);
    await this.settingsLeaveConfirm.tap();
  }
}
