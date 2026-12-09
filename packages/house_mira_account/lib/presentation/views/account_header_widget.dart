import 'package:flutter/material.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/theme/theme_extensions.dart';

class AccountHeaderWidget extends StatelessWidget {
  const AccountHeaderWidget({
    required this.userName,
    required this.email,
    super.key,
  });
  final String userName;
  final String email;

  @override
  Widget build(BuildContext context) {
    const onSurface = SandPalette.sand700;

    return Padding(
      // The profile header is a card, not an edge-to-edge band: the sand
      // page background stays visible on every side.
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        decoration: BoxDecoration(
          color: SandPalette.surface,
          borderRadius: BorderRadius.circular(AppConstants.radiusXL),
          boxShadow: const [
            BoxShadow(
              color: SandPalette.shadowSoft,
              blurRadius: 16,
              offset: Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            const SizedBox(height: 24),
            Text(
              userName,
              style: context.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: onSurface,
              ),
            ),
            Text(
              email,
              style: context.textTheme.bodyMedium?.copyWith(
                color: onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }
}
