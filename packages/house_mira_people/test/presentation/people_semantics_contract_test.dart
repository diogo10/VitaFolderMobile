import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_mira_core/auth/auth_service.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/local_storage/local_storage_datasource.dart';
import 'package:house_mira_core/semantics/semantics_identifiers.dart';
import 'package:house_mira_people/domain/entities/person_entity.dart';
import 'package:house_mira_people/presentation/cubit/family_settings_cubit.dart';
import 'package:house_mira_people/presentation/cubit/family_settings_state.dart';
import 'package:house_mira_people/presentation/cubit/invite_people_cubit.dart';
import 'package:house_mira_people/presentation/cubit/invite_people_state.dart';
import 'package:house_mira_people/presentation/cubit/people_cubit.dart';
import 'package:house_mira_people/presentation/cubit/people_state.dart';
import 'package:house_mira_people/presentation/views/family_settings_screen.dart';
import 'package:house_mira_people/presentation/views/invite_people_screen.dart';
import 'package:house_mira_people/presentation/views/people_view.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockPeopleCubit extends MockCubit<PeopleState> implements PeopleCubit {}

class _MockFamilySettingsCubit extends MockCubit<FamilySettingsState>
    implements FamilySettingsCubit {}

class _MockInvitePeopleCubit extends MockCubit<InvitePeopleState>
    implements InvitePeopleCubit {}

class _MockAuthService extends Mock implements AuthService {}

void main() {
  late _MockPeopleCubit peopleCubit;
  late _MockAuthService authService;
  late LocalStorageDatasource storage;

  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    peopleCubit = _MockPeopleCubit();
    authService = _MockAuthService();
    storage = LocalStorageDatasource();
    when(() => peopleCubit.getPeople()).thenAnswer((_) async {});
    when(() => authService.isLoggedIn()).thenReturn(true);
  });

  Widget pumpPeople(PeopleState state) {
    when(() => peopleCubit.state).thenReturn(state);
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: RepositoryProvider<AuthService>.value(
        value: authService,
        child: BlocProvider<PeopleCubit>.value(
          value: peopleCubit,
          child: Scaffold(
            body: PeopleView(storage: storage),
          ),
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

  group('PeopleView semantics contract', () {
    testWidgets('loaded state exposes header, member and invite actions', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        await tester.pumpWidget(
          pumpPeople(
            PeopleLoaded(
              people: const [
                PersonEntity(id: 'u1', name: 'Ana', role: 'admin'),
              ],
              inviteCode: 'ABC123',
              familyName: 'Smith Family',
            ),
          ),
        );
        await tester.pump();

        for (final identifier in [
          PeopleSemanticsIds.loaded,
          PeopleSemanticsIds.headerNotifications,
          PeopleSemanticsIds.headerProfile,
          PeopleSemanticsIds.member('u1'),
          PeopleSemanticsIds.addMember,
          PeopleSemanticsIds.inviteCodeCard,
          PeopleSemanticsIds.inviteCopy,
          PeopleSemanticsIds.inviteShare,
          PeopleSemanticsIds.inviteClose,
        ]) {
          expect(
            find.bySemanticsIdentifier(identifier),
            findsOneWidget,
            reason: identifier,
          );
        }
      });
    });

    testWidgets('empty state exposes join and create-family actions', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        await tester.pumpWidget(pumpPeople(PeopleEmpty()));
        await tester.pump();

        for (final identifier in [
          PeopleSemanticsIds.emptyState,
          PeopleSemanticsIds.createFamily,
          PeopleSemanticsIds.joinCodeField,
          PeopleSemanticsIds.joinFamilyButton,
          PeopleSemanticsIds.headerNotifications,
          PeopleSemanticsIds.headerProfile,
        ]) {
          expect(
            find.bySemanticsIdentifier(identifier),
            findsOneWidget,
            reason: identifier,
          );
        }

        await tester.tap(
          find.bySemanticsIdentifier(PeopleSemanticsIds.createFamily),
        );
        await tester.pumpAndSettle();

        for (final identifier in [
          PeopleSemanticsIds.createFamilyField,
          PeopleSemanticsIds.createFamilyCancel,
          PeopleSemanticsIds.createFamilyConfirm,
        ]) {
          expect(
            find.bySemanticsIdentifier(identifier),
            findsOneWidget,
            reason: identifier,
          );
        }
      });
    });

    testWidgets('error state exposes retry', (tester) async {
      await withSemantics(tester, () async {
        await tester.pumpWidget(pumpPeople(PeopleError()));
        await tester.pump();

        expect(
          find.bySemanticsIdentifier(PeopleSemanticsIds.retry),
          findsOneWidget,
        );
      });
    });
  });

  group('FamilySettingsScreen semantics contract', () {
    late _MockFamilySettingsCubit cubit;

    setUp(() {
      cubit = _MockFamilySettingsCubit();
      when(() => cubit.loadSettings()).thenAnswer((_) async {});
      when(() => cubit.queueMemberRemoval(any())).thenReturn(null);
      when(() => cubit.queueFamilyNameChange(any())).thenReturn(null);
      when(() => cubit.saveChanges()).thenAnswer((_) async {});
      when(() => cubit.state).thenReturn(
        const FamilySettingsLoaded(
          familyName: 'Smith Family',
          members: [
            PersonEntity(id: 'u1', name: 'Ana', role: 'admin'),
            PersonEntity(id: 'u2', name: 'Bob', role: 'member'),
          ],
          currentUserId: 'u1',
          isAdmin: true,
        ),
      );
    });

    testWidgets('loaded settings expose edit, save, remove and leave actions', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BlocProvider<FamilySettingsCubit>.value(
              value: cubit,
              child: const Scaffold(body: FamilySettingsScreen()),
            ),
          ),
        );
        await tester.pump();

        for (final identifier in [
          PeopleSemanticsIds.settingsNameField,
          PeopleSemanticsIds.settingsSave,
          PeopleSemanticsIds.settingsMemberRemove('u2'),
          PeopleSemanticsIds.settingsDeleteFamily,
          PeopleSemanticsIds.settingsLeaveFamily,
        ]) {
          expect(
            find.bySemanticsIdentifier(identifier),
            findsOneWidget,
            reason: identifier,
          );
        }

        await tester.tap(
          find.bySemanticsIdentifier(
            PeopleSemanticsIds.settingsMemberRemove('u2'),
          ),
        );
        await tester.pumpAndSettle();

        for (final identifier in [
          PeopleSemanticsIds.settingsMemberRemoveCancel('u2'),
          PeopleSemanticsIds.settingsMemberRemoveConfirm('u2'),
        ]) {
          expect(
            find.bySemanticsIdentifier(identifier),
            findsOneWidget,
            reason: identifier,
          );
        }
      });
    });
  });

  group('InvitePeopleScreen semantics contract', () {
    testWidgets('invite form exposes email and send identifiers', (
      tester,
    ) async {
      await withSemantics(tester, () async {
        final cubit = _MockInvitePeopleCubit();
        addTearDown(cubit.close);
        when(() => cubit.state).thenReturn(InvitePeopleInitial());

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: RepositoryProvider<AuthService>.value(
              value: authService,
              child: BlocProvider<InvitePeopleCubit>.value(
                value: cubit,
                child: const InvitePeopleScreen(
                  familyName: 'Smith Family',
                  inviteCode: 'ABC123',
                ),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(
          find.bySemanticsIdentifier(PeopleSemanticsIds.inviteEmailField),
          findsOneWidget,
        );
        expect(
          find.bySemanticsIdentifier(PeopleSemanticsIds.inviteSendButton),
          findsOneWidget,
        );
      });
    });
  });
}
