/// Stable semantics identifiers shared by feature widgets and widget tests.
///
/// The device e2e suite locates controls by these identifiers
/// (`Semantics(identifier:)` / `find.bySemanticsIdentifier`). Keeping them in
/// one place means a widget and its contract test can never disagree about a
/// locator: renaming a control updates both sides in a single edit.
abstract final class NotesSemanticsIds {
  static const loaded = 'notes-loaded';
  static const addButton = 'notes-add-button';
  static const retry = 'notes-retry';
  static const limitUpgrade = 'notes-limit-upgrade';
  static const emptyCreate = 'notes-empty-create';
  static const unauthenticatedSignIn = 'notes-sign-in';
  static const unauthenticatedJoinFamily = 'notes-join-family';
  static const unauthenticatedCreateAccount = 'notes-create-account';

  static const menuEdit = 'note-menu-edit';
  static const menuRemove = 'note-menu-remove';
  static const deleteCancel = 'note-delete-cancel';
  static const deleteConfirm = 'note-delete-confirm';

  static const editorTitle = 'note-editor-title';
  static const editorContent = 'note-editor-content';
  static const editorSave = 'note-editor-save';
  static const editorBack = 'note-editor-back';
  static const editorBold = 'note-editor-bold';
  static const editorList = 'note-editor-list';

  static String card(String id) => 'note-card-$id';

  static String color(String name) => 'note-editor-color-$name';
}

abstract final class RemindersSemanticsIds {
  static const viewToggle = 'reminders-view-toggle';
  static const addButton = 'reminders-add-button';
  static const filterButton = 'reminders-filter-button';
  static const filterApply = 'reminders-filter-apply';
  static const calendar = 'reminders-calendar';
  static const calendarPreviousMonth = 'reminders-calendar-previous';
  static const calendarNextMonth = 'reminders-calendar-next';
  static const emptyCreate = 'reminders-empty-create';
  static const errorRetry = 'reminders-error-retry';

  static const editorTitle = 'reminder-editor-title';
  static const editorBody = 'reminder-editor-body';
  static const editorDate = 'reminder-editor-date';
  static const editorTime = 'reminder-editor-time';
  static const editorSave = 'reminder-editor-save';
  static const editorBack = 'reminder-editor-back';
  static const editorNotify = 'reminder-editor-notify';

  static const menuEdit = 'reminder-menu-edit';
  static const menuRemove = 'reminder-menu-remove';
  static const deleteCancel = 'reminder-delete-cancel';
  static const deleteConfirm = 'reminder-delete-confirm';

  static String card(String id) => 'reminder-card-$id';

  static String menu(String id) => 'reminder-menu-$id';

  static String type(String name) => 'reminder-type-$name';

  static String repeatOption(String option) => 'reminder-editor-repeat-$option';

  static String leadTime(String name) => 'reminder-editor-lead-$name';

  static String filterChip(String type) => 'reminders-filter-chip-$type';

  static String filterOption(String type) => 'reminders-filter-option-$type';

  static String calendarDay(String dateKey) =>
      'reminders-calendar-day-$dateKey';

  static String suggestionAdd(String type) => 'reminders-suggestion-add-$type';
}

abstract final class PeopleSemanticsIds {
  static const loaded = 'people-loaded';
  static const retry = 'people-retry';
  static const emptyState = 'people-empty-state';
  static const createFamily = 'people-create-family';
  static const createFamilyField = 'people-create-family-field';
  static const createFamilyCancel = 'people-create-family-cancel';
  static const createFamilyConfirm = 'people-create-family-confirm';
  static const joinCodeField = 'people-join-code-field';
  static const joinFamilyButton = 'people-join-family';
  static const addMember = 'people-add-member';
  static const headerNotifications = 'people-header-notifications';
  static const headerProfile = 'people-header-profile';

  static const inviteCodeCard = 'people-invite-code-card';
  static const inviteCopy = 'people-invite-copy';
  static const inviteShare = 'people-invite-share';
  static const inviteClose = 'people-invite-close';
  static const pendingInviteResend = 'people-pending-invite-resend';

  static const inviteEmailField = 'invite-email-field';
  static const inviteSendButton = 'invite-send-button';
  static const inviteError = 'invite-error';

  static const settingsNameField = 'family-settings-name';
  static const settingsSave = 'family-settings-save';
  static const settingsRetry = 'family-settings-retry';
  static const settingsDeleteFamily = 'family-settings-delete-family';
  static const settingsDeleteCancel = 'family-settings-delete-cancel';
  static const settingsDeleteConfirm = 'family-settings-delete-confirm';
  static const settingsLeaveFamily = 'family-settings-leave-family';
  static const settingsLeaveCancel = 'family-settings-leave-cancel';
  static const settingsLeaveConfirm = 'family-settings-leave-confirm';

  static String member(String id) => 'people-member-$id';

  static String memberRemove(String id) => 'people-member-remove-$id';

  static String settingsMemberRemove(String id) =>
      'family-settings-member-remove-$id';

  static String settingsMemberRemoveConfirm(String id) =>
      'family-settings-member-remove-confirm-$id';

  static String settingsMemberRemoveCancel(String id) =>
      'family-settings-member-remove-cancel-$id';
}

abstract final class PaywallSemanticsIds {
  static const close = 'paywall-close';
  static const retry = 'paywall-retry';
  static const trialCta = 'paywall-trial-cta';
  static const restore = 'paywall-restore';

  static String plan(String id) => 'paywall-plan-$id';
}
