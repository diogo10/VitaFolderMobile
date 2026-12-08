import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:house_mira_core/router/app_routes.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/theme/theme_extensions.dart';
import 'package:house_mira_core/widgets/sand/sand_button_style.dart';

class HomeEmptyRemindersWidget extends StatelessWidget {
  const HomeEmptyRemindersWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  l.homeEmptyRemindersSectionTitle,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 28),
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
                  Icons.notifications_rounded,
                  size: 28,
                  color: SandPalette.sand500,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l.homeEmptyRemindersEmptyTitle,
                style: context.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: SandPalette.sand700,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              Text(
                l.homeEmptyRemindersEmptyDescription,
                style: context.textTheme.bodySmall?.copyWith(
                  color: SandPalette.sand600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => context.go(AppRoutes.reminders),
                  icon: const Icon(
                    Icons.add_rounded,
                    size: 18,
                  ),
                  label: Text(l.homeEmptyRemindersCreateButton),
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
