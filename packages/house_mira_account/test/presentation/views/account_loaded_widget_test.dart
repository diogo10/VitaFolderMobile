import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_mira_account/presentation/cubit/account_cubit.dart';
import 'package:house_mira_account/presentation/cubit/account_state.dart';
import 'package:house_mira_account/presentation/views/account_header_widget.dart';
import 'package:house_mira_account/presentation/views/account_loaded_widget.dart';
import 'package:house_mira_account/presentation/views/account_settings_widget.dart';
import 'package:house_mira_core/theme/sand_palette.dart';

import 'account_test_fakes.dart';

void main() {
  Future<void> pumpLoaded(
    WidgetTester tester,
    TestAccountCubit cubit,
  ) async {
    addTearDown(cubit.close);
    await tester.pumpWidget(
      localizedApp(
        BlocProvider<AccountCubit>.value(
          value: cubit,
          child: const Scaffold(body: AccountLoadedWidget()),
        ),
      ),
    );
    await tester.pump();
  }

  AccountLoaded loaded({
    String userName = 'Ana',
    String email = 'ana@example.com',
    String familyCode = 'ABC123',
    String myRole = 'member',
  }) {
    return AccountLoaded(
      userName: userName,
      email: email,
      familyCode: familyCode,
      myRole: myRole,
    );
  }

  group('AccountLoadedWidget', () {
    testWidgets('renders the profile name and email', (tester) async {
      final cubit = TestAccountCubit()
        ..forceState(loaded(userName: 'Ana Silva'));
      await pumpLoaded(tester, cubit);

      expect(find.text('Ana Silva'), findsOneWidget);
      expect(find.text('ana@example.com'), findsOneWidget);
    });

    testWidgets('renders the account settings sections', (tester) async {
      final cubit = TestAccountCubit()..forceState(loaded());
      await pumpLoaded(tester, cubit);

      final l = l10nOf(tester, find.byType(AccountLoadedWidget));
      expect(find.text(l.accountSettingsEditProfile), findsOneWidget);
      expect(find.text(l.accountSettingsNotifications), findsOneWidget);
      expect(find.text(l.accountSettingsSignOut), findsOneWidget);
    });

    testWidgets('exposes the account-loaded e2e anchor', (tester) async {
      final handle = tester.ensureSemantics();
      try {
        final cubit = TestAccountCubit()..forceState(loaded());
        await pumpLoaded(tester, cubit);

        expect(find.bySemanticsIdentifier('account-loaded'), findsOneWidget);
      } finally {
        handle.dispose();
      }
    });

    testWidgets('renders nothing while the account is not loaded', (
      tester,
    ) async {
      final cubit = TestAccountCubit();
      await pumpLoaded(tester, cubit);

      expect(find.byType(AccountSettingsWidget), findsNothing);
      expect(find.text('Ana'), findsNothing);
    });

    testWidgets('paints the sand page background across the whole page', (
      tester,
    ) async {
      final cubit = TestAccountCubit()..forceState(loaded());
      await pumpLoaded(tester, cubit);

      final scaffold = tester.widget<Scaffold>(
        find.descendant(
          of: find.byType(AccountLoadedWidget),
          matching: find.byType(Scaffold),
        ),
      );
      expect(scaffold.backgroundColor, SandPalette.sand50);

      // The profile header is a card inset from the page edges, so the sand
      // background stays visible above and beside it instead of a white band
      // covering the top of the page.
      final headerRect = tester.getRect(find.byType(AccountHeaderWidget));
      final cardRect = tester.getRect(
        find.descendant(
          of: find.byType(AccountHeaderWidget),
          matching: find.byType(Container),
        ),
      );
      expect(cardRect.left, greaterThan(headerRect.left));
      expect(cardRect.right, lessThan(headerRect.right));
      expect(cardRect.top, greaterThan(headerRect.top));
    });

    testWidgets('shows the family section for an owner', (tester) async {
      final cubit = TestAccountCubit()
        ..forceState(loaded(myRole: 'owner', familyCode: 'FAM-OWNER'));
      await pumpLoaded(tester, cubit);

      final l = l10nOf(tester, find.byType(AccountLoadedWidget));
      expect(find.text(l.accountSettingsFamilySection), findsOneWidget);
      expect(find.text(l.accountSettingsFamilySettings), findsOneWidget);
      expect(find.text(l.accountSettingsInviteMembers), findsOneWidget);
      expect(
        find.text(
          l.accountSettingsInviteMembersSubtitleWithCode(
            'FAM-OWNER',
            l.accountSettingsInviteMembersSubtitle,
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows the family section for a member', (tester) async {
      final cubit = TestAccountCubit()
        ..forceState(loaded(familyCode: 'FAM-MEMBER'));
      await pumpLoaded(tester, cubit);

      final l = l10nOf(tester, find.byType(AccountLoadedWidget));
      expect(find.text(l.accountSettingsFamilySection), findsOneWidget);
      expect(find.text(l.accountSettingsFamilySettings), findsOneWidget);
      expect(find.text(l.accountSettingsInviteMembers), findsOneWidget);
    });

    testWidgets('hides the family section when no family is assigned', (
      tester,
    ) async {
      final cubit = TestAccountCubit()
        ..forceState(loaded(myRole: '', familyCode: ''));
      await pumpLoaded(tester, cubit);

      final l = l10nOf(tester, find.byType(AccountLoadedWidget));
      expect(find.text(l.accountSettingsFamilySection), findsNothing);
      expect(find.text(l.accountSettingsFamilySettings), findsNothing);
      expect(find.text(l.accountSettingsInviteMembers), findsNothing);
      // The account and support sections stay available without a family.
      expect(find.text(l.accountSettingsAccountSection), findsOneWidget);
      expect(find.text(l.accountSettingsSupportSection), findsOneWidget);
    });
  });
}
