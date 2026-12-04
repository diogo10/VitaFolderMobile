import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_mira_account/presentation/cubit/account_cubit.dart';
import 'package:house_mira_account/presentation/cubit/account_state.dart';
import 'package:house_mira_account/presentation/views/no_account_view.dart';
import 'package:house_mira_core/generated/app_localizations.dart';

import 'account_test_fakes.dart';

void main() {
  Future<void> pumpNoAccount(
    WidgetTester tester,
    AccountCubit cubit, {
    bool showAppleLogin = false,
  }) async {
    addTearDown(cubit.close);
    await tester.pumpWidget(
      localizedApp(
        BlocProvider<AccountCubit>.value(
          value: cubit,
          child: NoAccountView(showAppleLogin: showAppleLogin),
        ),
      ),
    );
    await pumpBounded(tester);
  }

  Future<void> onIosPlatform(Future<void> Function() body) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await body();
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  }

  AppLocalizations l10n(WidgetTester tester) =>
      l10nOf(tester, find.byType(NoAccountView));

  group('NoAccountView content', () {
    testWidgets('renders the sign-in form and trust content', (tester) async {
      await pumpNoAccount(tester, TestAccountCubit());

      final l = l10n(tester);
      expect(find.text(l.accountNoAccountEmailLabel), findsOneWidget);
      expect(find.text(l.accountNoAccountPasswordLabel), findsOneWidget);
      expect(find.text(l.accountNoAccountForgotPassword), findsOneWidget);
      expect(find.text(l.accountNoAccountSignIn), findsOneWidget);
      expect(find.text(l.accountNoAccountContinueGoogle), findsOneWidget);
      expect(find.text(l.accountNoAccountSecurePrivate), findsOneWidget);
      expect(find.text(l.accountNoAccountFreeToStart), findsOneWidget);
      expect(find.text(l.accountNoAccountFamilyPlan), findsOneWidget);
    });

    testWidgets('shows a loading spinner while the account loads', (
      tester,
    ) async {
      final cubit = TestAccountCubit()..forceState(const AccountLoading());
      await pumpNoAccount(tester, cubit);

      expect(find.byType(CircularProgressIndicator), findsWidgets);
    });
  });

  group('NoAccountView actions', () {
    testWidgets('signs in with the entered email and password', (
      tester,
    ) async {
      final auth = TestAuthService();
      final cubit = TestAccountCubit(authService: auth);
      await pumpNoAccount(tester, cubit);

      final l = l10n(tester);
      await tester.enterText(find.byType(TextField).at(0), 'user@example.com');
      await tester.enterText(find.byType(TextField).at(1), 'secret');
      await tester.ensureVisible(find.text(l.accountNoAccountSignIn));
      await tester.pump();
      await tester.tap(find.text(l.accountNoAccountSignIn));
      await tester.pump();

      expect(auth.signInCalls, 1);
      expect(auth.lastSignInEmail, 'user@example.com');
      expect(auth.lastSignInPassword, 'secret');
    });

    testWidgets('delegates forgot password with the entered email', (
      tester,
    ) async {
      final auth = TestAuthService();
      final cubit = TestAccountCubit(authService: auth);
      await pumpNoAccount(tester, cubit);

      final l = l10n(tester);
      await tester.enterText(find.byType(TextField).at(0), 'user@example.com');
      await tester.ensureVisible(find.text(l.accountNoAccountForgotPassword));
      await tester.pump();
      await tester.tap(find.text(l.accountNoAccountForgotPassword));
      await tester.pump();

      expect(auth.resetCalls, 1);
      expect(auth.lastResetEmail, 'user@example.com');
    });

    testWidgets('delegates to Google sign-in', (tester) async {
      final auth = TestAuthService();
      final cubit = TestAccountCubit(authService: auth);
      await pumpNoAccount(tester, cubit);

      final l = l10n(tester);
      await tester.ensureVisible(find.text(l.accountNoAccountContinueGoogle));
      await tester.pump();
      await tester.tap(find.text(l.accountNoAccountContinueGoogle));
      await tester.pump();

      expect(auth.googleSignInCalls, 1);
    });

    testWidgets('delegates to Apple sign-in when it is available', (
      tester,
    ) async {
      await onIosPlatform(() async {
        final auth = TestAuthService();
        final cubit = TestAccountCubit(authService: auth);
        await pumpNoAccount(tester, cubit, showAppleLogin: true);

        final l = l10n(tester);
        await tester.ensureVisible(find.text(l.accountNoAccountContinueApple));
        await tester.pump();
        await tester.tap(find.text(l.accountNoAccountContinueApple));
        await tester.pump();

        expect(auth.appleSignInCalls, 1);
      });
    });
  });

  group('NoAccountView Apple button visibility', () {
    testWidgets('hides the Apple button while the flag is off', (tester) async {
      await onIosPlatform(() async {
        await pumpNoAccount(tester, TestAccountCubit());

        expect(find.byIcon(Icons.apple), findsNothing);
        expect(
          find.text(l10n(tester).accountNoAccountContinueApple),
          findsNothing,
        );
      });
    });

    testWidgets('hides the Apple button off Apple platforms', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        await pumpNoAccount(tester, TestAccountCubit(), showAppleLogin: true);

        expect(find.byIcon(Icons.apple), findsNothing);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  });
}
