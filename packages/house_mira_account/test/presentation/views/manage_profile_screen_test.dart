import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:house_mira_account/presentation/cubit/manage_profile_cubit.dart';
import 'package:house_mira_account/presentation/views/manage_profile_screen.dart';
import 'package:house_mira_core/generated/app_localizations.dart';

import 'account_test_fakes.dart';

void main() {
  Future<GoRouter> pumpManageProfile(
    WidgetTester tester,
    ManageProfileCubit cubit, {
    String? initialName,
    VoidCallback? onProfileSaved,
  }) async {
    addTearDown(cubit.close);
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: Text('home-stub')),
        ),
        GoRoute(
          path: '/profile',
          builder: (_, _) => BlocProvider<ManageProfileCubit>.value(
            value: cubit,
            child: ManageProfileScreen(
              initialName: initialName,
              onProfileSaved: onProfileSaved,
            ),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      DefaultAssetBundle(
        bundle: TestAssetBundle(),
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    unawaited(router.push('/profile'));
    await tester.pumpAndSettle();
    return router;
  }

  AppLocalizations l10n(WidgetTester tester) =>
      l10nOf(tester, find.byType(ManageProfileScreen));

  String fieldText(WidgetTester tester) {
    final field = tester.widget<TextFormField>(find.byType(TextFormField));
    return field.controller?.text ?? '';
  }

  group('ManageProfileScreen name prefill', () {
    testWidgets('prefills the field from the initial name', (tester) async {
      final auth = TestAuthService(profileName: 'From Profile');
      final cubit = ManageProfileCubit(authService: auth);
      await pumpManageProfile(tester, cubit, initialName: 'Ana');

      expect(fieldText(tester), 'Ana');
      // The route snapshot already carries the name, so no profile read.
      expect(auth.getProfileNameCalls, 0);
    });

    testWidgets('preloads the profile name on deep-link entry', (tester) async {
      final auth = TestAuthService(profileName: 'Maria');
      final cubit = ManageProfileCubit(authService: auth);
      await pumpManageProfile(tester, cubit);

      expect(auth.getProfileNameCalls, 1);
      expect(fieldText(tester), 'Maria');
    });

    testWidgets('leaves the field empty when the profile has no name', (
      tester,
    ) async {
      final cubit = ManageProfileCubit(authService: TestAuthService());
      await pumpManageProfile(tester, cubit);

      expect(fieldText(tester), isEmpty);
    });

    testWidgets('keeps the field editable when the preload fails', (
      tester,
    ) async {
      final auth = TestAuthService()..profileError = Exception('boom');
      final cubit = ManageProfileCubit(authService: auth);
      await pumpManageProfile(tester, cubit);

      expect(fieldText(tester), isEmpty);
      expect(find.byType(TextFormField), findsOneWidget);
    });
  });

  group('ManageProfileScreen validation', () {
    testWidgets('rejects an empty name without saving', (tester) async {
      final auth = TestAuthService();
      final cubit = ManageProfileCubit(authService: auth);
      final router = await pumpManageProfile(tester, cubit);

      await tester.tap(find.text(l10n(tester).manageProfileSaveButton));
      await tester.pumpAndSettle();

      expect(find.text(l10n(tester).manageProfileNameRequired), findsOneWidget);
      expect(auth.updateNameCalls, 0);
      expect(router.state.uri.path, '/profile');
    });

    testWidgets('rejects a whitespace-only name without saving', (
      tester,
    ) async {
      final auth = TestAuthService();
      final cubit = ManageProfileCubit(authService: auth);
      final router = await pumpManageProfile(
        tester,
        cubit,
        initialName: '   ',
      );

      await tester.tap(find.text(l10n(tester).manageProfileSaveButton));
      await tester.pumpAndSettle();

      expect(find.text(l10n(tester).manageProfileNameRequired), findsOneWidget);
      expect(auth.updateNameCalls, 0);
      expect(router.state.uri.path, '/profile');
    });
  });

  group('ManageProfileScreen save', () {
    testWidgets('saves the trimmed name and shows the success snackbar', (
      tester,
    ) async {
      var saved = 0;
      final auth = TestAuthService();
      final cubit = ManageProfileCubit(authService: auth);
      final router = await pumpManageProfile(
        tester,
        cubit,
        onProfileSaved: () => saved++,
      );
      final l = l10n(tester);

      await tester.enterText(find.byType(TextFormField), '  Ana  ');
      await tester.tap(find.text(l.manageProfileSaveButton));
      await tester.pumpAndSettle();

      expect(auth.updateNameCalls, 1);
      expect(auth.lastUpdatedName, 'Ana');
      expect(saved, 1);
      expect(find.text(l.manageProfileSuccessMessage), findsOneWidget);
      // Success pops back to the caller after refreshing the account tab.
      expect(router.state.uri.path, '/');
      expect(find.text('home-stub'), findsOneWidget);
    });

    testWidgets('shows the failure snackbar and stays on the screen', (
      tester,
    ) async {
      var saved = 0;
      final auth = TestAuthService()
        ..updateNameError = Exception('profile update failed');
      final cubit = ManageProfileCubit(authService: auth);
      final router = await pumpManageProfile(
        tester,
        cubit,
        onProfileSaved: () => saved++,
      );

      await tester.enterText(find.byType(TextFormField), 'Ana');
      await tester.tap(find.text(l10n(tester).manageProfileSaveButton));
      await tester.pumpAndSettle();

      expect(find.textContaining('profile update failed'), findsOneWidget);
      expect(saved, 0);
      expect(router.state.uri.path, '/profile');
      expect(find.byType(ManageProfileScreen), findsOneWidget);
    });
  });

  group('ManageProfileScreen navigation', () {
    testWidgets('the header back button pops the screen', (tester) async {
      final cubit = ManageProfileCubit(authService: TestAuthService());
      final router = await pumpManageProfile(tester, cubit, initialName: 'Ana');

      await tester.tap(find.byIcon(Icons.chevron_left_rounded));
      await tester.pumpAndSettle();

      expect(router.state.uri.path, '/');
      expect(find.text('home-stub'), findsOneWidget);
    });
  });
}
