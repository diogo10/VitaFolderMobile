import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/semantics/semantics_identifiers.dart';
import 'package:house_mira_reminders/domain/entities/reminder_type.dart';
import 'package:house_mira_reminders/presentation/widgets/filter_bottom_sheet.dart';

void main() {
  Widget pumpSheet({
    Set<ReminderType> selectedTypes = const {},
    Map<ReminderType, int> typeCounts = const {},
    ValueChanged<Set<ReminderType>>? onApply,
  }) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: FilterBottomSheet(
          selectedTypes: selectedTypes,
          typeCounts: typeCounts,
          onApply: onApply ?? (_) {},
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

  Finder option(ReminderType type) =>
      find.bySemanticsIdentifier(RemindersSemanticsIds.filterOption(type.name));

  Finder countBadge(ReminderType type, int count) =>
      find.descendant(of: option(type), matching: find.text('$count'));

  Checkbox checkbox(WidgetTester tester, ReminderType type) =>
      tester.widget<Checkbox>(
        find.descendant(of: option(type), matching: find.byType(Checkbox)),
      );

  group('FilterBottomSheet', () {
    testWidgets('renders every filter option with its counter', (tester) async {
      await withSemantics(tester, () async {
        await tester.pumpWidget(
          pumpSheet(
            typeCounts: {
              ReminderType.chores: 3,
              ReminderType.appointment: 2,
              ReminderType.birthday: 1,
              ReminderType.renewal: 4,
              ReminderType.vaccine: 0,
              ReminderType.reimbursement: 5,
              ReminderType.custom: 6,
            },
          ),
        );

        final l = AppLocalizations.of(
          tester.element(find.byType(FilterBottomSheet)),
        )!;

        for (final label in [
          l.remindersFilterChores,
          l.remindersFilterAppointments,
          l.remindersFilterBirthdays,
          l.remindersFilterRenewal,
          l.remindersFilterVaccine,
          l.remindersFilterReimbursement,
          l.remindersFilterCustom,
        ]) {
          expect(find.text(label), findsOneWidget, reason: label);
        }

        expect(countBadge(ReminderType.chores, 3), findsOneWidget);
        expect(countBadge(ReminderType.appointment, 2), findsOneWidget);
        expect(countBadge(ReminderType.birthday, 1), findsOneWidget);
        expect(countBadge(ReminderType.renewal, 4), findsOneWidget);
        expect(countBadge(ReminderType.vaccine, 0), findsOneWidget);
        expect(countBadge(ReminderType.reimbursement, 5), findsOneWidget);
        expect(countBadge(ReminderType.custom, 6), findsOneWidget);
      });
    });

    testWidgets('reflects the initial selection on checkboxes and semantics', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        await tester.pumpWidget(
          pumpSheet(selectedTypes: {ReminderType.chores, ReminderType.vaccine}),
        );

        expect(checkbox(tester, ReminderType.chores).value, isTrue);
        expect(checkbox(tester, ReminderType.vaccine).value, isTrue);
        expect(checkbox(tester, ReminderType.appointment).value, isFalse);

        expect(
          tester
              .getSemantics(option(ReminderType.chores))
              .getSemanticsData()
              .flagsCollection
              .isSelected,
          Tristate.isTrue,
        );
        expect(
          tester
              .getSemantics(option(ReminderType.appointment))
              .getSemanticsData()
              .flagsCollection
              .isSelected,
          Tristate.isFalse,
        );
      });
    });

    testWidgets('tapping an option selects it and applies the new set', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        Set<ReminderType>? applied;
        await tester.pumpWidget(
          pumpSheet(
            selectedTypes: {ReminderType.chores},
            onApply: (types) => applied = types,
          ),
        );

        await tester.tap(option(ReminderType.appointment));
        await tester.pump();

        expect(checkbox(tester, ReminderType.appointment).value, isTrue);

        await tester.tap(
          find.bySemanticsIdentifier(RemindersSemanticsIds.filterApply),
        );
        await tester.pump();

        expect(applied, {ReminderType.chores, ReminderType.appointment});
      });
    });

    testWidgets('clearing every selected option applies an empty set', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        Set<ReminderType>? applied;
        await tester.pumpWidget(
          pumpSheet(
            selectedTypes: {ReminderType.chores, ReminderType.appointment},
            onApply: (types) => applied = types,
          ),
        );

        await tester.tap(option(ReminderType.chores));
        await tester.pump();
        await tester.tap(option(ReminderType.appointment));
        await tester.pump();

        expect(checkbox(tester, ReminderType.chores).value, isFalse);
        expect(checkbox(tester, ReminderType.appointment).value, isFalse);

        await tester.tap(
          find.bySemanticsIdentifier(RemindersSemanticsIds.filterApply),
        );
        await tester.pump();

        expect(applied, isEmpty);
      });
    });

    testWidgets('updates counters when the type counts change', (tester) async {
      await withSemantics(tester, () async {
        await tester.pumpWidget(
          pumpSheet(
            typeCounts: {ReminderType.chores: 1, ReminderType.appointment: 2},
          ),
        );

        expect(countBadge(ReminderType.chores, 1), findsOneWidget);
        expect(countBadge(ReminderType.appointment, 2), findsOneWidget);

        await tester.pumpWidget(
          pumpSheet(
            typeCounts: {ReminderType.chores: 7, ReminderType.appointment: 0},
          ),
        );
        await tester.pump();

        expect(countBadge(ReminderType.chores, 7), findsOneWidget);
        expect(countBadge(ReminderType.appointment, 0), findsOneWidget);
      });
    });

    testWidgets('showFilterBottomSheet applies and dismisses the sheet', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        Set<ReminderType>? applied;
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => Scaffold(
                body: TextButton(
                  onPressed: () => showFilterBottomSheet(
                    context: context,
                    selectedTypes: const {},
                    typeCounts: const {ReminderType.birthday: 2},
                    onApply: (types) => applied = types,
                  ),
                  child: const Text('Open filters'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open filters'));
        await tester.pumpAndSettle();
        expect(find.byType(FilterBottomSheet), findsOneWidget);

        final l = AppLocalizations.of(
          tester.element(find.byType(FilterBottomSheet)),
        )!;

        await tester.tap(option(ReminderType.chores));
        await tester.pump();
        await tester.tap(find.text(l.remindersFilterApply));
        await tester.pumpAndSettle();

        expect(applied, {ReminderType.chores});
        expect(find.byType(FilterBottomSheet), findsNothing);
      });
    });
  });
}
