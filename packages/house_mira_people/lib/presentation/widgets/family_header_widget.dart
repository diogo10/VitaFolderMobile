import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:house_mira_core/router/app_routes.dart';
import 'package:house_mira_core/semantics/semantics_identifiers.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_core/widgets/sand/sand_semantics.dart';
import 'package:house_mira_core/generated/app_localizations.dart';

class FamilyHeaderWidget extends StatelessWidget {
  const FamilyHeaderWidget({
    super.key,
    this.role,
    this.showNotificationIcon = true,
    this.showProfileIcon = true,
  });
  final String? role;
  final bool showNotificationIcon;
  final bool showProfileIcon;

  static const _brown = SandPalette.sand600;
  static const _cream = SandPalette.sand100;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    if (!showNotificationIcon && !showProfileIcon) {
      return const SizedBox.shrink();
    }
    return Row(
      children: [
        const SizedBox(width: 8),
        const Spacer(),
        if (showNotificationIcon) ...[
          Stack(
            clipBehavior: Clip.none,
            children: [
              SandSemantics(
                identifier: PeopleSemanticsIds.headerNotifications,
                button: true,
                child: IconButton.filled(
                  tooltip: l.peopleWidgetsFamilyHeaderNotificationsTooltip,
                  onPressed: () => context.go(AppRoutes.reminders),
                  style: IconButton.styleFrom(
                    backgroundColor: _cream,
                    foregroundColor: _brown,
                  ),
                  icon: const Icon(Icons.notifications_rounded, size: 20),
                ),
              ),
              const Positioned(
                right: 8,
                top: 8,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AccentColors.amberIcon,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox.square(dimension: 6),
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),
        ],
        if (showProfileIcon)
          Semantics(
            identifier: PeopleSemanticsIds.headerProfile,
            button: true,
            label: l.peopleWidgetsFamilyHeaderProfileSemantics,
            child: InkWell(
              onTap: () => context.go(AppRoutes.account),
              customBorder: const CircleBorder(),
              child: const CircleAvatar(
                radius: 20,
                backgroundColor: _cream,
                child: Icon(
                  Icons.person_rounded,
                  color: SandPalette.sand600,
                  size: 24,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
