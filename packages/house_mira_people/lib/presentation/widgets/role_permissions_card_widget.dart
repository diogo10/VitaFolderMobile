import 'package:flutter/material.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';

class RolePermissionsCardWidget extends StatelessWidget {
  const RolePermissionsCardWidget({super.key, this.onLearnMorePressed});
  final VoidCallback? onLearnMorePressed;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SandPalette.sand100,
        borderRadius: BorderRadius.circular(AppConstants.radiusLG),
        border: Border.all(color: SandPalette.sand200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.info_rounded,
              size: 17,
              color: SandPalette.sand400,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.peopleWidgetsRolePermissionsTitle,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: SandPalette.sand600,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  l.peopleWidgetsRolePermissionsDescription,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: SandPalette.sand400,
                    fontSize: AppConstants.fontSizeLabelSmall,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 4),
                TextButton(
                  onPressed: onLearnMorePressed,
                  style: TextButton.styleFrom(
                    foregroundColor: SandPalette.sand600,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 30),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    l.peopleWidgetsRolePermissionsLearnMore,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: AppConstants.fontSizeLabelSmall,
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
