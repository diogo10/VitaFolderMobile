import 'package:flutter/material.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_people/presentation/widgets/family_header_widget.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:intl/intl.dart';

class HomeSuccessHeaderWidget extends StatelessWidget {
  const HomeSuccessHeaderWidget({
    required this.role,
    required this.familyName,
    required this.activeMembers,
    required this.pendingReminders,
    super.key,
  });
  final String role;
  final String familyName;
  final int activeMembers;
  final int pendingReminders;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FamilyHeaderWidget(role: role),
        const SizedBox(height: 22),
        Text(
          DateFormat('EEEE, MMMM d', l.localeName).format(DateTime.now()),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: SandPalette.sand400,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _greeting(l),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: SandPalette.sand700,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (familyName.isNotEmpty)
          Text(
            familyName,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: SandPalette.sand700,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
        const SizedBox(height: 10),
        Text(
          l.homeSuccessActiveMembers(activeMembers, pendingReminders),
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: SandPalette.sand600),
        ),
      ],
    );
  }

  String _greeting(AppLocalizations l) {
    final hour = DateTime.now().hour;
    if (hour < 12) return l.homeSuccessGreetingMorning;
    if (hour < 18) return l.homeSuccessGreetingAfternoon;
    return l.homeSuccessGreetingEvening;
  }
}
