import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_mira_core/widgets/sand/sand_semantics.dart';
import 'package:house_mira_core/widgets/sand/sand_tappable.dart';

/// Pins the shared semantics contract used by custom interactive controls.
///
/// Every migrated control relies on [SandSemantics] to put its identifier, the
/// button role and the optional value on one merged node, so the device e2e
/// suite can find and activate the same element a screen reader announces.
void main() {
  Widget app(Widget child) => MaterialApp(
    home: Scaffold(body: Center(child: child)),
  );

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

  testWidgets('SandSemantics merges identifier, button role and value', (
    tester,
  ) async {
    await withSemantics(tester, () async {
      await tester.pumpWidget(
        app(
          const SandSemantics(
            identifier: 'sand-semantics-test',
            button: true,
            value: 'selected',
            child: Text('Custom control'),
          ),
        ),
      );

      final finder = find.bySemanticsIdentifier('sand-semantics-test');
      expect(finder, findsOneWidget);

      final data = tester.getSemantics(finder).getSemanticsData();
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.value, 'selected');
      expect(find.text('Custom control'), findsOneWidget);
    });
  });

  testWidgets('SandTappable propagates identifier and button role on tap', (
    tester,
  ) async {
    await withSemantics(tester, () async {
      var taps = 0;
      await tester.pumpWidget(
        app(
          SandTappable(
            identifier: 'sand-tappable-test',
            onTap: () => taps++,
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Text('Tap me'),
            ),
          ),
        ),
      );

      final finder = find.bySemanticsIdentifier('sand-tappable-test');
      expect(finder, findsOneWidget);
      expect(
        tester.getSemantics(finder).getSemanticsData().flagsCollection.isButton,
        isTrue,
      );

      await tester.tap(finder);
      expect(taps, 1);
    });
  });

  testWidgets('SandSemantics leaves the tree untouched without metadata', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(const SandSemantics(child: Text('Plain child'))),
    );

    expect(
      find.descendant(
        of: find.byType(SandSemantics),
        matching: find.byType(MergeSemantics),
      ),
      findsNothing,
    );
    expect(find.text('Plain child'), findsOneWidget);
  });
}
