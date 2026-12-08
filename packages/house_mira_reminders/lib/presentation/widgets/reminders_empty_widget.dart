import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:house_mira_core/auth/auth_service.dart';
import 'package:house_mira_core/router/app_routes.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/widgets/sand/sand_button_style.dart';
import 'package:house_mira_reminders/navigation/create_reminder_route.dart';
import 'package:house_mira_reminders/presentation/cubit/reminders_cubit.dart';
import 'package:house_mira_reminders/presentation/widgets/reminders_suggestions_cards_widget.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/semantics/semantics_identifiers.dart';
import 'package:house_mira_core/theme/theme_extensions.dart';
import 'package:house_mira_core/widgets/sand/sand_semantics.dart';

class RemindersEmptyWidget extends StatelessWidget {
  const RemindersEmptyWidget({super.key, this.isLoading = false});
  final bool isLoading;

  Future<void> _handleCreateReminderPressed(BuildContext context) async {
    final authService = context.read<AuthService>();
    if (!authService.isLoggedIn()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.needToBeLoggedIn)),
      );
      return;
    }
    final hasFamily = await context.read<RemindersCubit>().hasFamily();
    if (!context.mounted) return;
    if (!hasFamily) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.createReminderErrorNoFamily,
          ),
        ),
      );
      context.go(AppRoutes.people);
      return;
    }
    await const CreateReminderRoute.create().push(context);
  }

  @override
  Widget build(BuildContext context) {
    final primaryColor = SandPalette.sand500;
    final onSurface = SandPalette.sand700;
    final l = AppLocalizations.of(context)!;

    return Stack(
      children: [
        Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 32,
                  ),
                  decoration: BoxDecoration(
                    color: SandPalette.surface,
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusPill,
                    ),
                    border: Border.all(
                      color: onSurface.withValues(alpha: 0.08),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: primaryColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusSheet,
                          ),
                        ),
                        child: Icon(
                          Icons.notifications_rounded,
                          size: 32,
                          color: primaryColor,
                        ),
                      ),
                      const SizedBox(height: 26),
                      Text(
                        l.remindersEmptyTitle,
                        style: context.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: onSurface,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l.remindersEmptyDescription,
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: onSurface.withValues(alpha: 0.7),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: SandSemantics(
                          identifier: RemindersSemanticsIds.emptyCreate,
                          button: true,
                          child: ElevatedButton.icon(
                            onPressed: () =>
                                _handleCreateReminderPressed(context),
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: Text(l.remindersEmptyCreateButton),
                            style: sandPrimaryButtonStyle(
                              radius: AppConstants.radiusSheet,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(
                          left: 24,
                          right: 24,
                          bottom: 8,
                        ),
                        child: Text(
                          l.remindersEmptySuggestionsTitle,
                          style: context.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                          textAlign: TextAlign.start,
                        ),
                      ),
                    ),
                  ],
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: RemindersSuggestionsCardsWidget(),
                ),
              ],
            ),
          ),
        ),
        if (isLoading)
          const Positioned(
            top: 0,
            left: 24,
            right: 24,
            child: LinearProgressIndicator(),
          ),
      ],
    );
  }
}
