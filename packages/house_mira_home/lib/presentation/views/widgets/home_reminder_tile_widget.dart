import 'package:flutter/material.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_reminders/domain/entities/reminder_entity.dart';
import 'package:house_mira_reminders/domain/entities/reminder_type.dart';
import 'package:house_mira_reminders/domain/utils/reminder_date_utils.dart';
import 'package:house_mira_core/generated/app_localizations.dart';

class HomeReminderTileWidget extends StatelessWidget {
  const HomeReminderTileWidget({required this.reminder, super.key});
  final ReminderEntity reminder;

  @override
  Widget build(BuildContext context) {
    final typeColor = _typeColor();
    final iconData = _typeIcon(reminder.type);
    final timeLabel = ReminderDateUtils.extractTimeLabel(reminder.dueDate);
    final hasDueDate = ReminderDateUtils.hasDueDate(reminder.dueDate);
    final chipLabel =
        timeLabel ??
        (hasDueDate
            ? null
            : AppLocalizations.of(context)?.homeSuccessRemindersNoDate);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: SandPalette.surface,
        borderRadius: BorderRadius.circular(AppConstants.radiusSheet),
        border: Border.all(
          color: SandPalette.sand200,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: typeColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(AppConstants.radiusLG),
            ),
            child: Icon(iconData, size: 22, color: typeColor),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reminder.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: SandPalette.sand700,
                  ),
                ),
                if (reminder.body.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    reminder.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: SandPalette.sand600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (chipLabel != null) ...[
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: typeColor.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(AppConstants.radiusMD),
              ),
              child: Text(
                chipLabel,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: typeColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _typeColor() {
    switch (reminder.type) {
      case ReminderType.renewal:
        return ReminderTypeColors.renewal600;
      case ReminderType.appointment:
        return ReminderTypeColors.appts600;
      case ReminderType.vaccine:
        return ReminderTypeColors.vaccine600;
      case ReminderType.reimbursement:
        return ReminderTypeColors.reimb600;
      case ReminderType.birthday:
        return ReminderTypeColors.bday600;
      case ReminderType.chores:
        return ReminderTypeColors.chores600;
      case ReminderType.custom:
        return ReminderTypeColors.custom600;
    }
  }

  IconData _typeIcon(ReminderType type) {
    switch (type) {
      case ReminderType.renewal:
        return Icons.autorenew_rounded;
      case ReminderType.appointment:
        return Icons.event_available_rounded;
      case ReminderType.vaccine:
        return Icons.vaccines_rounded;
      case ReminderType.reimbursement:
        return Icons.receipt_long_rounded;
      case ReminderType.birthday:
        return Icons.cake_rounded;
      case ReminderType.chores:
        return Icons.cleaning_services_rounded;
      case ReminderType.custom:
        return Icons.sticky_note_2_rounded;
    }
  }
}
