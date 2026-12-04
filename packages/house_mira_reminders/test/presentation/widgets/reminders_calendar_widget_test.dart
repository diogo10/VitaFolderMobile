import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_mira_reminders/domain/entities/reminder_entity.dart';
import 'package:house_mira_reminders/domain/entities/reminder_type.dart';
import 'package:house_mira_reminders/presentation/widgets/reminders_calendar_widget.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:intl/intl.dart';

void main() {
  group('RemindersCalendarWidget', () {
    Widget pumpApp(List<ReminderEntity> reminders) {
      return MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: RemindersCalendarWidget(reminders: reminders)),
      );
    }

    String fmt(DateTime d) {
      final day = d.day.toString().padLeft(2, '0');
      final month = d.month.toString().padLeft(2, '0');
      return '$day/$month/${d.year}';
    }

    ReminderEntity makeReminder(
      String id,
      String dueDate, {
      String repeatRule = 'never',
    }) => ReminderEntity(
      title: 'Reminder $id',
      body: '',
      id: id,
      type: ReminderType.appointment,
      dueDate: dueDate,
      repeatRule: repeatRule,
      status: 'pending',
      createdBy: '',
      createdAt: '',
    );

    testWidgets('shows current month in header', (tester) async {
      await tester.pumpWidget(pumpApp([]));
      final expected = DateFormat('MMMM yyyy').format(DateTime.now());
      expect(find.text(expected), findsOneWidget);
    });

    testWidgets('tapping a day with reminders lists them below', (
      tester,
    ) async {
      final now = DateTime.now();
      await tester.pumpWidget(pumpApp([makeReminder('1', fmt(now))]));

      await tester.tap(find.text('${now.day}'));
      await tester.pumpAndSettle();

      expect(find.text('Reminder 1'), findsOneWidget);
    });

    testWidgets('tapping a day lists a reminder that has a time set', (
      tester,
    ) async {
      final now = DateTime.now();
      await tester.pumpWidget(
        pumpApp([makeReminder('1', '${fmt(now)} 14:00')]),
      );

      await tester.tap(find.text('${now.day}'));
      await tester.pumpAndSettle();

      expect(find.text('Reminder 1'), findsOneWidget);
    });

    testWidgets('tapping a day lists a reminder with empty repeat rule', (
      tester,
    ) async {
      final now = DateTime.now();
      await tester.pumpWidget(
        pumpApp([makeReminder('1', fmt(now), repeatRule: '')]),
      );

      await tester.tap(find.text('${now.day}'));
      await tester.pumpAndSettle();

      expect(find.text('Reminder 1'), findsOneWidget);
    });

    testWidgets('shows empty day message when no reminders on the day', (
      tester,
    ) async {
      final now = DateTime.now();
      await tester.pumpWidget(pumpApp([]));

      await tester.tap(find.text('${now.day}'));
      await tester.pumpAndSettle();

      final l = AppLocalizations.of(
        tester.element(find.byType(RemindersCalendarWidget)),
      )!;
      expect(find.text(l.remindersCalendarEmptyDay), findsOneWidget);
    });

    testWidgets('selecting a day filters to that day and swaps on reselect', (
      tester,
    ) async {
      final now = DateTime.now();
      final first = DateTime(now.year, now.month, 10);
      final second = DateTime(now.year, now.month, 11);
      await tester.pumpWidget(
        pumpApp([
          makeReminder('1', fmt(first)),
          makeReminder('2', fmt(second)),
        ]),
      );

      await tester.tap(find.text('10'));
      await tester.pumpAndSettle();
      expect(find.text('Reminder 1'), findsOneWidget);
      expect(find.text('Reminder 2'), findsNothing);

      await tester.tap(find.text('11'));
      await tester.pumpAndSettle();
      expect(find.text('Reminder 2'), findsOneWidget);
      expect(find.text('Reminder 1'), findsNothing);
    });

    testWidgets('recurring reminder appears on a later selected day', (
      tester,
    ) async {
      final now = DateTime.now();
      final dueDay = DateTime(now.year, now.month);
      await tester.pumpWidget(
        pumpApp([makeReminder('1', fmt(dueDay), repeatRule: 'daily')]),
      );

      await tester.tap(find.text('10'));
      await tester.pumpAndSettle();

      expect(find.text('Reminder 1'), findsOneWidget);
    });

    testWidgets('navigates to next and previous month', (tester) async {
      await tester.pumpWidget(pumpApp([]));
      final now = DateTime.now();
      final nextMonth = DateFormat(
        'MMMM yyyy',
      ).format(DateTime(now.year, now.month + 1));
      final currentMonth = DateFormat('MMMM yyyy').format(now);

      await tester.tap(find.byIcon(Icons.chevron_right_rounded));
      await tester.pump();
      expect(find.text(nextMonth), findsOneWidget);

      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      await tester.pump();
      expect(find.text(currentMonth), findsOneWidget);
    });
  });
}
