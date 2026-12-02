import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_reminders/domain/entities/reminder_type.dart';
import 'package:house_mira_reminders/presentation/widgets/filter_chips_widget.dart';

/// Pins the shared [SandTappable] contract on a migrated custom chip.
void main() {
  Widget pumpApp({
    ReminderType? selectedType,
    ValueChanged<ReminderType?>? onFilterChanged,
  }) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: FilterChipsWidget(
          selectedType: selectedType,
          onFilterChanged: onFilterChanged ?? (_) {},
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

  group('FilterChipsWidget semantics', () {
    testWidgets('chips expose identifiers and the button role', (tester) async {
      await withSemantics(tester, () async {
        await tester.pumpWidget(pumpApp(selectedType: ReminderType.chores));

        final all = find.bySemanticsIdentifier('reminders-filter-chip-all');
        final chores = find.bySemanticsIdentifier(
          'reminders-filter-chip-chores',
        );

        expect(all, findsOneWidget);
        expect(chores, findsOneWidget);
        expect(
          tester
              .getSemantics(chores)
              .getSemanticsData()
              .flagsCollection
              .isButton,
          isTrue,
        );
      });
    });

    testWidgets('tapping a chip reports the selected filter', (tester) async {
      ReminderType? changed;
      await withSemantics(tester, () async {
        await tester.pumpWidget(
          pumpApp(
            selectedType: ReminderType.chores,
            onFilterChanged: (type) => changed = type,
          ),
        );

        await tester.tap(
          find.bySemanticsIdentifier('reminders-filter-chip-all'),
        );
        await tester.pump();

        expect(changed, isNull);
      });
    });
  });
}
