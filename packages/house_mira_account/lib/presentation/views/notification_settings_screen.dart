import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/widgets/sand/sand_header.dart';
import 'package:house_mira_account/presentation/cubit/notification_settings_cubit.dart';
import 'package:house_mira_account/presentation/cubit/notification_settings_state.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/theme/theme_extensions.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key, this.showTestAction = false});

  /// Dev-only diagnostic gate for the "send test notification" action.
  ///
  /// True only for dev-flavor debug builds (wired in `main`); staging/prod
  /// and profile/release builds always pass false so the action stays
  /// hidden. Defaults to false so forgetting to wire it hides the action
  /// instead of leaking it.
  final bool showTestAction;

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(context.read<NotificationSettingsCubit>().loadSettings());
  }

  void _sendTestNotification(BuildContext context, AppLocalizations l) {
    unawaited(
      context.read<NotificationSettingsCubit>().sendTestNotification(
        title: l.notificationSettingsTestNotificationTitle,
        body: l.notificationSettingsTestNotificationBody,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: SandPalette.sand50,
      body: SafeArea(
        child: Column(
          children: [
            SandHeader(title: l.notificationSettingsTitle),
            Expanded(
              child:
                  BlocConsumer<
                    NotificationSettingsCubit,
                    NotificationSettingsState
                  >(
                    listener: (context, state) {
                      if (state is NotificationSettingsLoaded) {
                        if (state.permissionDenied != null) {
                          final deniedPermanently =
                              state.permissionDenied ==
                              NotificationPermissionDenied.permanentlyDenied;
                          final permanentlyDeniedMessage =
                              l.notificationSettingsPermissionPermanentlyDenied;
                          final deniedMessage = deniedPermanently
                              ? permanentlyDeniedMessage
                              : l.notificationSettingsPermissionDenied;
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(
                              SnackBar(content: Text(deniedMessage)),
                            );
                        }
                        if (state.testResult != null) {
                          final message =
                              state.testResult == NotificationTestResult.sent
                              ? l.notificationSettingsTestSent
                              : l.notificationSettingsTestFailed;
                          ScaffoldMessenger.of(context)
                            ..hideCurrentSnackBar()
                            ..showSnackBar(SnackBar(content: Text(message)));
                        }
                      }
                    },
                    builder: (context, state) {
                      if (state is NotificationSettingsLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (state is NotificationSettingsError) {
                        return Center(child: Text(l.notificationSettingsError));
                      }

                      final loaded = state as NotificationSettingsLoaded;
                      final enableSubtitle =
                          l.notificationSettingsEnableNotificationsSubtitle;
                      return ListView(
                        padding: const EdgeInsets.all(24),
                        children: [
                          Text(
                            l.notificationSettingsSection,
                            style: context.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: SandPalette.sand600,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 12),
                          // The shadow lives on the outer Container; the card
                          // colour is painted by Material so the tile's ink
                          // splashes stay visible (a coloured DecoratedBox
                          // between a ListTile and its Material hides them).
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusPill,
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  color: SandPalette.shadowSoft,
                                  blurRadius: 16,
                                  offset: Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Material(
                              color: SandPalette.surface,
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusPill,
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                children: [
                                  SwitchListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 20,
                                      vertical: 8,
                                    ),
                                    secondary: const _SettingsIcon(
                                      icon: Icons.notifications_active_rounded,
                                      color: SandPalette.sand500,
                                    ),
                                    title: Text(
                                      l.notificationSettingsEnableNotifications,
                                      style: context.textTheme.titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    subtitle: Text(
                                      enableSubtitle,
                                      style: context.textTheme.bodySmall
                                          ?.copyWith(
                                            color: SandPalette.sand700
                                                .withValues(alpha: 0.7),
                                          ),
                                    ),
                                    value: loaded.notificationsEnabled,
                                    onChanged: (value) => context
                                        .read<NotificationSettingsCubit>()
                                        .setNotificationsEnabled(
                                          enabled: value,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          if (widget.showTestAction) ...[
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusPill,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: SandPalette.shadowSoft.withValues(
                                      alpha: 0.06,
                                    ),
                                    blurRadius: 16,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Material(
                                color: SandPalette.surface,
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusPill,
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 8,
                                  ),
                                  leading: const _SettingsIcon(
                                    icon: Icons.send_rounded,
                                    color: SandPalette.sand500,
                                  ),
                                  title: Text(
                                    l.notificationSettingsTestAction,
                                    style: context.textTheme.titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  subtitle: Text(
                                    l.notificationSettingsTestSubtitle,
                                    style: context.textTheme.bodySmall
                                        ?.copyWith(
                                          color: SandPalette.sand700.withValues(
                                            alpha: 0.7,
                                          ),
                                        ),
                                  ),
                                  trailing: const Icon(
                                    Icons.chevron_right_rounded,
                                  ),
                                  onTap: () =>
                                      _sendTestNotification(context, l),
                                ),
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsIcon extends StatelessWidget {
  const _SettingsIcon({required this.icon, required this.color});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppConstants.radiusLG),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}
