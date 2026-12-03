import 'package:flutter/material.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/theme/theme_extensions.dart';

class HomeEmptyInviteCardWidget extends StatelessWidget {
  const HomeEmptyInviteCardWidget({
    required this.onSharePressed,
    super.key,
  });
  final VoidCallback onSharePressed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final details = Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Icon(
            Icons.person_add_alt_1_rounded,
            color: Colors.white,
            size: 26,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.homeEmptyInviteInviteParentTitle,
                overflow: TextOverflow.ellipsis,
                style: context.textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                l.homeEmptyInviteInviteParentSubtitle,
                style: context.textTheme.bodySmall?.copyWith(
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final shareButton = ElevatedButton.icon(
      onPressed: onSharePressed,
      icon: const Icon(
        Icons.share_rounded,
        size: 18,
      ),
      label: Text(l.homeEmptyInviteShareButton),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: context.colorScheme.primary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 12,
        ),
        elevation: 0,
      ),
    );

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: context.colorScheme.primary,
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      // Narrow phones cannot fit the icon, copy and share button on one
      // row (Portuguese labels are wider than English). Stack the button
      // below the copy instead of letting the Row overflow.
      child: LayoutBuilder(
        builder: (context, constraints) {
          if (constraints.maxWidth < 300) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                details,
                const SizedBox(height: 16),
                shareButton,
              ],
            );
          }
          return Row(
            children: [
              Expanded(child: details),
              const SizedBox(width: 12),
              shareButton,
            ],
          );
        },
      ),
    );
  }
}
