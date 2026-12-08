import 'package:flutter/material.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/semantics/semantics_identifiers.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/widgets/sand/sand_semantics.dart';

class PendingInviteCardWidget extends StatelessWidget {
  const PendingInviteCardWidget({
    required this.email,
    required this.sentAtLabel,
    super.key,
    this.onResendPressed,
  });
  final String email;
  final String sentAtLabel;
  final VoidCallback? onResendPressed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    const orange = AccentColors.amberInk;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AccentColors.amberSoft,
        borderRadius: BorderRadius.circular(AppConstants.radiusLG),
        border: Border.all(color: AccentColors.amberBorder),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              color: AccentColors.amberTile,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.schedule_rounded,
              color: AccentColors.amberIcon,
              size: 17,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.peopleWidgetsPendingInviteCardTitle,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: AccentColors.amberInk,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l.peopleWidgetsPendingInviteSent(email, sentAtLabel),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: orange,
                    fontSize: AppConstants.fontSizeLabelSmall,
                  ),
                ),
              ],
            ),
          ),
          SandSemantics(
            identifier: PeopleSemanticsIds.pendingInviteResend,
            button: true,
            child: TextButton(
              onPressed: onResendPressed,
              style: TextButton.styleFrom(
                foregroundColor: orange,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                minimumSize: const Size(0, 40),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                l.peopleWidgetsPendingInviteResendButton,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: AppConstants.fontSizeLabelSmall,
                  fontWeight: FontWeight.w800,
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
