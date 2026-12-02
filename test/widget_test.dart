import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:house_mira_core/analytics/analytics_service.dart';
import 'package:house_mira_core/auth/apple_sign_in_handler.dart';
import 'package:house_mira_core/auth/auth_service.dart';
import 'package:house_mira_core/auth/google_sign_in_handler.dart';
import 'package:house_mira_core/errors/failure.dart';
import 'package:house_mira/core/injections/service_locator.dart';
import 'package:house_mira_core/local_storage/local_storage_datasource.dart';
import 'package:house_mira_core/subscriptions/subscription_service.dart';
import 'package:house_mira_account/presentation/cubit/account_cubit.dart';
import 'package:house_mira_home/domain/usecase/get_home_data_usecase.dart';
import 'package:house_mira_home/domain/usecase/has_reminders_usecase.dart';
import 'package:house_mira_home/presentation/cubit/home_cubit.dart';
import 'package:house_mira_onboarding/data/datasource/onboarding_local_datasource.dart';
import 'package:house_mira_onboarding/presentation/views/onboarding_view.dart';
import 'package:house_mira_people/domain/entities/family_entity.dart';
import 'package:house_mira_people/domain/entities/person_entity.dart';
import 'package:house_mira_people/domain/repository/people_repository.dart';
import 'package:house_mira_people/domain/usecase/create_family_usecase.dart';
import 'package:house_mira_people/domain/usecase/get_people_usecase.dart';
import 'package:house_mira_people/domain/usecase/join_family_usecase.dart';
import 'package:house_mira_people/presentation/cubit/people_cubit.dart';
import 'package:house_mira_people/presentation/cubit/people_state.dart'
    show PeopleEmpty;
import 'package:house_mira_people/presentation/views/invite_people_screen.dart';
import 'package:house_mira_reminders/application/is_at_reminder_limit_usecase.dart';
import 'package:house_mira_reminders/application/reminder_notification_service.dart';
import 'package:house_mira_reminders/data/models/reminder_model.dart';
import 'package:house_mira_reminders/domain/entities/reminder_entity.dart';
import 'package:house_mira_reminders/domain/entities/reminder_lead_time.dart';
import 'package:house_mira_reminders/domain/entities/reminder_type.dart';
import 'package:house_mira_reminders/domain/repository/reminder_repository.dart';
import 'package:house_mira_reminders/domain/usecase/get_reminder_usecase.dart';
import 'package:house_mira_reminders/presentation/cubit/reminders_cubit.dart';
import 'package:house_mira/main.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'mock_firebase.dart';

class _NoopNotificationService implements IReminderNotificationService {
  @override
  Future<void> init() async {}

  @override
  Stream<String?> get onNotificationTap => const Stream.empty();

  @override
  Future<String?> getLaunchPayload() async => null;

  @override
  Future<bool> hasSystemPermission() async => false;

  @override
  Future<bool> requestSystemPermission() async => false;

  @override
  Future<bool> canScheduleExactAlarms() async => true;

  @override
  Future<void> requestExactAlarmPermission() async {}

  @override
  Future<ReminderNotificationPrefs> getReminderNotification(
    String reminderId,
  ) async => ReminderNotificationPrefs.disabled;

  @override
  Future<bool> setReminderNotification({
    required String reminderId,
    required bool enabled,
    required ReminderLeadTime leadTime,
    required DateTime? dueDate,
    required String title,
    required String body,
    required String repeatRule,
  }) async => true;

  @override
  Future<void> cancelReminderNotification(String reminderId) async {}

  @override
  Future<bool> showTestNotification({
    required String title,
    required String body,
  }) async => true;

  @override
  Future<void> rescheduleAll(List<ReminderEntity> reminders) async {}
}

class _MockSupabaseClient extends Mock implements SupabaseClient {}

class _MockGoogleSignInHandler extends Mock implements IGoogleSignInHandler {}

class _MockAppleSignInHandler extends Mock implements IAppleSignInHandler {}

/// Paid by default so existing tests exercise the uncapped path.
class _PaidSubscriptions extends SubscriptionService {
  @override
  Future<bool> isPro({String? userId}) async => true;
}

class _FakeAuthService extends AuthService {
  _FakeAuthService()
    : super(
        supabaseClient: _MockSupabaseClient(),
        googleSignInHandler: _MockGoogleSignInHandler(),
        appleSignInHandler: _MockAppleSignInHandler(),
      );

  @override
  bool isLoggedIn() => true;

  @override
  String? get currentUserId => 'fake-user';
}

class _FakePeopleRepository implements PeopleRepository {
  _FakePeopleRepository({this.familyName = 'Fam', this.inviteCode = 'ABC'});

  /// Empty name/inviteCode drives PeopleCubit to [PeopleEmpty], which is what
  /// the People tab test asserts. Home keeps its own fake with 'Fam'.
  final String familyName;
  final String inviteCode;

  @override
  Future<Either<Exception, List<PersonEntity>>> getPeople() async =>
      const Right([]);

  @override
  Future<Either<Exception, bool>> createFamily({
    required String name,
    required String inviteCode,
  }) async => const Right(true);

  @override
  Future<Either<Exception, FamilyEntity>> getMyFamily() async =>
      Right(FamilyEntity(name: familyName, inviteCode: inviteCode));

  @override
  Future<Either<Exception, bool>> joinFamily({
    required String inviteCode,
  }) async => const Right(true);

  @override
  Future<FamilyEntity?> getFamilyBy(String id) async =>
      FamilyEntity(name: familyName, inviteCode: inviteCode);

  @override
  Future<List<String>> getFamilyIdsForUser(String userId) async => [
    'fake-family',
  ];

  @override
  Future<List<PersonEntity>> getProfilesWithRoleForFamily(
    String familyId,
  ) async => [];

  @override
  Future<List<String>> getMyFamilyRole() async => ['member'];

  @override
  Future<Either<Exception, bool>> updateFamilyName({
    required String familyId,
    required String name,
  }) async => const Right(true);

  @override
  Future<Either<Exception, bool>> removeMember({
    required String familyId,
    required String userId,
  }) async => const Right(true);

  @override
  Future<Either<Exception, bool>> deleteFamily({
    required String familyId,
  }) async => const Right(true);

  @override
  Future<Either<Exception, String?>> getMyFamilyId() async =>
      const Right('fake-family');
}

class _FakeReminderRepository implements ReminderRepository {
  @override
  Future<Either<Failure, List<ReminderEntity>>> getReminders(
    String familyId,
  ) async => const Right([]);

  @override
  Future<Either<Failure, int>> getRemindersCount(String familyId) async =>
      const Right(0);

  @override
  Future<Either<Failure, List<ReminderEntity>>> getRemindersByTypeAndFamily({
    required ReminderType type,
    required String familyId,
  }) async => const Right([]);

  @override
  Future<Either<Failure, String>> createReminder(
    ReminderModel reminder,
    String familyId,
  ) async => const Right('fake-reminder-id');

  @override
  Future<Either<Failure, bool>> updateReminder(ReminderModel reminder) async =>
      const Right(true);

  @override
  Future<Either<Failure, bool>> removeReminder(String id) async =>
      const Right(true);
}

class _FakeFirebaseAnalytics extends Fake implements FirebaseAnalytics {
  @override
  Future<void> logScreenView({
    String? screenClass,
    String? screenName,
    Map<String, Object>? parameters,
    AnalyticsCallOptions? callOptions,
  }) async {}

  @override
  Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
    List<AnalyticsEventItem>? items,
    AnalyticsCallOptions? callOptions,
  }) async {}

  @override
  Future<void> setUserId({
    String? id,
    AnalyticsCallOptions? callOptions,
  }) async {}

  @override
  Future<void> setUserProperty({
    required String name,
    required String? value,
    AnalyticsCallOptions? callOptions,
  }) async {}

  @override
  Future<void> setAnalyticsCollectionEnabled(bool enabled) async {}

  @override
  Future<void> resetAnalyticsData() async {}
}

class _FakeAnalyticsService extends Fake implements AnalyticsService {
  final _analytics = _FakeFirebaseAnalytics();
  late final FirebaseAnalyticsObserver _observer = FirebaseAnalyticsObserver(
    analytics: _analytics,
  );

  @override
  FirebaseAnalyticsObserver get observer => _observer;
}

/// Pumps [widget] and lets the auth splash gate resolve.
///
/// [MyApp] holds navigation on the splash screen until Supabase
/// `onAuthStateChange` delivers the recovered initial session, which takes
/// an extra frame or two after the first build. Uses explicit pumps instead
/// of [WidgetTester.pumpAndSettle] because the splash progress indicator
/// animates indefinitely.
Future<void> _pumpAndResolveAuthGate(
  WidgetTester tester,
  Widget widget,
) async {
  await tester.pumpWidget(widget);
  await tester.pump();
  // Lets the splash-to-content route transition finish so gestures hit
  // the resolved screen instead of the exiting splash page.
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
}

Widget _pumpApp() {
  final fakeAuth = _FakeAuthService();
  final fakePeople = _FakePeopleRepository();
  final fakeReminders = _FakeReminderRepository();
  final emptyFamilyPeople = _FakePeopleRepository(
    familyName: '',
    inviteCode: '',
  );
  // Route-scoped cubits (see createRouter): factories resolve when the
  // shell builds its branches instead of eagerly at cold start.
  final homeCubit = HomeCubit(
    getHomeDataUsecase: GetIt.instance<GetHomeDataUsecase>(
      instanceName: 'getHomeDataUsecase',
    ),
    hasRemindersUsecase: HasRemindersUsecase(
      authService: fakeAuth,
      peopleRepository: fakePeople,
      reminderRepository: fakeReminders,
    ),
  );
  final remindersCubit = RemindersCubit(
    getReminderUsecase: GetReminderUsecase(
      repository: fakeReminders,
      peopleRepository: fakePeople,
    ),
    peopleRepository: fakePeople,
    authService: fakeAuth,
    reminderRepository: fakeReminders,
    notificationService: _NoopNotificationService(),
    isAtReminderLimitUsecase: IsAtReminderLimitUsecase(
      subscriptionService: _PaidSubscriptions(),
      reminderRepository: fakeReminders,
    ),
  );
  final peopleCubit = PeopleCubit(
    getPeopleUsecase: GetPeopleUsecase(repository: emptyFamilyPeople),
    createFamilyUsecase: CreateFamilyUsecase(repository: emptyFamilyPeople),
    joinFamilyUsecase: JoinFamilyUsecase(repository: emptyFamilyPeople),
    authService: fakeAuth,
  );
  final accountCubit = AccountCubit(
    authService: fakeAuth,
    peopleRepository: fakePeople,
    subscriptionService: _PaidSubscriptions(),
  );
  // Tab factories return shared instances via BlocProvider.value (never
  // closed by the provider), so close them manually like other suites.
  addTearDown(homeCubit.close);
  addTearDown(remindersCubit.close);
  addTearDown(peopleCubit.close);
  addTearDown(accountCubit.close);
  return MyApp(
    onboardingCompleted: true,
    homeCubitFactory: () => homeCubit,
    remindersCubitFactory: () => remindersCubit,
    peopleCubitFactory: () => peopleCubit,
    accountCubitFactory: () => accountCubit,
  );
}

Widget _pumpAppWithOnboarding() {
  final fakeAuth = _FakeAuthService();
  final fakePeople = _FakePeopleRepository();
  final fakeReminders = _FakeReminderRepository();
  final homeCubit = HomeCubit(
    getHomeDataUsecase: GetIt.instance<GetHomeDataUsecase>(
      instanceName: 'getHomeDataUsecase',
    ),
    hasRemindersUsecase: HasRemindersUsecase(
      authService: fakeAuth,
      peopleRepository: fakePeople,
      reminderRepository: fakeReminders,
    ),
  );
  final remindersCubit = RemindersCubit(
    getReminderUsecase: GetReminderUsecase(
      repository: fakeReminders,
      peopleRepository: fakePeople,
    ),
    peopleRepository: fakePeople,
    authService: fakeAuth,
    reminderRepository: fakeReminders,
    notificationService: _NoopNotificationService(),
    isAtReminderLimitUsecase: IsAtReminderLimitUsecase(
      subscriptionService: _PaidSubscriptions(),
      reminderRepository: fakeReminders,
    ),
  );
  final peopleCubit = PeopleCubit(
    getPeopleUsecase: GetPeopleUsecase(repository: fakePeople),
    createFamilyUsecase: CreateFamilyUsecase(repository: fakePeople),
    joinFamilyUsecase: JoinFamilyUsecase(repository: fakePeople),
    authService: fakeAuth,
  );
  final accountCubit = AccountCubit(
    authService: fakeAuth,
    peopleRepository: fakePeople,
    subscriptionService: _PaidSubscriptions(),
  );
  addTearDown(homeCubit.close);
  addTearDown(remindersCubit.close);
  addTearDown(peopleCubit.close);
  addTearDown(accountCubit.close);
  return MyApp(
    onboardingCompleted: false,
    homeCubitFactory: () => homeCubit,
    remindersCubitFactory: () => remindersCubit,
    peopleCubitFactory: () => peopleCubit,
    accountCubitFactory: () => accountCubit,
  );
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({'onboarding_completed': true});
    TestWidgetsFlutterBinding.ensureInitialized();
    setupFirebaseMock();
    await Firebase.initializeApp();
    await Supabase.initialize(
      url: 'https://mock.supabase.co',
      publishableKey: 'mock-anon-key',
    );
    // Register only what MyApp / views resolve via GetIt. The production
    // ServiceLocator creates a real AnalyticsService backed by
    // FirebaseAnalytics.instance, which throws in tests, so register a fake.
    await GetIt.instance.reset();
    slInstance
      ..registerSingleton<AnalyticsService>(
        _FakeAnalyticsService(),
        instanceName: 'analyticsService',
      )
      ..registerSingleton<OnboardingLocalDatasource>(
        OnboardingLocalDatasource(),
        instanceName: 'onboardingLocalDatasource',
      )
      ..registerSingleton<LocalStorageDatasource>(
        LocalStorageDatasource(),
        instanceName: 'localStorageDatasource',
      )
      ..registerSingleton<GetHomeDataUsecase>(
        GetHomeDataUsecase(
          authService: _FakeAuthService(),
          peopleRepository: _FakePeopleRepository(),
          reminderRepository: _FakeReminderRepository(),
        ),
        instanceName: 'getHomeDataUsecase',
      );
  });

  tearDownAll(() async {
    await GetIt.instance.reset();
  });

  group('MainShell', () {
    testWidgets('displays Home tab by default', (tester) async {
      await _pumpAndResolveAuthGate(tester, _pumpApp());
      await tester.pump();

      expect(find.text('Fam'), findsOneWidget);
      expect(find.text('Upcoming Reminders'), findsOneWidget);
      expect(find.text('Search Content'), findsNothing);

      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('displays bottom navigation bar with 4 items', (tester) async {
      await _pumpAndResolveAuthGate(tester, _pumpApp());

      expect(find.byType(BottomNavigationBar), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Reminders'), findsOneWidget);
      expect(find.text('People'), findsOneWidget);
      expect(find.text('Account'), findsOneWidget);

      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('switches tabs when tapping navigation items', (tester) async {
      await _pumpAndResolveAuthGate(tester, _pumpApp());
      await tester.pump();

      await tester.tap(find.text('Reminders'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(find.text('No reminders yet'), findsOneWidget);

      await tester.tap(find.text('People'));
      await tester.pump();
      await tester.pump();
      expect(find.text('No family members yet'), findsOneWidget);
      expect(
        find.text('Add your first family member to get started.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Account'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Account'), findsAtLeastNWidgets(1));

      await tester.tap(find.text('Home'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Fam'), findsOneWidget);
      // Tab taps switch shell branches; invite screens must never be
      // pushed over the shell by bottom-navigation.
      expect(find.byType(InvitePeopleScreen), findsNothing);
    });

    testWidgets('exposes the navigation semantics the device e2e suite taps', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      try {
        await _pumpAndResolveAuthGate(tester, _pumpApp());
        await tester.pump();

        const identifiers = [
          'nav-home',
          'nav-people',
          'nav-notes',
          'nav-reminders',
          'nav-account',
        ];
        for (final identifier in identifiers) {
          expect(find.bySemanticsIdentifier(identifier), findsOneWidget);
        }

        // The device benchmark times a tab switch by waiting for this flag to
        // flip, so the identifiers and the selected state are the contract.
        SemanticsNode semanticsNode(String identifier) {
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
            throw StateError(
              'No semantics node carries the identifier $identifier.',
            );
          }
          return node;
        }

        bool isSelected(String identifier) =>
            semanticsNode(identifier).flagsCollection.isSelected ==
            Tristate.isTrue;

        expect(isSelected('nav-home'), isTrue);
        expect(isSelected('nav-reminders'), isFalse);

        await tester.tap(find.bySemanticsIdentifier('nav-reminders'));
        await tester.pump();
        await tester.pump(const Duration(seconds: 2));
        expect(isSelected('nav-reminders'), isTrue);
        expect(isSelected('nav-home'), isFalse);

        await tester.pump(const Duration(seconds: 1));
      } finally {
        semantics.dispose();
      }
    });
  });

  group('MyApp', () {
    testWidgets('has correct app title', (tester) async {
      await tester.pumpWidget(_pumpApp());

      final title = tester.widget<MaterialApp>(find.byType(MaterialApp)).title;
      await tester.pump(const Duration(seconds: 11));
      expect(title, 'HouseMira');
    });

    testWidgets('renders shell when onboarding completed', (tester) async {
      await _pumpAndResolveAuthGate(tester, _pumpApp());

      await tester.pump(const Duration(seconds: 11));
      expect(find.byType(BottomNavigationBar), findsOneWidget);
    });
  });

  group('Onboarding', () {
    testWidgets('shows onboarding when not completed', (tester) async {
      await _pumpAndResolveAuthGate(tester, _pumpAppWithOnboarding());

      expect(find.byType(OnboardingView), findsOneWidget);
      expect(find.text('Your Family,\nIn One Place'), findsOneWidget);
    });

    testWidgets('displays 3 pages with navigation dots', (tester) async {
      await _pumpAndResolveAuthGate(tester, _pumpAppWithOnboarding());

      expect(find.text('Your Family,\nIn One Place'), findsOneWidget);

      final pageView = find.byType(PageView);
      await tester.drag(pageView, const Offset(-500, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Smart Family\nReminders'), findsOneWidget);

      await tester.drag(pageView, const Offset(-500, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Secure & Private\nBy Design'), findsOneWidget);
    });

    testWidgets('shows skip and next buttons', (tester) async {
      await _pumpAndResolveAuthGate(tester, _pumpAppWithOnboarding());

      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('Next Step'), findsOneWidget);
      expect(find.text('Get Started'), findsNothing);
    });

    testWidgets('shows Get Started on last page', (tester) async {
      await _pumpAndResolveAuthGate(tester, _pumpAppWithOnboarding());

      expect(find.text('Next Step'), findsOneWidget);
      await tester.tap(find.text('Next Step'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Smart Family\nReminders'), findsOneWidget);
      expect(find.text('Next Step'), findsOneWidget);

      await tester.tap(find.text('Next Step'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Secure & Private\nBy Design'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);
    });

    testWidgets('skip jumps to last page', (tester) async {
      await _pumpAndResolveAuthGate(tester, _pumpAppWithOnboarding());

      await tester.tap(find.text('Skip'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.text('Secure & Private\nBy Design'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);
      expect(find.byType(BottomNavigationBar), findsNothing);
    });

    testWidgets('completes onboarding on Get Started', (tester) async {
      await _pumpAndResolveAuthGate(tester, _pumpAppWithOnboarding());

      await tester.tap(find.text('Skip'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      await tester.tap(find.text('Get Started'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      expect(find.byType(BottomNavigationBar), findsOneWidget);

      final datasource = GetIt.instance<OnboardingLocalDatasource>(
        instanceName: 'onboardingLocalDatasource',
      );
      final completed = await datasource.isOnboardingCompleted();
      expect(completed, isTrue);
    });
  });
}
