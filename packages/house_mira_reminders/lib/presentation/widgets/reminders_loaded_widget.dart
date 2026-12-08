import 'package:flutter/material.dart';
import 'package:house_mira_core/theme/app_constants.dart';
import 'package:house_mira_reminders/domain/entities/reminder_entity.dart';
import 'package:house_mira_reminders/domain/utils/reminder_date_utils.dart';
import 'package:house_mira_reminders/presentation/widgets/reminder_widget.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:intl/intl.dart';

class RemindersLoadedWidget extends StatelessWidget {
  const RemindersLoadedWidget({required this.reminders, super.key});
  final List<ReminderEntity> reminders;

  @override
  Widget build(BuildContext context) {
    final groups = _groupByDay(context);

    return SliverPadding(
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          if (index == groups.length) {
            return const _EndNoteWidget();
          }
          final item = groups[index];
          if (item.isHeader) {
            return _DayHeader(
              label: item.label,
              type: item.headerType!,
              date: item.headerDate!,
            );
          }
          return ReminderWidget(
            key: Key(item.reminder!.id),
            reminder: item.reminder!,
            isFutureDay: item.isFutureDay,
          );
        }, childCount: groups.length + 1), // +1 for end note
      ),
    );
  }

  List<_ListEntry> _groupByDay(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final todayKey = ReminderDateUtils.dateKey(now);
    final tomorrowKey = ReminderDateUtils.dateKey(
      now.add(const Duration(days: 1)),
    );

    final todayList = <ReminderEntity>[];
    final tomorrowList = <ReminderEntity>[];
    final noDateList = <ReminderEntity>[];
    final laterMap = <String, List<ReminderEntity>>{};

    for (final reminder in reminders) {
      final date = ReminderDateUtils.parseDueDate(reminder.dueDate);
      if (date == null) {
        noDateList.add(reminder);
        continue;
      }
      final key = ReminderDateUtils.dateKey(date);
      if (key == todayKey) {
        todayList.add(reminder);
      } else if (key == tomorrowKey) {
        tomorrowList.add(reminder);
      } else {
        laterMap.putIfAbsent(key, () => []).add(reminder);
      }
    }

    final entries = <_ListEntry>[];

    if (noDateList.isNotEmpty) {
      entries
        ..add(
          _ListEntry.header(
            l.remindersLoadedSectionNoDate,
            _HeaderType.noDate,
            now,
          ),
        )
        ..addAll(
          noDateList.map(
            (r) => _ListEntry.reminder(r, isFutureDay: false),
          ),
        );
    }

    if (todayList.isNotEmpty) {
      entries
        ..add(
          _ListEntry.header(
            l.remindersLoadedSectionToday,
            _HeaderType.today,
            now,
          ),
        )
        ..addAll(
          todayList.map(
            (r) => _ListEntry.reminder(r, isFutureDay: false),
          ),
        );
    }

    if (tomorrowList.isNotEmpty) {
      final tomorrowDate = now.add(const Duration(days: 1));
      entries
        ..add(
          _ListEntry.header(
            l.remindersLoadedSectionTomorrow,
            _HeaderType.tomorrow,
            tomorrowDate,
          ),
        )
        ..addAll(
          tomorrowList.map(
            (r) => _ListEntry.reminder(r, isFutureDay: false),
          ),
        );
    }

    final keys = laterMap.keys.toList()..sort();
    for (final key in keys) {
      final date = ReminderDateUtils.parseDueDate(key);
      if (date != null) {
        // [_DayHeader] appends the month/day itself; keep the label to the
        // weekday so the date is not rendered twice.
        final label = DateFormat('EEEE').format(date);
        entries
          ..add(
            _ListEntry.header(label, _HeaderType.later, date),
          )
          ..addAll(
            laterMap[key]!.map(
              (r) => _ListEntry.reminder(r, isFutureDay: true),
            ),
          );
      }
    }

    return entries;
  }
}

enum _HeaderType { today, tomorrow, later, noDate }

class _ListEntry {
  const _ListEntry._(
    this.label,
    this.reminder,
    this.headerType,
    this.headerDate,
    this.isFutureDay,
  );

  factory _ListEntry.header(
    String label,
    _HeaderType type,
    DateTime date,
  ) => _ListEntry._(label, null, type, date, false);

  factory _ListEntry.reminder(
    ReminderEntity reminder, {
    required bool isFutureDay,
  }) => _ListEntry._('', reminder, null, null, isFutureDay);
  final String label;
  final ReminderEntity? reminder;
  final _HeaderType? headerType;
  final DateTime? headerDate;
  final bool isFutureDay;

  bool get isHeader => reminder == null;
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({
    required this.label,
    required this.type,
    required this.date,
  });
  final String label;
  final _HeaderType type;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final (icon, bgColor, textColor, borderColor) = switch (type) {
      _HeaderType.today => (
        Icons.circle_rounded,
        SandPalette.sand500,
        SandPalette.sand50,
        SandPalette.sand200,
      ),
      _HeaderType.tomorrow => (
        Icons.access_time_rounded,
        SandPalette.sand100,
        SandPalette.sand500,
        SandPalette.sand200,
      ),
      _HeaderType.later => (
        Icons.calendar_month_rounded,
        SandPalette.sand100,
        SandPalette.sand500,
        SandPalette.sand200,
      ),
      _HeaderType.noDate => (
        Icons.event_note_rounded,
        SandPalette.sand100,
        SandPalette.sand500,
        SandPalette.sand200,
      ),
    };

    final fullLabel = type == _HeaderType.noDate
        ? label
        : '$label · ${DateFormat('MMM d').format(date)}';

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 10),
      child: Row(
        children: [
          Expanded(child: Container(height: 1, color: borderColor)),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(AppConstants.radiusFull),
              border: Border.all(color: borderColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 10, color: textColor),
                const SizedBox(width: 6),
                Text(
                  fullLabel,
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeLabelSmall,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Container(height: 1, color: borderColor)),
        ],
      ),
    );
  }
}

class _EndNoteWidget extends StatelessWidget {
  const _EndNoteWidget();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Row(
        children: [
          const Expanded(
            child: ColoredBox(
              color: SandPalette.sand200,
              child: SizedBox(height: 1),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            l.remindersAllCaughtUp,
            style: const TextStyle(
              fontSize: AppConstants.fontSizeLabelSmall,
              color: SandPalette.sand300,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: ColoredBox(
              color: SandPalette.sand200,
              child: SizedBox(height: 1),
            ),
          ),
        ],
      ),
    );
  }
}
