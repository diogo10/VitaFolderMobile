import 'package:flutter/material.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/semantics/semantics_identifiers.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/widgets/sand/sand_button_style.dart';
import 'package:house_mira_core/widgets/sand/sand_semantics.dart';

/// Signed-out state per
/// `designs/html/01-FamilyAdmin - Notes for Unlogged User.html`:
/// tilted-notes illustration, copy, Sign In / Join actions, create-account
/// link. Navigation is injected so the widget stays logic-less.
class NotesUnauthenticatedWidget extends StatelessWidget {
  const NotesUnauthenticatedWidget({
    required this.onSignIn,
    required this.onJoinFamily,
    required this.onCreateAccount,
    super.key,
  });
  final VoidCallback onSignIn;
  final VoidCallback onJoinFamily;
  final VoidCallback onCreateAccount;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 32),
          SizedBox(
            width: 196,
            height: 152,
            child: Stack(
              children: [
                Positioned(
                  left: 2,
                  top: 0,
                  child: Transform.rotate(
                    angle: -0.09,
                    child: Container(
                      width: 72,
                      height: 71,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AccentColors.amberTile,
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusSheet,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AccentColors.amberIcon.withValues(
                              alpha: 0.14,
                            ),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _NoteLine(
                            widthFactor: 0.7,
                            color: AccentColors.amberIcon,
                          ),
                          SizedBox(height: 6),
                          _NoteLine(
                            widthFactor: 0.92,
                            color: AccentColors.amberBorder,
                          ),
                          SizedBox(height: 6),
                          _NoteLine(
                            widthFactor: 0.55,
                            color: AccentColors.amberBorder,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 96,
                  top: 60,
                  child: Transform.rotate(
                    angle: 0.12,
                    child: Container(
                      width: 88,
                      height: 84,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AccentColors.blueTile,
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusSheet,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AccentColors.blueIcon.withValues(
                              alpha: 0.20,
                            ),
                            blurRadius: 20,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _NoteLine(
                            widthFactor: 0.45,
                            color: AccentColors.blueIcon,
                          ),
                          SizedBox(height: 8),
                          _NoteLine(
                            widthFactor: 0.8,
                            color: AccentColors.blueBorder,
                          ),
                          SizedBox(height: 8),
                          _NoteLine(
                            widthFactor: 0.6,
                            color: AccentColors.blueBorder,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 66,
                  top: 48,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: const BoxDecoration(
                      color: SandPalette.surface,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: SandPalette.shadowMedium,
                          blurRadius: 28,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.sticky_note_2_rounded,
                        size: 24,
                        color: SandPalette.sand400,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 40),
          Text(
            l.notesUnauthenticatedTitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: AppConstants.fontFamilyDisplay,
              fontSize: AppConstants.fontSizeScreenTitle,
              fontWeight: FontWeight.w700,
              color: SandPalette.sand700,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text(
              l.notesUnauthenticatedMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: AppConstants.fontSizeBodyMedium,
                color: SandPalette.sand400,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: SandSemantics(
              identifier: NotesSemanticsIds.unauthenticatedSignIn,
              button: true,
              child: FilledButton(
                onPressed: onSignIn,
                style: sandPrimaryButtonStyle(),
                child: Text(
                  l.notesSignInToStart,
                  style: const TextStyle(
                    fontFamily: AppConstants.fontFamilyDisplay,
                    fontSize: AppConstants.fontSizeBodyMedium,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: SandSemantics(
              identifier: NotesSemanticsIds.unauthenticatedJoinFamily,
              button: true,
              child: OutlinedButton(
                onPressed: onJoinFamily,
                style: OutlinedButton.styleFrom(
                  foregroundColor: SandPalette.sand600,
                  backgroundColor: SandPalette.surface,
                  side: const BorderSide(color: SandPalette.sand200),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppConstants.radiusXL),
                  ),
                ),
                child: Text(
                  l.notesJoinFamily,
                  style: const TextStyle(
                    fontFamily: AppConstants.fontFamilyDisplay,
                    fontSize: AppConstants.fontSizeBodyMedium,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            l.notesNewToApp,
            style: const TextStyle(
              fontSize: AppConstants.fontSizeBodySmall,
              color: SandPalette.sand300,
            ),
          ),
          const SizedBox(height: 8),
          SandSemantics(
            identifier: NotesSemanticsIds.unauthenticatedCreateAccount,
            button: true,
            child: TextButton(
              onPressed: onCreateAccount,
              child: Text(
                l.notesCreateAccount,
                style: const TextStyle(
                  fontSize: AppConstants.fontSizeBodyMedium,
                  fontWeight: FontWeight.w500,
                  color: SandPalette.sand500,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteLine extends StatelessWidget {
  const _NoteLine({required this.widthFactor, required this.color});
  final double widthFactor;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: 5,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppConstants.radiusXS),
        ),
      ),
    );
  }
}
