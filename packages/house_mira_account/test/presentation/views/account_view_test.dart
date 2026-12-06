import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_mira_account/presentation/cubit/account_cubit.dart';
import 'package:house_mira_account/presentation/cubit/account_state.dart';
import 'package:house_mira_account/presentation/views/account_loaded_widget.dart';
import 'package:house_mira_account/presentation/views/account_view.dart';
import 'package:house_mira_account/presentation/views/no_account_view.dart';
import 'package:house_mira_core/generated/app_localizations.dart';

import 'account_test_fakes.dart';

void main() {
  Future<void> pumpView(
    WidgetTester tester,
    AccountCubit cubit, {
    VoidCallback? onAuthChanged,
  }) async {
    addTearDown(cubit.close);
    await tester.pumpWidget(
      localizedApp(
        BlocProvider<AccountCubit>.value(
          value: cubit,
          child: Scaffold(
            body: AccountView(onAuthChanged: onAuthChanged),
          ),
        ),
      ),
    );
    await pumpBounded(tester);
  }

  AppLocalizations l10n(WidgetTester tester) =>
      l10nOf(tester, find.byType(AccountView));

  group('AccountView builder', () {
    testWidgets('shows a spinner while the account loads', (tester) async {
      final cubit = TestAccountCubit()..forceState(const AccountLoading());
      await pumpView(tester, cubit);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows a spinner while the account is being deleted', (
      tester,
    ) async {
      final cubit = TestAccountCubit()..forceState(const AccountDeleting());
      await pumpView(tester, cubit);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows the no-account form when signed out', (tester) async {
      final cubit = TestAccountCubit()..forceState(const NoAccount());
      await pumpView(tester, cubit);

      expect(find.byType(NoAccountView), findsOneWidget);
    });

    testWidgets('shows the loaded account content', (tester) async {
      final cubit = TestAccountCubit()
        ..forceState(
          const AccountLoaded(
            userName: 'Ana',
            email: 'ana@example.com',
            familyCode: 'ABC123',
            myRole: 'owner',
          ),
        );
      await pumpView(tester, cubit);

      expect(find.byType(AccountLoadedWidget), findsOneWidget);
      expect(find.text('Ana'), findsOneWidget);
    });

    testWidgets('renders nothing for the initial state', (tester) async {
      final cubit = TestAccountCubit();
      await pumpView(tester, cubit);

      expect(find.byType(NoAccountView), findsNothing);
      expect(find.byType(AccountLoadedWidget), findsNothing);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });
  });

  group('AccountView sign-out listener', () {
    testWidgets('shows the signed-out snackbar and refreshes the tabs', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        var refreshes = 0;
        final cubit = TestAccountCubit()
          ..forceState(
            const AccountLoaded(
              userName: 'Ana',
              email: 'ana@example.com',
              familyCode: 'ABC123',
              myRole: 'member',
            ),
          );
        await pumpView(tester, cubit, onAuthChanged: () => refreshes++);

        cubit.forceState(const AccountLogoutSuccess());
        await pumpBounded(tester);

        expect(find.text(l10n(tester).accountSignedOut), findsOneWidget);
        // The device login suite waits for this id to clear before scrolling,
        // so it must stay on the snackbar node.
        expect(
          find.bySemanticsIdentifier('account-signed-out'),
          findsOneWidget,
        );
        expect(refreshes, 1);
        expect(find.byType(NoAccountView), findsOneWidget);
      } finally {
        semantics.dispose();
      }
    });
  });

  group('AccountView account deletion listener', () {
    testWidgets('shows the deleted snackbar and lands on the signed-out view', (
      tester,
    ) async {
      var refreshes = 0;
      final cubit = TestAccountCubit()
        ..forceState(
          const AccountLoaded(
            userName: 'Ana',
            email: 'ana@example.com',
            familyCode: 'ABC123',
            myRole: 'member',
          ),
        );
      await pumpView(tester, cubit, onAuthChanged: () => refreshes++);

      cubit.forceState(const AccountDeletedSuccess());
      await pumpBounded(tester);

      expect(find.text(l10n(tester).accountDeletedSuccess), findsOneWidget);
      expect(refreshes, 1);
      expect(find.byType(NoAccountView), findsOneWidget);
      expect(find.byType(AccountLoadedWidget), findsNothing);
    });

    testWidgets('shows the sole-owner copy when deletion is rejected', (
      tester,
    ) async {
      var refreshes = 0;
      final cubit = TestAccountCubit()
        ..forceState(
          const AccountLoaded(
            userName: 'Ana',
            email: 'ana@example.com',
            familyCode: 'ABC123',
            myRole: 'owner',
          ),
        );
      await pumpView(tester, cubit, onAuthChanged: () => refreshes++);

      cubit.forceState(
        const AccountDeleteFailed(code: AccountDeleteErrorCode.soleOwner),
      );
      await pumpBounded(tester);

      expect(find.text(l10n(tester).accountDeleteSoleOwner), findsOneWidget);
      expect(refreshes, 0);
      // The failure state keeps the account tree in its busy state.
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('shows the generic copy when the delete request fails', (
      tester,
    ) async {
      final cubit = TestAccountCubit()
        ..forceState(
          const AccountLoaded(
            userName: 'Ana',
            email: 'ana@example.com',
            familyCode: 'ABC123',
            myRole: 'member',
          ),
        );
      await pumpView(tester, cubit);

      cubit.forceState(
        const AccountDeleteFailed(code: AccountDeleteErrorCode.sendFailed),
      );
      await pumpBounded(tester);

      expect(find.text(l10n(tester).accountDeleteFailed), findsOneWidget);
    });
  });

  group('AccountView login failure listener', () {
    Future<void> expectLoginMessage(
      WidgetTester tester,
      AccountLoginErrorCode code,
      String Function(AppLocalizations) message,
    ) async {
      final cubit = TestAccountCubit()..forceState(const NoAccount());
      await pumpView(tester, cubit);

      cubit.forceState(LoginFailed(code: code));
      await pumpBounded(tester);

      expect(find.text(message(l10n(tester))), findsOneWidget);
    }

    testWidgets('maps invalid credentials to the login failure copy', (
      tester,
    ) async {
      await expectLoginMessage(
        tester,
        AccountLoginErrorCode.invalidCredentials,
        (l) => l.accountLoginFailed,
      );
    });

    testWidgets('maps Google failures to the Google copy', (tester) async {
      await expectLoginMessage(
        tester,
        AccountLoginErrorCode.googleSignInFailed,
        (l) => l.accountGoogleSignInFailed,
      );
    });

    testWidgets('maps Apple failures to the Apple copy', (tester) async {
      await expectLoginMessage(
        tester,
        AccountLoginErrorCode.appleSignInFailed,
        (l) => l.accountAppleSignInFailed,
      );
    });

    testWidgets('maps unexpected failures to the generic login copy', (
      tester,
    ) async {
      await expectLoginMessage(
        tester,
        AccountLoginErrorCode.unexpected,
        (l) => l.accountLoginFailed,
      );
    });
  });

  group('AccountView password reset listener', () {
    testWidgets('confirms that the reset link was sent', (tester) async {
      final cubit = TestAccountCubit()..forceState(const NoAccount());
      await pumpView(tester, cubit);

      cubit.forceState(const PasswordResetSent());
      await pumpBounded(tester);

      expect(find.text(l10n(tester).accountPasswordResetSent), findsOneWidget);
    });

    testWidgets('asks for an email when PasswordResetError is emptyEmail', (
      tester,
    ) async {
      final cubit = TestAccountCubit()..forceState(const NoAccount());
      await pumpView(tester, cubit);

      cubit.forceState(
        const PasswordResetError(code: PasswordResetErrorCode.emptyEmail),
      );
      await pumpBounded(tester);

      expect(
        find.text(l10n(tester).accountPasswordResetEnterEmail),
        findsOneWidget,
      );
    });

    testWidgets('shows the failure copy when the reset send fails', (
      tester,
    ) async {
      final cubit = TestAccountCubit()..forceState(const NoAccount());
      await pumpView(tester, cubit);

      cubit.forceState(
        const PasswordResetError(code: PasswordResetErrorCode.sendFailed),
      );
      await pumpBounded(tester);

      expect(
        find.text(l10n(tester).accountPasswordResetFailed),
        findsOneWidget,
      );
    });
  });

  group('AccountView login success listener', () {
    testWidgets('refreshes the visited tabs without a snackbar', (
      tester,
    ) async {
      var refreshes = 0;
      final cubit = TestAccountCubit()..forceState(const NoAccount());
      await pumpView(tester, cubit, onAuthChanged: () => refreshes++);

      cubit.forceState(const AccountLoginSuccess());
      await pumpBounded(tester);

      expect(refreshes, 1);
      expect(find.byType(SnackBar), findsNothing);
    });
  });
}
