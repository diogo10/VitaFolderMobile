import 'package:flutter/material.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/semantics/semantics_identifiers.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/widgets/sand/sand_button_style.dart';
import 'package:house_mira_core/widgets/sand/sand_semantics.dart';

class InviteCodeCardWidget extends StatelessWidget {
  const InviteCodeCardWidget({
    required this.code,
    required this.expiresInDays,
    super.key,
    this.onCopyPressed,
    this.onSharePressed,
    this.onClose,
  });
  final String code;
  final int expiresInDays;
  final VoidCallback? onCopyPressed;
  final VoidCallback? onSharePressed;
  final VoidCallback? onClose;

  static const _cardColor = SandPalette.sand500;
  static const _softWhite = SandPalette.sand50;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Semantics(
      identifier: PeopleSemanticsIds.inviteCodeCard,
      container: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: _cardColor,
          borderRadius: BorderRadius.circular(AppConstants.radiusXL),
          boxShadow: const [
            BoxShadow(
              color: SandPalette.shadowSoft,
              blurRadius: 14,
              offset: Offset(0, 7),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(child: _CardLabel()),
                if (onClose != null)
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: SandSemantics(
                      identifier: PeopleSemanticsIds.inviteClose,
                      button: true,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(
                          Icons.close_rounded,
                          color: SandPalette.surface,
                          size: 18,
                        ),
                        onPressed: onClose,
                        tooltip: MaterialLocalizations.of(context)
                            .closeButtonTooltip,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(
                color: SandPalette.shadowSoft,
                borderRadius: BorderRadius.circular(AppConstants.radiusLG),
                border: Border.all(
                  color: SandPalette.surface.withValues(alpha: 0.07),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      code,
                      maxLines: 1,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: SandPalette.surface,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 5,
                          ),
                    ),
                  ),
                  SandSemantics(
                    identifier: PeopleSemanticsIds.inviteCopy,
                    button: true,
                    child: IconButton.filled(
                      tooltip: l.peopleWidgetsInviteCodeCopyTooltip,
                      onPressed: onCopyPressed,
                      style: IconButton.styleFrom(
                        backgroundColor: SandPalette.surface.withValues(
                          alpha: 0.15,
                        ),
                        foregroundColor: SandPalette.surface,
                        side: BorderSide(
                          color: SandPalette.surface.withValues(alpha: 0.25),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusMD,
                          ),
                        ),
                      ),
                      icon: const Icon(Icons.copy_rounded, size: 19),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _InviteActionButton(
              identifier: PeopleSemanticsIds.inviteShare,
              icon: Icons.share_rounded,
              label: l.peopleWidgetsInviteCodeShareButton,
              onPressed: onSharePressed,
            ),
            const SizedBox(height: 14),
            Center(
              child: Text(
                l.peopleWidgetsInviteCodeExpiresSuffix,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontSize: AppConstants.fontSizeNavLabel,
                  color: _softWhite,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardLabel extends StatelessWidget {
  const _CardLabel();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: SandPalette.surface.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(AppConstants.radiusSM),
          ),
          child: const Icon(
            Icons.key_rounded,
            color: SandPalette.surface,
            size: 16,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          l.peopleWidgetsInviteCodeCardLabel,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: SandPalette.surface.withValues(alpha: 0.78),
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _InviteActionButton extends StatelessWidget {
  const _InviteActionButton({
    required this.identifier,
    required this.icon,
    required this.label,
    required this.onPressed,
  });
  final String identifier;
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SandSemantics(
      identifier: identifier,
      button: true,
      child: FilledButton.icon(
        onPressed: onPressed,
        style: sandSecondaryButtonStyle(
          radius: AppConstants.radiusMD,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          minimumSize: const Size.fromHeight(48),
        ),
        icon: Icon(icon, size: 17),
        label: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
      ),
    );
  }
}
