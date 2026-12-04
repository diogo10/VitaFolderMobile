import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:house_mira/core/router/main_shell.dart';
import 'package:house_mira_core/generated/app_localizations.dart';

/// Pins the bottom-bar semantics the device e2e suite navigates through.
///
/// `BottomNavigationBar` already announces each destination as one button
/// (label, "Tab n of 5", selected, tap). The `nav-*` identifiers must annotate
/// that destination without declaring a second button: a nested button has no
/// parent-owned touch point, so `getByRole('button', /^Account/).tap()` fails
/// on a device with "no parent-owned touch point outside its interactive
/// descendants" (the nightly of 2026-12-04). They also must carry the selected
/// state, which `test/widget_test.dart` and the performance benchmark read.
void main() {
  const tabs = <(String, String)>[
    ('nav-home', 'Home'),
    ('nav-people', 'People'),
    ('nav-notes', 'Notes'),
    ('nav-reminders', 'Reminders'),
    ('nav-account', 'Account'),
  ];

  /// The single `BottomNavigationBar` destination plus one page per branch, so
  /// the shell under test is the shipped one.
  Future<void> pumpShell(WidgetTester tester) async {
    final router = GoRouter(
      initialLocation: '/home',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              MainShell(navigationShell: navigationShell),
          branches: [
            for (final path in [
              '/home',
              '/people',
              '/notes',
              '/reminders',
              '/account',
            ])
              StatefulShellBranch(
                routes: [
                  GoRoute(
                    path: path,
                    builder: (context, state) => Center(
                      child: Text('page $path'),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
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

  /// The semantics node carrying [identifier]. `getSemantics` returns the
  /// enclosing boundary, so the tree below it is searched.
  SemanticsNode nodeWithIdentifier(WidgetTester tester, String identifier) {
    final boundary = tester.getSemantics(
      find.bySemanticsIdentifier(identifier),
    );
    SemanticsNode? found;
    void visit(SemanticsNode node) {
      if (found != null) return;
      if (node.identifier == identifier) {
        found = node;
        return;
      }
      node.visitChildren((child) {
        visit(child);
        return found == null;
      });
    }

    visit(boundary);
    final node = found;
    if (node == null) {
      throw StateError('No semantics node carries the identifier $identifier.');
    }
    return node;
  }

  /// The announced button that owns [node], i.e. its nearest button ancestor.
  SemanticsNode? buttonAncestor(SemanticsNode node) {
    var current = node.parent;
    while (current != null) {
      if (current.flagsCollection.isButton) return current;
      current = current.parent;
    }
    return null;
  }

  group('MainShell bottom-bar semantics', () {
    testWidgets('every destination is one button, never a button in a button', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        await pumpShell(tester);

        for (final (identifier, label) in tabs) {
          final node = nodeWithIdentifier(tester, identifier);
          expect(
            node.flagsCollection.isButton,
            isFalse,
            reason:
                '$identifier must annotate the destination, not add a '
                'second button inside it',
          );

          final destination = buttonAncestor(node);
          expect(
            destination,
            isNotNull,
            reason: '$identifier must live inside its tappable destination',
          );
          expect(destination!.label, contains(label));
          expect(
            destination.getSemanticsData().hasAction(SemanticsAction.tap),
            isTrue,
            reason: 'the announced $label destination must be tappable',
          );
        }
      });
    });

    testWidgets(
      'the identifiers carry the selected state the suite waits for',
      (
        tester,
      ) async {
        await withSemantics(tester, () async {
          await pumpShell(tester);

          bool isSelected(String identifier) =>
              nodeWithIdentifier(
                tester,
                identifier,
              ).flagsCollection.isSelected ==
              Tristate.isTrue;

          expect(isSelected('nav-home'), isTrue);
          expect(isSelected('nav-account'), isFalse);

          await tester.tap(find.bySemanticsIdentifier('nav-account'));
          await tester.pump();
          await tester.pump(const Duration(seconds: 1));

          expect(isSelected('nav-account'), isTrue);
          expect(isSelected('nav-home'), isFalse);
        });
      },
    );
  });
}
