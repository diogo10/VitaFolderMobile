import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:house_mira_core/router/app_routes.dart';
import 'package:house_mira_core/semantics/semantics_identifiers.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/widgets/sand/sand_header.dart';
import 'package:house_mira_core/widgets/sand/sand_primary_button.dart';
import 'package:house_mira_core/widgets/sand/sand_text_field.dart';
import 'package:house_mira_people/domain/entities/person_entity.dart';
import 'package:house_mira_people/presentation/cubit/family_settings_cubit.dart';
import 'package:house_mira_people/presentation/cubit/family_settings_state.dart';
import 'package:house_mira_people/presentation/widgets/family_member_settings_tile.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/widgets/sand/sand_semantics.dart';

class FamilySettingsScreen extends StatefulWidget {
  const FamilySettingsScreen({super.key, this.onFamilyLeft});

  /// Refreshes the account tab after a successful family leave.
  /// Wired by the route builder to the coordinator's refreshAccount; `null`
  /// until the account tab has been visited, in which case there is nothing
  /// to refresh (it loads on first visit).
  final VoidCallback? onFamilyLeft;

  @override
  State<FamilySettingsScreen> createState() => _FamilySettingsScreenState();
}

class _FamilySettingsScreenState extends State<FamilySettingsScreen> {
  final _familyNameController = TextEditingController();
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    unawaited(context.read<FamilySettingsCubit>().loadSettings());
  }

  @override
  void dispose() {
    _familyNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;

    return BlocConsumer<FamilySettingsCubit, FamilySettingsState>(
      listener: (context, state) {
        if (state is FamilySettingsLoaded && !_hasInitialized) {
          _hasInitialized = true;
          _familyNameController.text = state.familyName;
        }
        if (state is FamilySettingsSaveSuccess) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l.saveSuccess)));
        }
        if (state is FamilySettingsDeleteSuccess) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l.deleteSuccess)));
          context.go(AppRoutes.account);
        }
        if (state is FamilySettingsLeaveSuccess) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(l.leaveSuccess)));
          widget.onFamilyLeft?.call();
          context.go(AppRoutes.account);
        }
        if (state is FamilySettingsError) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(_errorMessage(state, l))));
        }
      },
      builder: (context, state) {
        final isLoading =
            state is FamilySettingsLoading || state is FamilySettingsSaving;

        if (state is FamilySettingsError) {
          return Scaffold(
            backgroundColor: SandPalette.sand50,
            body: SafeArea(
              child: Column(
                children: [
                  SandHeader(title: l.familySettingsTitle),
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _errorMessage(state, l),
                            style: const TextStyle(color: SandPalette.sand500),
                          ),
                          const SizedBox(height: 16),
                          SandSemantics(
                            identifier: PeopleSemanticsIds.settingsRetry,
                            button: true,
                            child: TextButton(
                              onPressed: () => context
                                  .read<FamilySettingsCubit>()
                                  .loadSettings(),
                              child: Text(l.ok),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        if (state is! FamilySettingsLoaded) {
          return Scaffold(
            backgroundColor: SandPalette.sand50,
            body: SafeArea(
              child: Column(
                children: [
                  SandHeader(title: l.familySettingsTitle),
                  const Expanded(
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
              ),
            ),
          );
        }

        final loaded = state;
        final displayMembers = loaded.displayMembers;
        final hasPendingChanges = loaded.hasPendingChanges;
        final isAdmin = loaded.isAdmin;

        return Scaffold(
          backgroundColor: SandPalette.sand50,
          body: SafeArea(
            child: Column(
              children: [
                SandHeader(title: l.familySettingsTitle),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Family Name Section
                        _FamilyNameSection(
                          controller: _familyNameController,
                          label: l.familyNameLabel,
                          hint: l.familyNameHint,
                          enabled: isAdmin,
                          onChanged: (value) => context
                              .read<FamilySettingsCubit>()
                              .queueFamilyNameChange(value),
                        ),

                        const SizedBox(height: 24),
                        const Divider(height: 1, color: SandPalette.sand100),
                        const SizedBox(height: 24),

                        // Manage Members Section
                        _ManageMembersSection(
                          members: displayMembers,
                          currentUserId: loaded.currentUserId,
                          familyName: loaded.familyName,
                          memberCount: displayMembers.length,
                          canManage: isAdmin,
                          onRemoveMember: (memberId, memberName) =>
                              _showRemoveMemberDialog(
                                context,
                                memberId,
                                memberName,
                              ),
                          isRemoving: isLoading,
                          l: l,
                        ),

                        const SizedBox(height: 32),

                        // Danger Zone (admin only)
                        if (isAdmin)
                          _DangerZoneSection(
                            familyName: loaded.familyName,
                            onDeletePressed: () => _showDeleteFamilyDialog(
                              context,
                              loaded.familyName,
                            ),
                            isDeleting: isLoading,
                            l: l,
                          ),
                        if (isAdmin) const SizedBox(height: 24),

                        // Leave Family (all members)
                        _LeaveFamilySection(
                          onLeavePressed: () => _showLeaveFamilyDialog(
                            context,
                            loaded.familyName,
                          ),
                          isLeaving: isLoading,
                          l: l,
                        ),
                      ],
                    ),
                  ),
                ),
                if (isAdmin)
                  Container(
                    padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          SandPalette.sand50.withValues(alpha: 0),
                          SandPalette.sand50,
                          SandPalette.sand50,
                        ],
                      ),
                    ),
                    child: SafeArea(
                      top: false,
                      child: SandPrimaryButton(
                        identifier: PeopleSemanticsIds.settingsSave,
                        label: isLoading ? l.savedButton : l.saveButton,
                        icon: Icons.check_rounded,
                        isLoading: isLoading,
                        onPressed: hasPendingChanges && !isLoading
                            ? () => context
                                  .read<FamilySettingsCubit>()
                                  .saveChanges()
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _errorMessage(FamilySettingsError state, AppLocalizations l) {
    // Never surface raw exceptions: every cubit failure carries a code
    // with a localized message; unknown/absent codes fall back to generic.
    return switch (state.code) {
      FamilySettingsErrorCode.notAdmin => l.onlyAdminCanAccess,
      FamilySettingsErrorCode.notFound => l.familySettingsErrorNotFound,
      FamilySettingsErrorCode.lastAdmin => l.familySettingsErrorLastAdmin,
      FamilySettingsErrorCode.soleMember => l.familySettingsErrorSoleMember,
      FamilySettingsErrorCode.loadFailed ||
      FamilySettingsErrorCode.saveFailed ||
      FamilySettingsErrorCode.deleteFailed ||
      FamilySettingsErrorCode.leaveFailed ||
      null => l.familySettingsErrorGeneric,
    };
  }

  void _showRemoveMemberDialog(
    BuildContext context,
    String memberId,
    String memberName,
  ) {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<FamilySettingsCubit>();
    final state = cubit.state;

    if (state is FamilySettingsLoaded) {
      final familyName = state.familyName;

      unawaited(
        showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
            ),
            title: Text(
              l.removeMemberConfirm(memberName, familyName),
              style: const TextStyle(
                fontSize: AppConstants.fontSizeBodyLarge,
                fontWeight: FontWeight.w600,
              ),
            ),
            actions: [
              SandSemantics(
                identifier: PeopleSemanticsIds.settingsMemberRemoveCancel(
                  memberId,
                ),
                button: true,
                child: TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(l.cancel),
                ),
              ),
              SandSemantics(
                identifier: PeopleSemanticsIds.settingsMemberRemoveConfirm(
                  memberId,
                ),
                button: true,
                child: TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    cubit.queueMemberRemoval(memberId);
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: StatusColors.error,
                  ),
                  child: Text(l.removeMemberConfirmButton),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  void _showDeleteFamilyDialog(BuildContext context, String familyName) {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<FamilySettingsCubit>();

    unawaited(
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
          ),
          title: Text(
            l.deleteFamilyTitle,
            style: const TextStyle(
              fontSize: AppConstants.fontSizeBodyLarge,
              fontWeight: FontWeight.w600,
              color: StatusColors.error,
            ),
          ),
          content: Text(
            l.deleteFamilyDescription,
            style: const TextStyle(
              fontSize: AppConstants.fontSizeBodySmall,
              color: SandPalette.sand600,
            ),
          ),
          actions: [
            SandSemantics(
              identifier: PeopleSemanticsIds.settingsDeleteCancel,
              button: true,
              child: TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l.cancel),
              ),
            ),
            SandSemantics(
              identifier: PeopleSemanticsIds.settingsDeleteConfirm,
              button: true,
              child: TextButton(
                onPressed: () async {
                  Navigator.of(dialogContext).pop();
                  await cubit.deleteFamily();
                },
                style: TextButton.styleFrom(
                  foregroundColor: StatusColors.error,
                ),
                child: Text(l.deleteFamilyButton),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLeaveFamilyDialog(BuildContext context, String familyName) {
    final l = AppLocalizations.of(context)!;
    final cubit = context.read<FamilySettingsCubit>();

    unawaited(
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
          ),
          title: Text(
            l.leaveFamilyConfirmTitle,
            style: const TextStyle(
              fontSize: AppConstants.fontSizeBodyLarge,
              fontWeight: FontWeight.w600,
              color: StatusColors.error,
            ),
          ),
          content: Text(
            l.leaveFamilyConfirmMessage(familyName),
            style: const TextStyle(
              fontSize: AppConstants.fontSizeBodySmall,
              color: SandPalette.sand600,
            ),
          ),
          actions: [
            SandSemantics(
              identifier: PeopleSemanticsIds.settingsLeaveCancel,
              button: true,
              child: TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l.cancel),
              ),
            ),
            SandSemantics(
              identifier: PeopleSemanticsIds.settingsLeaveConfirm,
              button: true,
              child: TextButton(
                onPressed: () async {
                  Navigator.of(dialogContext).pop();
                  await cubit.leaveFamily();
                },
                style: TextButton.styleFrom(
                  foregroundColor: StatusColors.error,
                ),
                child: Text(l.leaveFamilyButton),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FamilyNameSection extends StatefulWidget {
  const _FamilyNameSection({
    required this.controller,
    required this.label,
    required this.hint,
    required this.onChanged,
    this.enabled = true,
  });
  final TextEditingController controller;
  final String label;
  final String hint;
  final ValueChanged<String> onChanged;
  final bool enabled;

  @override
  State<_FamilyNameSection> createState() => _FamilyNameSectionState();
}

class _FamilyNameSectionState extends State<_FamilyNameSection> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onTextChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onTextChanged);
    super.dispose();
  }

  void _onTextChanged() {
    if (!widget.enabled) return;
    widget.onChanged(widget.controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontFamily: AppConstants.fontFamilyDisplay,
            fontWeight: FontWeight.w600,
            color: SandPalette.sand500,
            fontSize: AppConstants.fontSizeNavLabel,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        SandLabeledField(
          controller: widget.controller,
          label: '',
          hint: widget.hint,
          prefixIcon: Icons.edit_rounded,
          textCapitalization: TextCapitalization.words,
          enabled: widget.enabled,
          identifier: PeopleSemanticsIds.settingsNameField,
        ),
      ],
    );
  }
}

class _ManageMembersSection extends StatelessWidget {
  const _ManageMembersSection({
    required this.members,
    required this.currentUserId,
    required this.familyName,
    required this.memberCount,
    required this.onRemoveMember,
    required this.isRemoving,
    required this.l,
    this.canManage = true,
  });
  final List<PersonEntity> members;
  final String currentUserId;
  final String familyName;
  final int memberCount;
  final void Function(String memberId, String memberName) onRemoveMember;
  final bool isRemoving;
  final bool canManage;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l.manageMembersTitle,
              style: const TextStyle(
                fontFamily: AppConstants.fontFamilyDisplay,
                fontWeight: FontWeight.bold,
                color: SandPalette.sand700,
                fontSize: AppConstants.fontSizeBodyMedium,
              ),
            ),
            Text(
              l.memberCount(memberCount),
              style: const TextStyle(
                fontFamily: AppConstants.fontFamily,
                fontWeight: FontWeight.w500,
                color: SandPalette.sand300,
                fontSize: AppConstants.fontSizeNavLabel,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._buildMemberTiles(
          members,
          currentUserId,
          familyName,
          onRemoveMember,
          isRemoving,
          canManage,
        ),
      ],
    );
  }

  List<Widget> _buildMemberTiles(
    List<PersonEntity> members,
    String currentUserId,
    String familyName,
    void Function(String memberId, String memberName) onRemoveMember,
    bool isRemoving,
    bool canManage,
  ) {
    return members.asMap().entries.map((entry) {
      final index = entry.key;
      final person = entry.value;
      return Padding(
        padding: EdgeInsets.only(bottom: index < members.length - 1 ? 8 : 0),
        child: FamilyMemberSettingsTile(
          identifier: PeopleSemanticsIds.settingsMemberRemove(person.id!),
          person: person,
          currentUserId: currentUserId,
          familyName: familyName,
          onRemove: canManage && person.id != currentUserId
              ? () => onRemoveMember(person.id!, person.name ?? '')
              : null,
          isRemoving: isRemoving,
        ),
      );
    }).toList();
  }
}

class _DangerZoneSection extends StatelessWidget {
  const _DangerZoneSection({
    required this.familyName,
    required this.onDeletePressed,
    required this.isDeleting,
    required this.l,
  });
  final String familyName;
  final VoidCallback onDeletePressed;
  final bool isDeleting;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l.dangerZoneTitle,
          style: const TextStyle(
            fontFamily: AppConstants.fontFamilyDisplay,
            fontWeight: FontWeight.bold,
            color: StatusColors.error,
            fontSize: AppConstants.fontSizeLabelSmall,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: StatusColors.errorSoft,
            border: Border.all(color: StatusColors.errorBorder),
            borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.deleteFamilyTitle,
                style: const TextStyle(
                  fontFamily: AppConstants.fontFamilyDisplay,
                  fontWeight: FontWeight.bold,
                  color: StatusColors.error,
                  fontSize: AppConstants.fontSizeLabelSmall,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l.deleteFamilyDescription,
                style: const TextStyle(
                  fontFamily: AppConstants.fontFamily,
                  color: StatusColors.error,
                  fontSize: AppConstants.fontSizeNavLabel,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: SandSemantics(
                  identifier: PeopleSemanticsIds.settingsDeleteFamily,
                  button: true,
                  child: OutlinedButton(
                    onPressed: isDeleting ? null : onDeletePressed,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: StatusColors.error,
                      side: const BorderSide(color: StatusColors.errorBorder),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusLG,
                        ),
                      ),
                      backgroundColor: SandPalette.surface,
                    ),
                    child: Text(
                      l.deleteFamilyButton,
                      style: const TextStyle(
                        fontFamily: AppConstants.fontFamilyDisplay,
                        fontWeight: FontWeight.w600,
                        fontSize: AppConstants.fontSizeNavLabel,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LeaveFamilySection extends StatelessWidget {
  const _LeaveFamilySection({
    required this.onLeavePressed,
    required this.isLeaving,
    required this.l,
  });
  final VoidCallback onLeavePressed;
  final bool isLeaving;
  final AppLocalizations l;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: StatusColors.errorSoft,
            border: Border.all(color: StatusColors.errorBorder),
            borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.leaveFamilyTitle,
                style: const TextStyle(
                  fontFamily: AppConstants.fontFamilyDisplay,
                  fontWeight: FontWeight.bold,
                  color: StatusColors.error,
                  fontSize: AppConstants.fontSizeLabelSmall,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l.leaveFamilyDescription,
                style: const TextStyle(
                  fontFamily: AppConstants.fontFamily,
                  color: StatusColors.error,
                  fontSize: AppConstants.fontSizeNavLabel,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: SandSemantics(
                  identifier: PeopleSemanticsIds.settingsLeaveFamily,
                  button: true,
                  child: OutlinedButton(
                    onPressed: isLeaving ? null : onLeavePressed,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: StatusColors.error,
                      side: const BorderSide(color: StatusColors.errorBorder),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusLG,
                        ),
                      ),
                      backgroundColor: SandPalette.surface,
                    ),
                    child: Text(
                      l.leaveFamilyButton,
                      style: const TextStyle(
                        fontFamily: AppConstants.fontFamilyDisplay,
                        fontWeight: FontWeight.w600,
                        fontSize: AppConstants.fontSizeNavLabel,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
