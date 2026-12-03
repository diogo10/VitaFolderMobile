import 'dart:async';

import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:get_it/get_it.dart';
import 'package:house_mira/main.dart';
import 'package:house_mira_account/presentation/cubit/account_cubit.dart';
import 'package:house_mira_core/analytics/analytics_service.dart';
import 'package:house_mira_core/auth/auth_service.dart';
import 'package:house_mira_core/auth/auth_state_notifier.dart';
import 'package:house_mira_core/errors/failure.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/local_storage/local_storage_datasource.dart';
import 'package:house_mira_core/subscriptions/subscription_service.dart';
import 'package:house_mira_home/domain/usecase/get_home_data_usecase.dart';
import 'package:house_mira_home/domain/usecase/has_reminders_usecase.dart';
import 'package:house_mira_home/presentation/cubit/home_cubit.dart';
import 'package:house_mira_home/presentation/views/home_view.dart';
import 'package:house_mira_notes/application/is_at_note_limit_usecase.dart';
import 'package:house_mira_notes/domain/repository/notes_repository.dart';
import 'package:house_mira_notes/domain/usecase/create_note_usecase.dart';
import 'package:house_mira_notes/domain/usecase/delete_note_usecase.dart';
import 'package:house_mira_notes/domain/usecase/get_notes_usecase.dart';
import 'package:house_mira_notes/domain/usecase/update_note_usecase.dart';
import 'package:house_mira_notes/presentation/cubit/notes_cubit.dart';
import 'package:house_mira_onboarding/data/datasource/onboarding_local_datasource.dart';
import 'package:house_mira_onboarding/presentation/views/onboarding_view.dart';
import 'package:house_mira_paywall/data/repository/paywall_repository_impl.dart';
import 'package:house_mira_paywall/domain/entities/paywall_data.dart';
import 'package:house_mira_paywall/domain/repository/paywall_repository.dart';
import 'package:house_mira_paywall/domain/usecase/get_paywall_data_usecase.dart';
import 'package:house_mira_paywall/domain/usecase/restore_purchases_usecase.dart';
import 'package:house_mira_paywall/domain/usecase/start_trial_usecase.dart';
import 'package:house_mira_paywall/presentation/cubit/paywall_cubit.dart';
import 'package:house_mira_people/domain/entities/family_entity.dart';
import 'package:house_mira_people/domain/entities/people_data.dart';
import 'package:house_mira_people/domain/repository/people_repository.dart';
import 'package:house_mira_people/domain/usecase/create_family_usecase.dart';
import 'package:house_mira_people/domain/usecase/get_people_usecase.dart';
import 'package:house_mira_people/domain/usecase/join_family_usecase.dart';
import 'package:house_mira_people/presentation/cubit/people_cubit.dart';
import 'package:house_mira_people/presentation/views/people_view.dart';
import 'package:house_mira_reminders/application/is_at_reminder_limit_usecase.dart';
import 'package:house_mira_reminders/application/reminder_notification_service.dart';
import 'package:house_mira_reminders/domain/entities/reminder_entity.dart';
import 'package:house_mira_reminders/domain/entities/reminder_lead_time.dart';
import 'package:house_mira_reminders/domain/entities/reminder_type.dart';
import 'package:house_mira_reminders/domain/repository/reminder_repository.dart';
import 'package:house_mira_reminders/domain/usecase/get_reminder_usecase.dart';
import 'package:house_mira_reminders/presentation/cubit/reminders_cubit.dart';
import 'package:house_mira_reminders/presentation/screens/reminders_view.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';

/// Shared harness for the critical-path journey:
/// onboarding → home → reminders → people.
///
/// Both entrypoints delegate here so the fakes, flow steps and test bodies
/// exist once:
///
/// * `test/integration/critical_path_test.dart` runs on the host under plain
///   `flutter test` (and `flutter test --coverage` in CI without an emulator).
/// * `integration_test/critical_path_test.dart` runs the same journey on a
///   device via `flutter test integration_test`.
///
/// All backends are faked: the goal is to pin the navigation contract (route
/// table, tab order, onboarding gate) so a router or shell refactor that
/// breaks the journey fails fast before reaching manual QA.
///
/// Startup budget: the home journey must settle within [startupBudget] on a
/// test host. Device budgets are enforced separately in CI
/// (`tool/performance_budgets.json` + build reporting); the constant below is
/// checked against `test_host_startup_s` by `tool/check_performance_budgets.sh`.
const startupBudget = Duration(seconds: 15);

class MockObserver extends Mock implements FirebaseAnalyticsObserver {}

class FakeAnalyticsService extends Fake implements AnalyticsService {
  @override
  FirebaseAnalyticsObserver get observer => MockObserver();
}

class MockAuthService extends Mock implements AuthService {}

/// Paid by default so existing tests exercise the uncapped path.
class PaidSubscriptions extends SubscriptionService {
  @override
  Future<bool> isPro({String? userId}) async => true;
}

class MockGetHomeDataUsecase extends Mock implements GetHomeDataUsecase {}

class MockHasRemindersUsecase extends Mock implements HasRemindersUsecase {}

class MockGetPeopleUsecase extends Mock implements GetPeopleUsecase {}

class MockCreateFamilyUsecase extends Mock implements CreateFamilyUsecase {}

class MockJoinFamilyUsecase extends Mock implements JoinFamilyUsecase {}

class MockPeopleRepository extends Mock implements PeopleRepository {}

class MockGetReminderUsecase extends Mock implements GetReminderUsecase {}

class MockReminderRepository extends Mock implements ReminderRepository {}

class MockNotesRepository extends Mock implements NotesRepository {}

/// Serves the mocked paywall catalog without touching RevenueCat, so the
/// paywall route renders its loaded layout in widget tests.
class FakePaywallRepository implements PaywallRepository {
  @override
  Future<Either<Exception, PaywallData>> getPaywallData() async =>
      const Right(PaywallRepositoryImpl.mockedData);

  @override
  Future<Either<Exception, Unit>> startTrial({required String planId}) async =>
      const Right(unit);

  @override
  Future<Either<Exception, Unit>> restorePurchases() async => const Right(unit);
}

class FakeNotificationService implements IReminderNotificationService {
  final tapController = StreamController<String?>.broadcast();

  @override
  Future<void> init() async {}

  @override
  Stream<String?> get onNotificationTap => tapController.stream;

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

/// Owns the fake services and the user-flow steps shared by the host and
/// device critical-path entrypoints.
class CriticalPathHarness {
  late MockAuthService authService;
  late MockPeopleRepository peopleRepository;
  late MockNotesRepository notesRepository;
  late MockGetReminderUsecase getReminderUsecase;
  late MockGetPeopleUsecase getPeopleUsecase;
  late FakeNotificationService notifications;

  /// Registers fallbacks required by mocktail's `any()` matchers.
  void registerFallbacks() {
    registerFallbackValue(ReminderType.custom);
  }

  /// Resets DI and installs the fakes. Call from `setUp`.
  Future<void> install() async {
    await GetIt.instance.reset();
    GetIt.instance.registerSingleton<AnalyticsService>(
      FakeAnalyticsService(),
      instanceName: 'analyticsService',
    );

    authService = MockAuthService();
    peopleRepository = MockPeopleRepository();
    notesRepository = MockNotesRepository();
    getReminderUsecase = MockGetReminderUsecase();
    getPeopleUsecase = MockGetPeopleUsecase();
    notifications = FakeNotificationService();
    addTearDown(notifications.tapController.close);

    when(() => authService.isLoggedIn()).thenReturn(true);
    when(() => authService.currentUserId).thenReturn('fake-user');
    when(() => authService.getCurrentProfile()).thenAnswer(
      (_) async => (name: 'Maria Silva', email: 'maria@example.com'),
    );
    when(() => peopleRepository.getFamilyIdsForUser(any()))
        .thenAnswer((_) async => ['fake-family']);
    when(() => peopleRepository.getMyFamilyRole())
        .thenAnswer((_) async => ['member']);
    when(() => peopleRepository.getProfilesWithRoleForFamily(any()))
        .thenAnswer((_) async => []);
    when(() => peopleRepository.getMyFamily()).thenAnswer(
      (_) async => Right(FamilyEntity(name: 'Fam', inviteCode: 'ABC')),
    );
    when(() => notesRepository.getNotes(any()))
        .thenAnswer((_) async => const Right([]));
    when(() => notesRepository.getNotesCount(any()))
        .thenAnswer((_) async => const Right(0));
    when(() => getReminderUsecase(any(), type: any(named: 'type')))
        .thenAnswer((_) async => const Right([]));
    when(() => getPeopleUsecase()).thenAnswer(
      (_) async => Right(
        PeopleData(
          family: FamilyEntity(name: '', inviteCode: ''),
          people: const [],
        ),
      ),
    );
  }

  /// Tears down DI. Call from `tearDown`.
  Future<void> dispose() async {
    await GetIt.instance.reset();
  }

  Widget pumpApp({
    bool onboardingCompleted = true,
    AuthStateNotifier? authStateNotifier,
    String? initialLocation,
    bool enableLimitAndPaywall = false,
  }) {
    final getHomeData = MockGetHomeDataUsecase();
    final hasReminders = MockHasRemindersUsecase();
    when(getHomeData.call).thenAnswer((_) async => Left(NoDataException()));
    when(hasReminders.call).thenAnswer((_) async => const Right(false));
    // Route-scoped cubits: only the visited route's factory is resolved,
    // so untouched tabs stay unbuilt until first navigation.
    final homeCubit = HomeCubit(
      getHomeDataUsecase: getHomeData,
      hasRemindersUsecase: hasReminders,
    );
    final reminderRepository = MockReminderRepository();
    final remindersCubit = RemindersCubit(
      getReminderUsecase: getReminderUsecase,
      peopleRepository: peopleRepository,
      authService: authService,
      reminderRepository: reminderRepository,
      notificationService: notifications,
      isAtReminderLimitUsecase: IsAtReminderLimitUsecase(
        subscriptionService: PaidSubscriptions(),
        reminderRepository: reminderRepository,
      ),
    );
    final peopleCubit = PeopleCubit(
      getPeopleUsecase: getPeopleUsecase,
      createFamilyUsecase: MockCreateFamilyUsecase(),
      joinFamilyUsecase: MockJoinFamilyUsecase(),
      authService: authService,
    );
    final accountCubit = AccountCubit(
      authService: authService,
      peopleRepository: peopleRepository,
      subscriptionService: PaidSubscriptions(),
    );
    final notesCubit = NotesCubit(
      getNotesUsecase: GetNotesUsecase(
        repository: notesRepository,
        peopleRepository: peopleRepository,
      ),
      createNoteUsecase: CreateNoteUsecase(repository: notesRepository),
      updateNoteUsecase: UpdateNoteUsecase(repository: notesRepository),
      deleteNoteUsecase: DeleteNoteUsecase(repository: notesRepository),
      peopleRepository: peopleRepository,
      authService: authService,
      isAtNoteLimitUsecase: IsAtNoteLimitUsecase(
        subscriptionService: PaidSubscriptions(),
        notesRepository: notesRepository,
      ),
    );
    // One-shot route: the router owns the cubit via `BlocProvider(create:)`
    // and closes it on pop, so the factory must return a fresh instance.
    PaywallCubit createPaywallCubit() {
      final repository = FakePaywallRepository();
      return PaywallCubit(
        getPaywallDataUsecase: GetPaywallDataUsecase(repository: repository),
        startTrialUsecase: StartTrialUsecase(repository: repository),
        restorePurchasesUsecase: RestorePurchasesUsecase(
          repository: repository,
        ),
        subscriptionService: PaidSubscriptions(),
      );
    }

    addTearDown(() async {
      await homeCubit.close();
      await remindersCubit.close();
      await peopleCubit.close();
      await accountCubit.close();
      await notesCubit.close();
    });
    return Provider<AuthService>.value(
      value: authService,
      child: MyApp(
        onboardingCompleted: onboardingCompleted,
        authStateNotifier: authStateNotifier,
        notificationService: notifications,
        initialLocation: initialLocation,
        enableLimitAndPaywall: enableLimitAndPaywall,
        homeCubitFactory: () => homeCubit,
        remindersCubitFactory: () => remindersCubit,
        peopleCubitFactory: () => peopleCubit,
        accountCubitFactory: () => accountCubit,
        notesCubitFactory: () => notesCubit,
        paywallCubitFactory: createPaywallCubit,
        localStorageDatasourceFactory: LocalStorageDatasource.new,
        onboardingDatasourceFactory: OnboardingLocalDatasource.new,
      ),
    );
  }

  /// Pumps a fixed number of frames so route transitions settle without
  /// depending on real timers.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();
  }

  /// Pumps the app shell and settles the first frame.
  Future<void> startApp(
    WidgetTester tester, {
    bool onboardingCompleted = true,
    AuthStateNotifier? authStateNotifier,
    String? initialLocation,
    bool enableLimitAndPaywall = false,
  }) async {
    await tester.pumpWidget(
      pumpApp(
        onboardingCompleted: onboardingCompleted,
        authStateNotifier: authStateNotifier,
        initialLocation: initialLocation,
        enableLimitAndPaywall: enableLimitAndPaywall,
      ),
    );
    await settle(tester);
  }

  /// Taps a bottom-navigation tab and settles the resulting route.
  Future<void> tapTab(WidgetTester tester, String label) async {
    final labelFinder = find.descendant(
      of: find.byType(BottomNavigationBar),
      matching: find.text(label),
    );
    expect(labelFinder, findsOneWidget, reason: 'tab "$label" missing');
    await tester.tap(labelFinder);
    await settle(tester);
  }

  /// Drives onboarding page 1 → 2 → 3 and taps Get Started.
  ///
  /// Returns whether the widget invoked its completion callback.
  Future<bool> completeOnboarding(WidgetTester tester) async {
    var completed = false;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: OnboardingView(onComplete: () => completed = true),
      ),
    );
    await tester.pump();

    await tester.tap(find.text('Next Step'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Next Step'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Get Started'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pump();

    return completed;
  }
}

/// Registers the critical-path tests shared by the host and device
/// entrypoints. Call from `main()` after binding initialization.
void defineCriticalPathTests() {
  final harness = CriticalPathHarness();

  setUpAll(harness.registerFallbacks);
  setUp(harness.install);
  tearDown(harness.dispose);

  group('critical path: onboarding -> home -> reminders -> people', () {
    testWidgets('onboarding gate shows before the home shell', (tester) async {
      final notifier = AuthStateNotifier();
      addTearDown(notifier.dispose);

      await harness.startApp(
        tester,
        onboardingCompleted: false,
        authStateNotifier: notifier,
      );

      expect(find.byType(OnboardingView), findsOneWidget);
      expect(find.byType(HomeView), findsNothing);
    });

    testWidgets('onboarding flow completes through all three pages', (
      tester,
    ) async {
      final completed = await harness.completeOnboarding(tester);

      expect(completed, isTrue);
    });

    testWidgets('home -> reminders -> people -> home journey', (tester) async {
      final notifier = AuthStateNotifier();
      addTearDown(notifier.dispose);
      final stopwatch = Stopwatch()..start();

      await harness.startApp(tester, authStateNotifier: notifier);

      expect(find.byType(HomeView), findsOneWidget);

      await harness.tapTab(tester, 'Reminders');
      expect(find.byType(RemindersView), findsOneWidget);

      await harness.tapTab(tester, 'People');
      expect(find.byType(PeopleView), findsOneWidget);

      await harness.tapTab(tester, 'Home');
      expect(find.byType(HomeView), findsOneWidget);

      stopwatch.stop();
      expect(
        stopwatch.elapsed,
        lessThan(startupBudget),
        reason: 'critical-path journey exceeded $startupBudget',
      );
    });

    testWidgets('cold start lands on home within the startup budget', (
      tester,
    ) async {
      final notifier = AuthStateNotifier();
      addTearDown(notifier.dispose);
      final stopwatch = Stopwatch()..start();

      await harness.startApp(tester, authStateNotifier: notifier);

      stopwatch.stop();
      expect(find.byType(HomeView), findsOneWidget);
      expect(
        stopwatch.elapsed,
        lessThan(startupBudget),
        reason: 'cold start exceeded $startupBudget',
      );
    });
  });
}
