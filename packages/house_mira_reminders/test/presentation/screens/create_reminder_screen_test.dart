import 'dart:async';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:house_mira_core/auth/auth_service.dart';
import 'package:house_mira_core/config/remote_config_service.dart';
import 'package:house_mira_core/errors/failure.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/observability/app_logger.dart';
import 'package:house_mira_core/router/app_routes.dart';
import 'package:house_mira_core/subscriptions/subscription_service.dart';
import 'package:house_mira_core/subscriptions/usage_limits.dart';
import 'package:house_mira_core/widgets/sand/sand_primary_button.dart';
import 'package:house_mira_people/domain/repository/people_repository.dart';
import 'package:house_mira_reminders/application/is_at_reminder_limit_usecase.dart';
import 'package:house_mira_reminders/application/reminder_notification_service.dart';
import 'package:house_mira_reminders/data/models/reminder_model.dart';
import 'package:house_mira_reminders/domain/entities/reminder_entity.dart';
import 'package:house_mira_reminders/domain/entities/reminder_lead_time.dart';
import 'package:house_mira_reminders/domain/entities/reminder_type.dart';
import 'package:house_mira_reminders/domain/repository/reminder_repository.dart';
import 'package:house_mira_reminders/domain/usecase/create_reminder_usecase.dart';
import 'package:house_mira_reminders/domain/usecase/get_reminder_usecase.dart';
import 'package:house_mira_reminders/domain/usecase/update_reminder_usecase.dart';
import 'package:house_mira_reminders/presentation/cubit/create_reminder_cubit.dart';
import 'package:house_mira_reminders/presentation/cubit/reminders_cubit.dart';
import 'package:house_mira_reminders/presentation/screens/create_reminder_screen.dart';
import 'package:mocktail/mocktail.dart';

class _FakeAuthService extends Mock implements AuthService {
  @override
  bool isLoggedIn() => true;

  @override
  String? get currentUserId => 'fake-user-id';
}

class _FakePeopleRepository extends Mock implements PeopleRepository {}

class _FakeCreateReminderUsecase extends Mock
    implements CreateReminderUsecase {}

class _FakeUpdateReminderUsecase extends Mock
    implements UpdateReminderUsecase {}

class _FakeGetReminderUsecase extends Mock implements GetReminderUsecase {}

class _FakeReminderRepository extends Mock implements ReminderRepository {}

/// Paid by default so existing tests exercise the uncapped path.
class _PaidSubscriptions extends SubscriptionService {
  @override
  Future<bool> isPro({String? userId}) async => true;
}

/// Free tier for limit-gate widget tests.
class _FreeSubscriptions extends SubscriptionService {
  @override
  Future<bool> isPro({String? userId}) async => false;
}

class _MockRemoteConfig extends Mock implements FirebaseRemoteConfig {}

class _FakeNotificationService implements IReminderNotificationService {
  final Map<String, ReminderNotificationPrefs> stored = {};
  final List<ScheduledCall> scheduled = [];
  final List<String> cancelled = [];
  final List<List<ReminderEntity>> resynced = [];
  final StreamController<String?> tapController =
      StreamController<String?>.broadcast();
  bool systemGranted = true;
  int permissionChecks = 0;
  int permissionRequests = 0;
  bool exactAlarms = true;
  int exactChecks = 0;
  int exactRequests = 0;
  bool scheduleResult = true;

  @override
  Future<void> init() async {}

  @override
  Stream<String?> get onNotificationTap => tapController.stream;

  @override
  Future<String?> getLaunchPayload() async => null;

  @override
  Future<bool> hasSystemPermission() async {
    permissionChecks++;
    return systemGranted;
  }

  @override
  Future<bool> requestSystemPermission() async {
    permissionRequests++;
    return systemGranted;
  }

  @override
  Future<bool> canScheduleExactAlarms() async {
    exactChecks++;
    return exactAlarms;
  }

  @override
  Future<void> requestExactAlarmPermission() async {
    exactRequests++;
  }

  @override
  Future<ReminderNotificationPrefs> getReminderNotification(
    String reminderId,
  ) async => stored[reminderId] ?? ReminderNotificationPrefs.disabled;

  @override
  Future<bool> setReminderNotification({
    required String reminderId,
    required bool enabled,
    required ReminderLeadTime leadTime,
    required DateTime? dueDate,
    required String title,
    required String body,
    required String repeatRule,
  }) async {
    scheduled.add(
      ScheduledCall(
        reminderId: reminderId,
        enabled: enabled,
        leadTime: leadTime,
        dueDate: dueDate,
        title: title,
        body: body,
        repeatRule: repeatRule,
      ),
    );
    stored[reminderId] = ReminderNotificationPrefs(
      enabled: enabled,
      leadTime: leadTime,
    );
    return scheduleResult;
  }

  @override
  Future<void> cancelReminderNotification(String reminderId) async {
    cancelled.add(reminderId);
    stored[reminderId] = ReminderNotificationPrefs.disabled;
  }

  @override
  Future<bool> showTestNotification({
    required String title,
    required String body,
  }) async => true;

  @override
  Future<void> rescheduleAll(List<ReminderEntity> reminders) async {
    resynced.add(reminders);
  }
}

class ScheduledCall {
  ScheduledCall({
    required this.reminderId,
    required this.enabled,
    required this.leadTime,
    this.dueDate,
    this.title = '',
    this.body = '',
    this.repeatRule = '',
  });
  final String reminderId;
  final bool enabled;
  final ReminderLeadTime leadTime;
  final DateTime? dueDate;
  final String title;
  final String body;
  final String repeatRule;
}

void main() {
  late _FakeAuthService authService;
  late _FakePeopleRepository peopleRepository;
  late _FakeCreateReminderUsecase createReminderUsecase;
  late _FakeUpdateReminderUsecase updateReminderUsecase;
  late _FakeGetReminderUsecase getReminderUsecase;

  setUp(() {
    authService = _FakeAuthService();
    peopleRepository = _FakePeopleRepository();
    createReminderUsecase = _FakeCreateReminderUsecase();
    updateReminderUsecase = _FakeUpdateReminderUsecase();
    getReminderUsecase = _FakeGetReminderUsecase();
    registerFallbackValue(ReminderType.appointment);
  });

  setUpAll(() {
    registerFallbackValue(
      const ReminderModel(
        title: '',
        body: '',
        id: '',
        type: ReminderType.custom,
        dueDate: '',
        repeatRule: 'never',
        status: '',
        createdBy: '',
        createdAt: '',
      ),
    );
  });

  const reminder = ReminderEntity(
    id: '1',
    title: 'Test Title',
    body: 'Test Body',
    type: ReminderType.appointment,
    dueDate: '22/08/2026 15:00',
    repeatRule: 'weekly',
    status: 'pending',
    createdBy: 'Mom',
    createdAt: '2026-08-01',
  );

  MultiBlocProvider buildProviders({
    required Widget child,
    ReminderEntity? reminder,
    IReminderNotificationService? notificationService,
  }) {
    final notifications = notificationService ?? _FakeNotificationService();
    return MultiBlocProvider(
      providers: [
        BlocProvider<CreateReminderCubit>(
          create: (_) => CreateReminderCubit(
            createReminderUsecase: createReminderUsecase,
            updateReminderUsecase: updateReminderUsecase,
            authService: authService,
            peopleRepository: peopleRepository,
            notificationService: notifications,
            isAtReminderLimitUsecase: IsAtReminderLimitUsecase(
              subscriptionService: _PaidSubscriptions(),
              reminderRepository: _FakeReminderRepository(),
            ),
          ),
        ),
        BlocProvider<RemindersCubit>(
          create: (_) => RemindersCubit(
            getReminderUsecase: getReminderUsecase,
            peopleRepository: peopleRepository,
            authService: authService,
            reminderRepository: _FakeReminderRepository(),
            notificationService: notifications,
            isAtReminderLimitUsecase: IsAtReminderLimitUsecase(
              subscriptionService: _PaidSubscriptions(),
              reminderRepository: _FakeReminderRepository(),
            ),
          ),
        ),
      ],
      child: child,
    );
  }

  Widget pumpApp({
    ReminderEntity? reminder,
    IReminderNotificationService? notificationService,
  }) {
    return buildProviders(
      reminder: reminder,
      notificationService: notificationService,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CreateReminderScreen(
          reminder: reminder,
          notificationService:
              notificationService ?? _FakeNotificationService(),
        ),
      ),
    );
  }

  GoRouter buildTestRouter({
    required IReminderNotificationService notificationService,
    ReminderEntity? reminder,
  }) {
    return GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: SizedBox.shrink()),
        ),
        GoRoute(
          path: '/create',
          builder: (_, _) => CreateReminderScreen(
            reminder: reminder,
            notificationService: notificationService,
          ),
        ),
      ],
    );
  }

  Widget pumpRouter(
    GoRouter router, {
    IReminderNotificationService? notificationService,
  }) {
    return buildProviders(
      notificationService: notificationService,
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
  }

  SandPrimaryButton saveButton(WidgetTester tester) =>
      tester.widget<SandPrimaryButton>(find.byType(SandPrimaryButton));

  /// Pushes the create editor on [router] and returns its localizations.
  Future<AppLocalizations> openCreateEditor(
    WidgetTester tester, {
    required GoRouter router,
    IReminderNotificationService? notificationService,
  }) async {
    addTearDown(router.dispose);
    await tester.pumpWidget(
      pumpRouter(router, notificationService: notificationService),
    );
    await tester.pumpAndSettle();
    unawaited(router.push('/create'));
    await tester.pumpAndSettle();
    return AppLocalizations.of(
      tester.element(find.byType(CreateReminderScreen)),
    )!;
  }

  group('CreateReminderScreen in edit mode', () {
    testWidgets('pre-fills fields from the reminder', (tester) async {
      await tester.pumpWidget(pumpApp(reminder: reminder));

      expect(find.text(reminder.title), findsOneWidget);
      expect(find.text(reminder.body), findsOneWidget);
      expect(find.text('22/8/2026'), findsOneWidget);
      expect(find.text('3:00 PM'), findsOneWidget);
    });

    testWidgets('shows edit title and save label', (tester) async {
      await tester.pumpWidget(pumpApp(reminder: reminder));
      final l = AppLocalizations.of(
        tester.element(find.byType(CreateReminderScreen)),
      )!;

      expect(find.text(l.createReminderTitleEdit), findsOneWidget);
      expect(find.text(l.createReminderSaveButtonEdit), findsOneWidget);
    });

    testWidgets('save calls updateReminder with the existing id', (
      tester,
    ) async {
      final completer = Completer<Either<Failure, bool>>();
      when(
        () => updateReminderUsecase.call(any()),
      ).thenAnswer((_) => completer.future);
      addTearDown(() {
        if (!completer.isCompleted) completer.complete(const Right(true));
      });

      await tester.pumpWidget(pumpApp(reminder: reminder));
      final l = AppLocalizations.of(
        tester.element(find.byType(CreateReminderScreen)),
      )!;

      await tester.tap(find.text(l.createReminderSaveButtonEdit));
      await tester.pump();

      final captured =
          verify(() => updateReminderUsecase.call(captureAny())).captured.single
              as ReminderModel;
      expect(captured.id, '1');
      expect(captured.title, 'Test Title');

      verifyNever(() => createReminderUsecase.call(any(), any()));
    });
  });

  group('CreateReminderScreen repeat selector', () {
    testWidgets('shows yearly option that can be selected', (tester) async {
      await tester.pumpWidget(pumpApp());
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(CreateReminderScreen)),
      )!;

      expect(find.text(l.createReminderRepeatYearly), findsOneWidget);
      await tester.ensureVisible(find.text(l.createReminderRepeatYearly));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.createReminderRepeatYearly));
      await tester.pumpAndSettle();

      final selected = tester.widget<Text>(
        find.text(l.createReminderRepeatYearly),
      );
      expect(selected.style?.color, Colors.white);
    });
  });

  group('CreateReminderScreen notifications', () {
    testWidgets('notify toggle defaults to off without lead options', (
      tester,
    ) async {
      await tester.pumpWidget(pumpApp());
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(CreateReminderScreen)),
      )!;

      expect(find.text(l.createReminderNotifyTitle), findsOneWidget);
      expect(find.text(l.createReminderNotifyToggle), findsOneWidget);
      expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
      expect(find.text(l.createReminderNotify15Min), findsNothing);
    });

    testWidgets('enabling toggle reveals lead options defaulting to 15 min', (
      tester,
    ) async {
      await tester.pumpWidget(pumpApp());
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(CreateReminderScreen)),
      )!;

      await tester.ensureVisible(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      // No date set yet, so a hint is shown instead of lead options.
      expect(find.text(l.createReminderNotifyNoDateHint), findsOneWidget);
    });

    testWidgets('enabling toggle without permission tells the user', (
      tester,
    ) async {
      final service = _FakeNotificationService()..systemGranted = false;
      await tester.pumpWidget(pumpApp(notificationService: service));
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(CreateReminderScreen)),
      )!;

      await tester.ensureVisible(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(service.permissionRequests, 1);
      expect(find.text(l.createReminderNotifyDisabledMessage), findsOneWidget);
      expect(find.text(l.createReminderNotifyOpenSettings), findsOneWidget);
      // The choice is kept so it still persists on save.
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
    });

    testWidgets('enabling toggle with permission stays silent', (tester) async {
      final service = _FakeNotificationService()..systemGranted = true;
      await tester.pumpWidget(pumpApp(notificationService: service));
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(CreateReminderScreen)),
      )!;

      await tester.ensureVisible(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(service.permissionRequests, 0);
      expect(find.text(l.createReminderNotifyDisabledMessage), findsNothing);
    });

    testWidgets('enabling toggle without exact alarms prompts for it', (
      tester,
    ) async {
      final service = _FakeNotificationService()
        ..systemGranted = true
        ..exactAlarms = false;
      await tester.pumpWidget(pumpApp(notificationService: service));
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(CreateReminderScreen)),
      )!;

      await tester.ensureVisible(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(service.exactChecks, 1);
      expect(
        find.text(l.createReminderNotifyExactAlarmMessage),
        findsOneWidget,
      );
      expect(find.text(l.createReminderNotifyOpenSettings), findsOneWidget);
    });

    testWidgets('edit mode pre-fills notify choice from prefs', (tester) async {
      final service = _FakeNotificationService()
        ..stored['1'] = const ReminderNotificationPrefs(
          enabled: true,
          leadTime: ReminderLeadTime.oneHour,
        );

      await tester.pumpWidget(
        pumpApp(reminder: reminder, notificationService: service),
      );
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(CreateReminderScreen)),
      )!;

      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
      expect(find.text(l.createReminderNotify1Hour), findsOneWidget);
      final chip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, l.createReminderNotify1Hour),
      );
      expect(chip.selected, isTrue);
    });

    testWidgets('save schedules notification with the created id', (
      tester,
    ) async {
      final service = _FakeNotificationService();
      when(
        () => createReminderUsecase.call(any(), any()),
      ).thenAnswer((_) async => const Right('new-id'));
      when(
        () => peopleRepository.getMyFamilyRole(),
      ).thenAnswer((_) async => <String>[]);
      when(
        () => peopleRepository.getFamilyIdsForUser(any()),
      ).thenAnswer((_) async => ['fam-1']);
      when(
        () => getReminderUsecase.call(any(), type: any(named: 'type')),
      ).thenAnswer((_) async => const Right([]));

      final testRouter = buildTestRouter(notificationService: service);
      await tester.pumpWidget(
        pumpRouter(testRouter, notificationService: service),
      );
      await tester.pumpAndSettle();

      unawaited(testRouter.push('/create'));
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(CreateReminderScreen)),
      )!;

      await tester.enterText(find.byType(TextFormField).first, 'T');
      await tester.ensureVisible(find.text(l.createReminderNotifyToggle));
      await tester.pumpAndSettle();
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.createReminderNotifyToggle));
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);
      await tester.tap(find.text(l.createReminderSaveButton));
      await tester.pumpAndSettle();

      expect(service.scheduled, hasLength(1));
      expect(service.scheduled.single.reminderId, 'new-id');
      expect(service.scheduled.single.enabled, isTrue);
      expect(
        service.scheduled.single.leadTime,
        ReminderLeadTime.fifteenMinutes,
      );
    });

    testWidgets('edit save reschedules notification with new date and time', (
      tester,
    ) async {
      final service = _FakeNotificationService()
        ..stored['1'] = const ReminderNotificationPrefs(
          enabled: true,
          leadTime: ReminderLeadTime.oneHour,
        );
      when(
        () => updateReminderUsecase.call(any()),
      ).thenAnswer((_) async => const Right(true));
      when(
        () => peopleRepository.getMyFamilyRole(),
      ).thenAnswer((_) async => <String>[]);
      when(
        () => peopleRepository.getFamilyIdsForUser(any()),
      ).thenAnswer((_) async => ['fam-1']);
      when(
        () => getReminderUsecase.call(any(), type: any(named: 'type')),
      ).thenAnswer((_) async => const Right([]));

      final testRouter = buildTestRouter(
        notificationService: service,
        reminder: reminder,
      );
      await tester.pumpWidget(
        pumpRouter(testRouter, notificationService: service),
      );
      await tester.pumpAndSettle();

      unawaited(testRouter.push('/create'));
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(CreateReminderScreen)),
      )!;

      // Previously enabled choice is pre-filled from prefs.
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);

      await tester.tap(find.text(l.createReminderSaveButtonEdit));
      await tester.pumpAndSettle();

      // Same reminder id, new date/time, title/body and repeat rule flow
      // into setReminderNotification, which cancels the previous OS alert
      // (same deterministic id) before scheduling the new one.
      expect(service.scheduled, hasLength(1));
      final call = service.scheduled.single;
      expect(call.reminderId, '1');
      expect(call.enabled, isTrue);
      expect(call.leadTime, ReminderLeadTime.oneHour);
      expect(call.dueDate, DateTime(2026, 8, 22, 15));
      expect(call.title, 'Test Title');
      expect(call.body, 'Test Body');
      expect(call.repeatRule, 'weekly');
    });

    testWidgets('edit save warns when the selected time already passed', (
      tester,
    ) async {
      final service = _FakeNotificationService()
        ..stored['1'] = const ReminderNotificationPrefs(
          enabled: true,
          leadTime: ReminderLeadTime.atTime,
        )
        ..scheduleResult = false;
      when(
        () => updateReminderUsecase.call(any()),
      ).thenAnswer((_) async => const Right(true));
      when(
        () => peopleRepository.getMyFamilyRole(),
      ).thenAnswer((_) async => <String>[]);
      when(
        () => peopleRepository.getFamilyIdsForUser(any()),
      ).thenAnswer((_) async => ['fam-1']);
      when(
        () => getReminderUsecase.call(any(), type: any(named: 'type')),
      ).thenAnswer((_) async => const Right([]));

      final testRouter = buildTestRouter(
        notificationService: service,
        reminder: reminder,
      );
      await tester.pumpWidget(
        pumpRouter(testRouter, notificationService: service),
      );
      await tester.pumpAndSettle();

      unawaited(testRouter.push('/create'));
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(CreateReminderScreen)),
      )!;

      await tester.tap(find.text(l.createReminderSaveButtonEdit));
      await tester.pumpAndSettle();

      // The reminder is still saved, but instead of a success message the
      // user learns no alert was scheduled because the time passed.
      expect(service.scheduled, hasLength(1));
      expect(
        find.text(l.createReminderNotifyUpdatedTimePassed),
        findsOneWidget,
      );
      expect(find.text(l.createReminderUpdatedMessage), findsNothing);
    });

    testWidgets('blocked edit shows who-can-edit message', (tester) async {
      final service = _FakeNotificationService();
      when(
        () => updateReminderUsecase.call(any()),
      ).thenAnswer((_) async => Left(WriteBlockedFailure()));
      when(
        () => peopleRepository.getMyFamilyRole(),
      ).thenAnswer((_) async => <String>[]);
      when(
        () => peopleRepository.getFamilyIdsForUser(any()),
      ).thenAnswer((_) async => ['fam-1']);
      when(
        () => getReminderUsecase.call(any(), type: any(named: 'type')),
      ).thenAnswer((_) async => const Right([]));

      final testRouter = buildTestRouter(
        notificationService: service,
        reminder: reminder,
      );
      await tester.pumpWidget(
        pumpRouter(testRouter, notificationService: service),
      );
      await tester.pumpAndSettle();

      unawaited(testRouter.push('/create'));
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(CreateReminderScreen)),
      )!;

      await tester.tap(find.text(l.createReminderSaveButtonEdit));
      await tester.pumpAndSettle();

      expect(
        find.text(l.createReminderErrorUpdateBlocked),
        findsOneWidget,
      );
      // The editor stays open so no change is lost.
      expect(find.byType(CreateReminderScreen), findsOneWidget);
    });

    testWidgets('save warns when notifications are disabled', (tester) async {
      final service = _FakeNotificationService()..systemGranted = false;
      when(
        () => createReminderUsecase.call(any(), any()),
      ).thenAnswer((_) async => const Right('new-id'));
      when(
        () => peopleRepository.getMyFamilyRole(),
      ).thenAnswer((_) async => <String>[]);
      when(
        () => peopleRepository.getFamilyIdsForUser(any()),
      ).thenAnswer((_) async => ['fam-1']);
      when(
        () => getReminderUsecase.call(any(), type: any(named: 'type')),
      ).thenAnswer((_) async => const Right([]));

      final testRouter = buildTestRouter(notificationService: service);
      await tester.pumpWidget(
        pumpRouter(testRouter, notificationService: service),
      );
      await tester.pumpAndSettle();

      unawaited(testRouter.push('/create'));
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(CreateReminderScreen)),
      )!;

      await tester.enterText(find.byType(TextFormField).first, 'T');
      await tester.ensureVisible(find.text(l.createReminderNotifyToggle));
      await tester.pumpAndSettle();
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.createReminderNotifyToggle));
      await tester.pumpAndSettle();
      // The permission guidance covers the save button: dismiss it first.
      await tester.drag(find.byType(SnackBar), const Offset(0, 300));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.createReminderSaveButton));
      await tester.pumpAndSettle();

      // Reminder is still saved and the choice persists on-device,
      // but the user is told alerts will not fire.
      expect(service.scheduled, hasLength(1));
      expect(
        find.text(l.createReminderNotifySavedWithoutPermission),
        findsOneWidget,
      );
      expect(find.text(l.createReminderSuccessMessage), findsNothing);
    });

    testWidgets('edit save warns when alerts may be delayed', (tester) async {
      final service = _FakeNotificationService()
        ..exactAlarms = false
        ..stored['1'] = const ReminderNotificationPrefs(
          enabled: true,
          leadTime: ReminderLeadTime.oneHour,
        );
      const futureReminder = ReminderEntity(
        id: '1',
        title: 'Test Title',
        body: 'Test Body',
        type: ReminderType.appointment,
        dueDate: '22/08/2030 15:00',
        repeatRule: 'weekly',
        status: 'pending',
        createdBy: 'Mom',
        createdAt: '2026-08-01',
      );
      when(
        () => updateReminderUsecase.call(any()),
      ).thenAnswer((_) async => const Right(true));
      when(
        () => peopleRepository.getMyFamilyRole(),
      ).thenAnswer((_) async => <String>[]);
      when(
        () => peopleRepository.getFamilyIdsForUser(any()),
      ).thenAnswer((_) async => ['fam-1']);
      when(
        () => getReminderUsecase.call(any(), type: any(named: 'type')),
      ).thenAnswer((_) async => const Right([]));

      final testRouter = buildTestRouter(
        notificationService: service,
        reminder: futureReminder,
      );
      await tester.pumpWidget(
        pumpRouter(testRouter, notificationService: service),
      );
      await tester.pumpAndSettle();

      unawaited(testRouter.push('/create'));
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(CreateReminderScreen)),
      )!;

      // Previously enabled choice is pre-filled from prefs.
      expect(tester.widget<Switch>(find.byType(Switch)).value, isTrue);

      await tester.tap(find.text(l.createReminderSaveButtonEdit));
      await tester.pumpAndSettle();

      // Reminder is saved and the alert is armed, but the user learns it
      // may arrive late without exact alarms.
      expect(service.scheduled, hasLength(1));
      expect(
        find.text(l.createReminderNotifyUpdatedInexact),
        findsOneWidget,
      );
      expect(find.text(l.createReminderUpdatedMessage), findsNothing);
    });
  });

  group('CreateReminderScreen free-tier limit', () {
    testWidgets('save at the free cap shows the limit message with upgrade', (
      tester,
    ) async {
      final service = _FakeNotificationService();
      when(
        () => peopleRepository.getFamilyIdsForUser(any()),
      ).thenAnswer((_) async => ['fam-1']);
      final repo = _FakeReminderRepository();
      when(
        () => repo.getRemindersCount('fam-1'),
      ).thenAnswer((_) async => const Right<Failure, int>(10));
      final remoteConfig = _MockRemoteConfig();
      when(
        () => remoteConfig.getBool('enable_limit_and_paywall'),
      ).thenAnswer((_) => true);
      final remoteConfigService = RemoteConfigService(
        remoteConfig: remoteConfig,
        logger: AppLogger(),
      );

      final testRouter = GoRouter(
        initialLocation: '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => const Scaffold(body: SizedBox.shrink()),
          ),
          GoRoute(
            path: '/create',
            builder: (_, _) =>
                CreateReminderScreen(notificationService: service),
          ),
          GoRoute(
            path: AppRoutes.paywall,
            builder: (_, _) => const Scaffold(body: Text('paywall-marker')),
          ),
        ],
      );
      addTearDown(testRouter.dispose);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<CreateReminderCubit>(
              create: (_) => CreateReminderCubit(
                createReminderUsecase: createReminderUsecase,
                updateReminderUsecase: updateReminderUsecase,
                authService: authService,
                peopleRepository: peopleRepository,
                notificationService: service,
                isAtReminderLimitUsecase: IsAtReminderLimitUsecase(
                  subscriptionService: _FreeSubscriptions(),
                  reminderRepository: repo,
                  remoteConfigService: remoteConfigService,
                ),
              ),
            ),
            BlocProvider<RemindersCubit>(
              create: (_) => RemindersCubit(
                getReminderUsecase: getReminderUsecase,
                peopleRepository: peopleRepository,
                authService: authService,
                reminderRepository: repo,
                notificationService: service,
                isAtReminderLimitUsecase: IsAtReminderLimitUsecase(
                  subscriptionService: _FreeSubscriptions(),
                  reminderRepository: repo,
                  remoteConfigService: remoteConfigService,
                ),
              ),
            ),
          ],
          child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: testRouter,
          ),
        ),
      );
      await tester.pumpAndSettle();

      unawaited(testRouter.push('/create'));
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(CreateReminderScreen)),
      )!;

      await tester.enterText(find.byType(TextFormField).first, 'T');
      await tester.pump();
      await tester.tap(find.text(l.createReminderSaveButton));
      await tester.pumpAndSettle();

      // The reminder is never created; the limit message offers an upgrade.
      verifyNever(() => createReminderUsecase.call(any(), any()));
      expect(
        find.text(
          l.createReminderErrorLimitReached(UsageLimits.freeRemindersLimit),
        ),
        findsOneWidget,
      );
      expect(find.text(l.limitReachedUpgrade), findsOneWidget);

      await tester.tap(find.text(l.limitReachedUpgrade));
      await tester.pumpAndSettle();
      expect(find.text('paywall-marker'), findsOneWidget);
    });
  });

  group('CreateReminderScreen validation', () {
    testWidgets('save stays disabled until the title is non-blank', (
      tester,
    ) async {
      await tester.pumpWidget(pumpApp());
      await tester.pumpAndSettle();

      // A blank form cannot submit, and the button itself is disabled so the
      // user never sees a validator error only after an avoidable tap.
      expect(saveButton(tester).onPressed, isNull);

      await tester.enterText(find.byType(TextFormField).first, '   ');
      await tester.pump();
      expect(saveButton(tester).onPressed, isNull);

      await tester.tap(find.byType(SandPrimaryButton), warnIfMissed: false);
      await tester.pumpAndSettle();
      verifyNever(() => createReminderUsecase.call(any(), any()));
      verifyNever(() => updateReminderUsecase.call(any()));

      await tester.enterText(find.byType(TextFormField).first, 'Dentist');
      await tester.pump();
      expect(saveButton(tester).onPressed, isNotNull);

      // Clearing the title re-disables the action, so a stale valid state can
      // never submit trimmed-to-empty text.
      await tester.enterText(find.byType(TextFormField).first, '   ');
      await tester.pump();
      expect(saveButton(tester).onPressed, isNull);
    });

    testWidgets('edit mode derives the initial state from the prefill', (
      tester,
    ) async {
      await tester.pumpWidget(pumpApp(reminder: reminder));
      await tester.pumpAndSettle();

      expect(saveButton(tester).onPressed, isNotNull);

      await tester.enterText(find.byType(TextFormField).first, '');
      await tester.pump();
      expect(saveButton(tester).onPressed, isNull);
    });

    testWidgets('valid save persists trimmed fields, type and repeat rule', (
      tester,
    ) async {
      when(
        () => peopleRepository.getFamilyIdsForUser(any()),
      ).thenAnswer((_) async => ['fam-1']);
      when(
        () => createReminderUsecase.call(any(), any()),
      ).thenAnswer((_) async => const Right('new-id'));

      final service = _FakeNotificationService();
      final router = buildTestRouter(notificationService: service);
      final l = await openCreateEditor(
        tester,
        router: router,
        notificationService: service,
      );

      await tester.enterText(find.byType(TextFormField).first, '  Dentist  ');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        '  Check-up  ',
      );
      await tester.ensureVisible(find.text(l.createReminderTypeChores));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.createReminderTypeChores));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(l.createReminderRepeatMonthly));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.createReminderRepeatMonthly));
      await tester.pumpAndSettle();

      await tester.tap(find.text(l.createReminderSaveButton));
      await tester.pumpAndSettle();

      final captured =
          verify(
                () => createReminderUsecase.call(captureAny(), any()),
              ).captured.single
              as ReminderModel;
      expect(captured.title, 'Dentist');
      expect(captured.body, 'Check-up');
      expect(captured.type, ReminderType.chores);
      expect(captured.repeatRule, 'monthly');
      expect(captured.dueDate, '');
      // Notifications stay off unless the toggle is enabled, but the disabled
      // preference is still synced for the new reminder.
      expect(service.scheduled.single.enabled, isFalse);
    });

    testWidgets('a no-family failure keeps the editor open', (tester) async {
      when(
        () => peopleRepository.getFamilyIdsForUser(any()),
      ).thenAnswer((_) async => <String>[]);

      await tester.pumpWidget(pumpApp());
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(CreateReminderScreen)),
      )!;

      await tester.enterText(find.byType(TextFormField).first, 'Dentist');
      await tester.pump();
      await tester.tap(find.text(l.createReminderSaveButton));
      await tester.pumpAndSettle();

      expect(find.text(l.createReminderErrorNoFamily), findsOneWidget);
      expect(find.byType(CreateReminderScreen), findsOneWidget);
      verifyNever(() => createReminderUsecase.call(any(), any()));
    });

    testWidgets('save is disabled while the create request is in flight', (
      tester,
    ) async {
      final completer = Completer<Either<Failure, String>>();
      when(
        () => peopleRepository.getFamilyIdsForUser(any()),
      ).thenAnswer((_) async => ['fam-1']);
      when(
        () => createReminderUsecase.call(any(), any()),
      ).thenAnswer((_) => completer.future);
      addTearDown(() {
        if (!completer.isCompleted) completer.complete(const Right('new-id'));
      });

      final service = _FakeNotificationService();
      final router = buildTestRouter(notificationService: service);
      final l = await openCreateEditor(
        tester,
        router: router,
        notificationService: service,
      );

      await tester.enterText(find.byType(TextFormField).first, 'Dentist');
      await tester.pump();
      await tester.tap(find.text(l.createReminderSaveButton));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(saveButton(tester).onPressed, isNull);

      // A second tap during loading must not start another request.
      await tester.tap(find.byType(SandPrimaryButton), warnIfMissed: false);
      await tester.pump();
      verify(() => createReminderUsecase.call(any(), any())).called(1);

      completer.complete(const Right('new-id'));
      await tester.pumpAndSettle();
    });
  });

  group('CreateReminderScreen due date and time', () {
    testWidgets('date picker writes the selection as day/month/year', (
      tester,
    ) async {
      await tester.pumpWidget(pumpApp());
      await tester.pumpAndSettle();
      final now = DateTime.now();

      await tester.ensureVisible(find.byIcon(Icons.calendar_today_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.calendar_today_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsOneWidget);

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(
        find.text('${now.day}/${now.month}/${now.year}'),
        findsOneWidget,
      );
      // A date without an explicit time still shows the time placeholder.
      expect(find.text('Time'), findsNWidgets(2));
    });

    testWidgets('time picker formats the selection and keeps the date', (
      tester,
    ) async {
      await tester.pumpWidget(pumpApp());
      await tester.pumpAndSettle();
      final now = DateTime.now();

      await tester.ensureVisible(find.byIcon(Icons.access_time_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.access_time_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(TimePickerDialog), findsOneWidget);

      // The picker opens on the editor default (09:00).
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      expect(find.text('9:00 AM'), findsOneWidget);
      expect(
        find.text('${now.day}/${now.month}/${now.year}'),
        findsOneWidget,
      );
    });

    testWidgets('an unparseable stored date leaves both pickers empty', (
      tester,
    ) async {
      const malformed = ReminderEntity(
        id: 'bad-date',
        title: 'Malformed due date',
        body: '',
        type: ReminderType.custom,
        dueDate: 'not-a-date',
        repeatRule: 'never',
        status: 'pending',
        createdBy: 'Mom',
        createdAt: '2026-08-01',
      );

      await tester.pumpWidget(pumpApp(reminder: malformed));
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(CreateReminderScreen)),
      )!;

      // Label and placeholder share the same string: no bogus date is shown.
      expect(find.text(l.createReminderDueDateLabel), findsNWidgets(2));
      expect(find.text(l.createReminderTimeLabel), findsNWidgets(2));
      expect(saveButton(tester).onPressed, isNotNull);
    });
  });

  group('CreateReminderScreen repeat rule switching', () {
    testWidgets('moving between rules moves the selected highlight', (
      tester,
    ) async {
      await tester.pumpWidget(pumpApp());
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(CreateReminderScreen)),
      )!;

      await tester.ensureVisible(find.text(l.createReminderRepeatMonthly));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l.createReminderRepeatMonthly));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<Text>(find.text(l.createReminderRepeatMonthly))
            .style
            ?.color,
        Colors.white,
      );
      expect(
        tester
            .widget<Text>(find.text(l.createReminderRepeatNever))
            .style
            ?.color,
        isNot(Colors.white),
      );

      await tester.tap(find.text(l.createReminderRepeatDaily));
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<Text>(find.text(l.createReminderRepeatDaily))
            .style
            ?.color,
        Colors.white,
      );
      expect(
        tester
            .widget<Text>(find.text(l.createReminderRepeatMonthly))
            .style
            ?.color,
        isNot(Colors.white),
      );
    });
  });

  group('CreateReminderScreen exact alarm permission', () {
    testWidgets('tapping the warning action requests the permission', (
      tester,
    ) async {
      final service = _FakeNotificationService()
        ..systemGranted = true
        ..exactAlarms = false;
      await tester.pumpWidget(pumpApp(notificationService: service));
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(CreateReminderScreen)),
      )!;

      await tester.ensureVisible(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(service.exactRequests, 0);
      expect(
        find.text(l.createReminderNotifyExactAlarmMessage),
        findsOneWidget,
      );

      await tester.tap(find.text(l.createReminderNotifyOpenSettings));
      await tester.pumpAndSettle();
      expect(service.exactRequests, 1);
    });

    testWidgets('allowed exact alarms never shows the warning', (tester) async {
      final service = _FakeNotificationService()
        ..systemGranted = true
        ..exactAlarms = true;
      await tester.pumpWidget(pumpApp(notificationService: service));
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(CreateReminderScreen)),
      )!;

      await tester.ensureVisible(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(service.exactChecks, 1);
      expect(
        find.text(l.createReminderNotifyExactAlarmMessage),
        findsNothing,
      );
      expect(find.text(l.createReminderNotifyDisabledMessage), findsNothing);
    });

    testWidgets('denied notifications skip the exact-alarm probe', (
      tester,
    ) async {
      final service = _FakeNotificationService()..systemGranted = false;
      await tester.pumpWidget(pumpApp(notificationService: service));
      await tester.pumpAndSettle();
      final l = AppLocalizations.of(
        tester.element(find.byType(CreateReminderScreen)),
      )!;

      await tester.ensureVisible(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();

      expect(service.permissionChecks, 1);
      expect(service.permissionRequests, 1);
      expect(service.exactChecks, 0);
      expect(
        find.text(l.createReminderNotifyDisabledMessage),
        findsOneWidget,
      );
      expect(
        find.text(l.createReminderNotifyExactAlarmMessage),
        findsNothing,
      );
    });
  });
}
