import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:house_mira_core/router/app_routes.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/theme/theme_extensions.dart';
import 'package:house_mira_core/widgets/sand/sand_button_style.dart';

class HomeEmptyFooterWidget extends StatelessWidget {
  const HomeEmptyFooterWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  l.homeEmptyFooterCircleTitle,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: TextButton(
                  onPressed: () => context.go(AppRoutes.people),
                  style: TextButton.styleFrom(
                    foregroundColor: SandPalette.sand700,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          l.homeEmptyFooterAddPeopleLink,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: SandPalette.sand700,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: SandPalette.sand700,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
          decoration: BoxDecoration(
            color: SandPalette.surface,
            borderRadius: BorderRadius.circular(AppConstants.radiusPill),
            border: Border.all(
              color: SandPalette.sand200,
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: SandPalette.sand500,
                  borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
                ),
                child: const Icon(
                  Icons.group_rounded,
                  size: 32,
                  color: SandPalette.sand500,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l.homeEmptyFooterNoMembersTitle,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: SandPalette.sand700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                l.homeEmptyFooterNoMembersDescription,
                style: context.textTheme.bodySmall?.copyWith(
                  color: SandPalette.sand600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => context.go(AppRoutes.people),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: Text(l.homeEmptyFooterAddMemberButton),
                  style: sandPrimaryButtonStyle(
                    radius: AppConstants.radiusSheet,
                    padding: const EdgeInsets.symmetric(vertical: 14),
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
