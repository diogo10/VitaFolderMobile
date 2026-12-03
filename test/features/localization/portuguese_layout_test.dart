import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_mira_account/presentation/views/account_view.dart';
import 'package:house_mira_core/auth/auth_state_notifier.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/router/app_routes.dart';
import 'package:house_mira_home/presentation/views/home_view.dart';
import 'package:house_mira_notes/presentation/views/notes_view.dart';
import 'package:house_mira_paywall/presentation/views/paywall_screen.dart';
import 'package:house_mira_people/presentation/views/people_view.dart';
import 'package:house_mira_reminders/presentation/screens/reminders_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/critical_path_harness.dart';

/// Smallest supported phone width. Portuguese strings are typically longer
/// than their English counterparts, so they are the tightest layout case.
const _phoneSize = Size(320, 640);
const _portuguese = Locale('pt');

void main() {
  final harness = CriticalPathHarness();

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
  });

  setUp(harness.install);
  tearDown(harness.dispose);

  /// Pumps the real app shell at [_phoneSize] with Portuguese as the
  /// platform locale, so `MaterialApp` resolves `AppLocalizations` to `pt`.
  Future<void> pumpPhone(
    WidgetTester tester, {
    String? initialLocation,
    bool enableLimitAndPaywall = false,
  }) async {
    tester.view.physicalSize = _phoneSize;
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    tester.binding.platformDispatcher
      ..localeTestValue = _portuguese
      ..localesTestValue = const [_portuguese];
    addTearDown(() {
      tester.binding.platformDispatcher
        ..clearLocaleTestValue()
        ..clearLocalesTestValue();
    });

    // A resolved auth notifier keeps the router off Supabase's real
    // singleton (uninitialized in widget tests) and off the splash gate.
    final authStateNotifier = AuthStateNotifier();
    addTearDown(authStateNotifier.dispose);

    await harness.startApp(
      tester,
      authStateNotifier: authStateNotifier,
      initialLocation: initialLocation,
      enableLimitAndPaywall: enableLimitAndPaywall,
    );
  }

  /// Fails with the framework's overflow diagnostics attached when the
  /// previous pump reported any error (including `RenderFlex overflowed`).
  void expectNoLayoutError(WidgetTester tester, String context) {
    final error = tester.takeException();
    expect(error, isNull, reason: 'Layout error while rendering $context');
  }

  void expectPortuguese(WidgetTester tester, Finder anchor) {
    final localizations = AppLocalizations.of(tester.element(anchor));
    expect(localizations, isNotNull);
    expect(localizations!.localeName, startsWith('pt'));
  }

  group('primary tabs at 320x640 in Portuguese', () {
    const tabs = <(String label, Type view)>[
      ('Início', HomeView),
      ('Pessoas', PeopleView),
      ('Notas', NotesView),
      ('Lembretes', RemindersView),
      ('Conta', AccountView),
    ];

    for (final (label, view) in tabs) {
      testWidgets('$label renders without a RenderFlex overflow', (
        tester,
      ) async {
        await pumpPhone(tester);
        expectNoLayoutError(tester, 'the app shell');

        await harness.tapTab(tester, label);
        expect(find.byType(view), findsOneWidget);
        expectNoLayoutError(tester, '$label at 320x640');
        expectPortuguese(tester, find.byType(view));
      });
    }

    testWidgets('every tab can be visited in one session without overflow', (
      tester,
    ) async {
      await pumpPhone(tester);
      expectNoLayoutError(tester, 'the app shell');

      for (final (label, view) in tabs) {
        await harness.tapTab(tester, label);
        expect(find.byType(view), findsOneWidget);
        expectNoLayoutError(tester, '$label at 320x640');
      }

      // Navigating back to Home keeps the same Portuguese shell.
      await harness.tapTab(tester, 'Início');
      expect(find.byType(HomeView), findsOneWidget);
      expectNoLayoutError(tester, 'Home after visiting every tab');
    });
  });

  group('paywall at 320x640 in Portuguese', () {
    testWidgets('renders the loaded catalog without a RenderFlex overflow', (
      tester,
    ) async {
      await pumpPhone(
        tester,
        initialLocation: AppRoutes.paywall,
        enableLimitAndPaywall: true,
      );

      expect(find.byType(PaywallScreen), findsOneWidget);
      expectNoLayoutError(tester, 'the paywall');
      expectPortuguese(tester, find.byType(PaywallScreen));
    });
  });
}
