import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/semantics/semantics_identifiers.dart';
import 'package:house_mira_core/theme/sand_palette.dart';
import 'package:house_mira_reminders/domain/entities/reminder_entity.dart';
import 'package:house_mira_reminders/domain/entities/reminder_type.dart';
import 'package:house_mira_reminders/presentation/cubit/reminders_cubit.dart';
import 'package:house_mira_reminders/presentation/cubit/reminders_state.dart';
import 'package:house_mira_reminders/presentation/widgets/reminder_widget.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemindersCubit extends Mock implements RemindersCubit {}

void main() {
  late _MockRemindersCubit cubit;

  setUp(() {
    cubit = _MockRemindersCubit();
    when(() => cubit.state).thenReturn(ReminderInitialState());
    when(() => cubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => cubit.removeReminder(any())).thenAnswer((_) async {});
  });

  Widget pumpApp(ReminderEntity reminder, {bool isFutureDay = false}) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: BlocProvider<RemindersCubit>.value(
        value: cubit,
        child: Scaffold(
          body: ReminderWidget(reminder: reminder, isFutureDay: isFutureDay),
        ),
      ),
    );
  }

  Future<void> withSemantics(
    WidgetTester tester,
    Future<void> Function() body,
  ) async {
    final handle = tester.ensureSemantics();
    try {
      await body();
    } finally {
      handle.dispose();
    }
  }

  String fmt(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  ReminderEntity makeReminder({
    String id = '1',
    String title = 'Water the plants',
    String body = '',
    ReminderType type = ReminderType.chores,
    String dueDate = '',
    String repeatRule = 'never',
    String createdBy = 'Mom',
  }) {
    return ReminderEntity(
      id: id,
      title: title,
      body: body,
      type: type,
      dueDate: dueDate,
      repeatRule: repeatRule,
      status: 'pending',
      createdBy: createdBy,
      createdAt: '',
    );
  }

  RoundedRectangleBorder cardShape(WidgetTester tester) {
    final card = tester.widget<Material>(
      find.byWidgetPredicate(
        (widget) =>
            widget is Material && widget.shape is RoundedRectangleBorder,
      ),
    );
    return card.shape! as RoundedRectangleBorder;
  }

  AppLocalizations localizations(WidgetTester tester) =>
      AppLocalizations.of(tester.element(find.byType(ReminderWidget)))!;

  group('ReminderWidget display rules', () {
    testWidgets('overdue reminder keeps its due time and type badge', (
      tester,
    ) async {
      await tester.pumpWidget(
        pumpApp(makeReminder(dueDate: '01/01/2020 09:30')),
      );

      expect(find.text('Water the plants'), findsOneWidget);
      expect(find.text('09:30'), findsNWidgets(2));
      expect(find.text('Mom'), findsOneWidget);
      // Main icon and type badge both use the chores glyph.
      expect(find.byIcon(Icons.cleaning_services_rounded), findsNWidgets(2));
      expect(cardShape(tester).side.color, SandPalette.sand100);
    });

    testWidgets('today reminder shows the due time', (tester) async {
      final today = fmt(DateTime.now());
      await tester.pumpWidget(pumpApp(makeReminder(dueDate: '$today 14:45')));

      expect(find.text('14:45'), findsNWidgets(2));
      expect(find.text('All day'), findsNothing);
      expect(find.text('No date'), findsNothing);
    });

    testWidgets('future-day reminder uses the future border color', (
      tester,
    ) async {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      await tester.pumpWidget(
        pumpApp(
          makeReminder(dueDate: '${fmt(tomorrow)} 10:00'),
          isFutureDay: true,
        ),
      );

      expect(find.text('10:00'), findsNWidgets(2));
      expect(cardShape(tester).side.color, SandPalette.sand200);
    });

    testWidgets('non-future reminder uses the default border color', (
      tester,
    ) async {
      await tester.pumpWidget(
        pumpApp(makeReminder(dueDate: '${fmt(DateTime.now())} 10:00')),
      );

      expect(cardShape(tester).side.color, SandPalette.sand100);
    });

    testWidgets('date-only reminder shows the all-day chip', (tester) async {
      await tester.pumpWidget(
        pumpApp(makeReminder(dueDate: fmt(DateTime.now()))),
      );

      final l = localizations(tester);
      expect(find.text(l.remindersLoadedSectionAllDay), findsOneWidget);
      expect(find.text(l.remindersLoadedSectionNoDate), findsNothing);
    });

    testWidgets('undated reminder shows the no-date chip', (tester) async {
      await tester.pumpWidget(pumpApp(makeReminder()));

      final l = localizations(tester);
      expect(find.text(l.remindersLoadedSectionNoDate), findsOneWidget);
      expect(find.text(l.remindersLoadedSectionAllDay), findsNothing);
    });

    testWidgets('recurring reminders prefix the time with the repeat rule', (
      tester,
    ) async {
      await tester.pumpWidget(pumpApp(makeReminder()));
      final l = localizations(tester);
      final cases = {
        'daily': l.createReminderRepeatDaily,
        'weekly': l.createReminderRepeatWeekly,
        'monthly': l.createReminderRepeatMonthly,
        'yearly': l.createReminderRepeatYearly,
      };

      for (final entry in cases.entries) {
        await tester.pumpWidget(
          pumpApp(
            makeReminder(
              dueDate: '${fmt(DateTime.now())} 09:30',
              repeatRule: entry.key,
            ),
          ),
        );
        await tester.pump();

        expect(
          find.text('${entry.value} · 09:30'),
          findsOneWidget,
          reason: entry.key,
        );
      }
    });

    testWidgets('unknown repeat rule only shows the time', (tester) async {
      await tester.pumpWidget(
        pumpApp(
          makeReminder(
            dueDate: '${fmt(DateTime.now())} 09:30',
            repeatRule: 'fortnightly',
          ),
        ),
      );

      expect(find.text('09:30'), findsNWidgets(2));
      expect(find.textContaining(' · '), findsNothing);
    });

    testWidgets(
      'renders the assignee initial and falls back to a question mark',
      (tester) async {
        await tester.pumpWidget(pumpApp(makeReminder()));
        expect(find.text('Mom'), findsOneWidget);
        expect(find.text('M'), findsOneWidget);

        await tester.pumpWidget(pumpApp(makeReminder(createdBy: '')));
        await tester.pump();
        expect(find.text('?'), findsOneWidget);
      },
    );
  });

  group('ReminderWidget badges', () {
    testWidgets('shows the correct main and badge icon per type', (
      tester,
    ) async {
      final cases = [
        (
          type: ReminderType.chores,
          icon: Icons.cleaning_services_rounded,
          badge: Icons.cleaning_services_rounded,
          count: 2,
        ),
        (
          type: ReminderType.appointment,
          icon: Icons.event_available_rounded,
          badge: Icons.event_available_rounded,
          count: 2,
        ),
        (
          type: ReminderType.birthday,
          icon: Icons.cake_rounded,
          badge: Icons.card_giftcard_rounded,
          count: 1,
        ),
        (
          type: ReminderType.renewal,
          icon: Icons.autorenew_rounded,
          badge: Icons.event_available_rounded,
          count: 1,
        ),
        (
          type: ReminderType.vaccine,
          icon: Icons.vaccines_rounded,
          badge: Icons.event_available_rounded,
          count: 1,
        ),
        (
          type: ReminderType.reimbursement,
          icon: Icons.receipt_long_rounded,
          badge: Icons.receipt_long_rounded,
          count: 2,
        ),
        (
          type: ReminderType.custom,
          icon: Icons.sticky_note_2_rounded,
          badge: Icons.sticky_note_2_rounded,
          count: 2,
        ),
      ];

      for (final item in cases) {
        await tester.pumpWidget(pumpApp(makeReminder(type: item.type)));
        await tester.pump();

        expect(
          find.byIcon(item.icon),
          findsNWidgets(item.count),
          reason: '${item.type} main icon',
        );
        expect(
          find.byIcon(item.badge),
          findsNWidgets(item.count),
          reason: '${item.type} badge icon',
        );
      }
    });

    testWidgets('birthday reminders use the birthday border', (tester) async {
      await tester.pumpWidget(
        pumpApp(makeReminder(type: ReminderType.birthday)),
      );

      expect(cardShape(tester).side.color, ReminderTypeColors.bday100);
    });
  });

  group('ReminderWidget card menu', () {
    testWidgets('tapping the card opens the edit and remove menu', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        await tester.pumpWidget(pumpApp(makeReminder()));

        await tester.tap(find.text('Water the plants'));
        await tester.pumpAndSettle();

        final l = localizations(tester);
        expect(find.text(l.createReminderTitleEdit), findsOneWidget);
        expect(
          find.bySemanticsIdentifier(RemindersSemanticsIds.menuEdit),
          findsOneWidget,
        );
        expect(
          find.bySemanticsIdentifier(RemindersSemanticsIds.menuRemove),
          findsOneWidget,
        );
      });
    });

    testWidgets('tapping the trailing menu button opens the same menu', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        await tester.pumpWidget(pumpApp(makeReminder()));

        await tester.tap(
          find.bySemanticsIdentifier(RemindersSemanticsIds.menu('1')),
        );
        await tester.pumpAndSettle();

        expect(
          find.bySemanticsIdentifier(RemindersSemanticsIds.menuEdit),
          findsOneWidget,
        );
        expect(
          find.bySemanticsIdentifier(RemindersSemanticsIds.menuRemove),
          findsOneWidget,
        );
      });
    });

    testWidgets('cancelling the delete dialog keeps the reminder', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        await tester.pumpWidget(pumpApp(makeReminder()));
        final l = localizations(tester);

        await tester.tap(
          find.bySemanticsIdentifier(RemindersSemanticsIds.menu('1')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.bySemanticsIdentifier(RemindersSemanticsIds.menuRemove),
        );
        await tester.pumpAndSettle();

        expect(find.text(l.reminderDeleteDialogTitle), findsOneWidget);
        expect(
          find.text(l.reminderDeleteDialogMessage('Water the plants')),
          findsOneWidget,
        );

        await tester.tap(
          find.bySemanticsIdentifier(RemindersSemanticsIds.deleteCancel),
        );
        await tester.pumpAndSettle();

        expect(find.text(l.reminderDeleteDialogTitle), findsNothing);
        verifyNever(() => cubit.removeReminder(any()));
      });
    });

    testWidgets('confirming the delete dialog removes the reminder', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        await tester.pumpWidget(pumpApp(makeReminder()));
        final l = localizations(tester);

        await tester.tap(
          find.bySemanticsIdentifier(RemindersSemanticsIds.menu('1')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.bySemanticsIdentifier(RemindersSemanticsIds.menuRemove),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.bySemanticsIdentifier(RemindersSemanticsIds.deleteConfirm),
        );
        await tester.pumpAndSettle();

        expect(find.text(l.reminderDeleteDialogTitle), findsNothing);
        verify(() => cubit.removeReminder('1')).called(1);
      });
    });
  });
}
