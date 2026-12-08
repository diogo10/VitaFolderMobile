import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:house_mira_core/auth/auth_service.dart';
import 'package:house_mira_core/semantics/semantics_identifiers.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/widgets/sand/sand_button_style.dart';
import 'package:house_mira_core/widgets/sand/sand_semantics.dart';
import 'package:house_mira_people/presentation/widgets/family_header_widget.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

class PeopleEmptyWidget extends StatefulWidget {
  const PeopleEmptyWidget({
    super.key,
    this.initialInviteCode,
    this.onCreateFamilyPressed,
    this.onJoinFamilyPressed,
    this.onRefresh,
  });

  /// Invite code from a `/invite/<code>` deep link, pre-filled so the
  /// recipient can join with one tap. `null`/blank means manual entry.
  final String? initialInviteCode;
  final VoidCallback? onCreateFamilyPressed;
  final ValueChanged<String>? onJoinFamilyPressed;
  final RefreshCallback? onRefresh;

  @override
  State<PeopleEmptyWidget> createState() => _PeopleEmptyWidgetState();
}

class _PeopleEmptyWidgetState extends State<PeopleEmptyWidget> {
  final _inviteCodeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final initial = widget.initialInviteCode?.trim() ?? '';
    if (initial.isNotEmpty) {
      _inviteCodeController.text = initial;
    }
  }

  @override
  void dispose() {
    _inviteCodeController.dispose();
    super.dispose();
  }

  void _handleCreateFamilyPressed() {
    final authService = context.read<AuthService>();
    if (!authService.isLoggedIn()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.needToBeLoggedIn)),
      );
      return;
    }
    widget.onCreateFamilyPressed?.call();
  }

  void _handleJoinFamilyPressed(String code) {
    final authService = context.read<AuthService>();
    if (!authService.isLoggedIn()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.needToBeLoggedIn)),
      );
      return;
    }
    widget.onJoinFamilyPressed?.call(code);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    const primary = SandPalette.sand700;
    const accent = SandPalette.sand400;

    return Semantics(
      identifier: PeopleSemanticsIds.emptyState,
      container: true,
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: widget.onRefresh ?? () async {},
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const FamilyHeaderWidget(),
                    const SizedBox(height: 26),
                    Text(
                      l.peopleLoadedTheCircle,
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: SandPalette.sand700,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.5,
                          ),
                    ),

                    const SizedBox(height: 4),
                    Text(
                      // headline (localized)
                      l.peopleEmptyTitle,
                      style: const TextStyle(
                        fontSize: AppConstants.fontSizeSectionTitle,
                        fontWeight: FontWeight.w700,
                        color: primary,
                      ),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 8),

                    Text(
                      // subtitle / description (localized)
                      l.peopleEmptyDescription,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: accent),
                      textAlign: TextAlign.center,
                    ),

                    const SizedBox(height: 18),

                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(width: 12),
                        SandSemantics(
                          identifier: PeopleSemanticsIds.createFamily,
                          button: true,
                          child: OutlinedButton(
                            onPressed: _handleCreateFamilyPressed,
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: accent),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusMD,
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                            ),
                            child: Text(
                              l.peopleEmptyCreateFamily,
                              style: const TextStyle(
                                color: SandPalette.sand700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // Invite code card
                    Material(
                      color: SandPalette.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusLG,
                        ),
                      ),
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l.peopleEmptyEnterCode,
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: SandPalette.sand100,
                                    borderRadius: BorderRadius.circular(
                                      AppConstants.radiusSM,
                                    ),
                                  ),
                                  child: Semantics(
                                    identifier:
                                        PeopleSemanticsIds.joinCodeField,
                                    textField: true,
                                    child: TextField(
                                      controller: _inviteCodeController,
                                      textAlign: TextAlign.center,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(letterSpacing: 4),
                                      decoration: const InputDecoration(
                                        border: InputBorder.none,
                                        hintText: 'ABC123',
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                SandSemantics(
                                  identifier:
                                      PeopleSemanticsIds.joinFamilyButton,
                                  button: true,
                                  child: ElevatedButton(
                                    onPressed: () => _handleJoinFamilyPressed(
                                      _inviteCodeController.text.trim(),
                                    ),
                                    style: sandPrimaryButtonStyle(
                                      radius: AppConstants.radiusSM,
                                    ),
                                    child: Text(
                                      l.peopleEmptyJoinFamily,
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge
                                          ?.copyWith(
                                            color: SandPalette.surface,
                                          ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              l.peopleEmptyAskAdmin,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: SandPalette.sand600),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Quick actions
                    Column(
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const CircleAvatar(
                            backgroundColor: SandPalette.sand100,
                            child: Icon(Icons.mail_outline, color: primary),
                          ),
                          title: Text(l.peopleEmptyEmailInvite),
                          subtitle: Text(l.peopleEmptyEmailInviteSubtitle),
                          onTap: () =>
                              launchUrl(Uri(scheme: 'mailto', path: '')),
                        ),
                        const SizedBox(height: 6),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const CircleAvatar(
                            backgroundColor: SandPalette.sand100,
                            child: Icon(Icons.lock_outline, color: primary),
                          ),
                          title: Text(l.peopleEmptyPrivateSecure),
                          subtitle: Text(l.peopleEmptyPrivateSecureSubtitle),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
