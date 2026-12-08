import 'package:flutter/material.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/theme/theme_extensions.dart';
import 'package:house_mira_core/widgets/sand/sand_button_style.dart';

class HomeEmptyActionCardWidget extends StatelessWidget {
  const HomeEmptyActionCardWidget({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.buttonLabel,
    required this.onPressed,
    super.key,
  });
  final IconData icon;
  final String title;
  final String subtitle;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: SandPalette.surface,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusXL),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: SandPalette.sand500,
                    borderRadius: BorderRadius.circular(AppConstants.radiusLG),
                  ),
                  child: Icon(
                    icon,
                    size: 24,
                    color: SandPalette.sand500,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: SandPalette.sand700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        subtitle,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: SandPalette.sand600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onPressed,
              style: sandPrimaryButtonStyle(
                radius: AppConstants.radiusSheet,
                minimumSize: const Size(0, 44),
              ),
              child: Text(
                buttonLabel,
                style: context.textTheme.labelLarge?.copyWith(
                  color: SandPalette.surface,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
