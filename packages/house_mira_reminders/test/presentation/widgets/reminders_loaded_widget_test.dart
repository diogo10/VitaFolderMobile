import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_mira_core/auth/auth_service.dart';
import 'package:house_mira_core/subscriptions/subscription_service.dart';
import 'package:house_mira_people/domain/repository/people_repository.dart';
import 'package:house_mira_reminders/application/is_at_reminder_limit_usecase.dart';
import 'package:house_mira_reminders/application/reminder_notification_service.dart';
import 'package:house_mira_reminders/domain/entities/reminder_entity.dart';
import 'package:house_mira_reminders/domain/entities/reminder_lead_time.dart';
import 'package:house_mira_reminders/domain/entities/reminder_type.dart';
import 'package:house_mira_reminders/domain/repository/reminder_repository.dart';
import 'package:house_mira_reminders/domain/usecase/get_reminder_usecase.dart';
import 'package:house_mira_reminders/presentation/cubit/reminders_cubit.dart';
import 'package:house_mira_reminders/presentation/widgets/reminder_widget.dart';
import 'package:house_mira_reminders/presentation/widgets/reminders_loaded_widget.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:mocktail/mocktail.dart';

class _FakePeopleRepository extends Mock implements PeopleRepository {}

class _FakeAuthService extends Mock implements AuthService {}

class _FakeGetReminderUsecase extends Mock implements GetReminderUsecase {}

class _FakeReminderRepository extends Mock implements ReminderRepository {}

/// Paid by default so existing tests exercise the uncapped path.
class _PaidSubscriptions extends SubscriptionService {
  @override
  Future<bool> isPro({String? userId}) async => true;
}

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

void main() {
  late RemindersCubit cubit;

  late _FakeGetReminderUsecase getReminderUsecase;
  late _FakeReminderRepository reminderRepository;

  late _PaidSubscriptions paidSubscriptions;

  setUp(() {
    getReminderUsecase = _FakeGetReminderUsecase();
    reminderRepository = _FakeReminderRepository();
    paidSubscriptions = _PaidSubscriptions();
    cubit = RemindersCubit(
      getReminderUsecase: getReminderUsecase,
      peopleRepository: _FakePeopleRepository(),
      authService: _FakeAuthService(),
      reminderRepository: reminderRepository,
      notificationService: _NoopNotificationService(),
      isAtReminderLimitUsecase: IsAtReminderLimitUsecase(
        subscriptionService: paidSubscriptions,
        reminderRepository: reminderRepository,
      ),
    );
  });

  tearDown(() async {
    await cubit.close();
  });

  Widget pumpApp(List<ReminderEntity> reminders) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: BlocProvider.value(
          value: cubit,
          child: CustomScrollView(
            slivers: [RemindersLoadedWidget(reminders: reminders)],
          ),
        ),
      ),
    );
  }

  String fmt(DateTime d) {
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    return '$day/$month/${d.year}';
  }

  ReminderEntity makeReminder(String id, String dueDate) => ReminderEntity(
    title: 'Reminder $id',
    body: '',
    id: id,
    type: ReminderType.appointment,
    dueDate: dueDate,
    repeatRule: 'never',
    status: 'pending',
    createdBy: 'Mom',
    createdAt: '',
  );

  group('RemindersLoadedWidget', () {
    testWidgets('groups reminders under Today and Tomorrow headers', (
      tester,
    ) async {
      final now = DateTime.now();
      final today = fmt(now);
      final tomorrow = fmt(now.add(const Duration(days: 1)));

      await tester.pumpWidget(
        pumpApp([makeReminder('1', today), makeReminder('2', tomorrow)]),
      );
      final l = AppLocalizations.of(
        tester.element(find.byType(RemindersLoadedWidget)),
      )!;

      expect(
        find.text('${l.remindersLoadedSectionToday} · ${_monthDay(now)}'),
        findsOneWidget,
      );
      expect(
        find.text(
          '${l.remindersLoadedSectionTomorrow} · '
          '${_monthDay(now.add(const Duration(days: 1)))}',
        ),
        findsOneWidget,
      );
      expect(find.text('Reminder 1'), findsOneWidget);
      expect(find.text('Reminder 2'), findsOneWidget);
    });

    testWidgets('groups later reminders under weekday header', (tester) async {
      final later = now().add(const Duration(days: 3));
      await tester.pumpWidget(pumpApp([makeReminder('1', fmt(later))]));

      final weekday = const [
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
        'Sunday',
      ][later.weekday - 1];
      // The weekday label carries the date once (not duplicated).
      expect(
        find.text('$weekday · ${_monthDay(later)}'),
        findsOneWidget,
      );
      expect(find.text('Reminder 1'), findsOneWidget);
    });

    testWidgets('shows dateless reminders under No date header on top', (
      tester,
    ) async {
      final nowDt = DateTime.now();
      final today = fmt(nowDt);

      await tester.pumpWidget(
        pumpApp([makeReminder('1', today), makeReminder('2', '')]),
      );
      final l = AppLocalizations.of(
        tester.element(find.byType(RemindersLoadedWidget)),
      )!;

      // Header + trailing No-date chip share the same label.
      expect(find.text(l.remindersLoadedSectionNoDate), findsNWidgets(2));
      expect(find.text('Reminder 2'), findsOneWidget);
      expect(find.text('Reminder 1'), findsOneWidget);

      // No-date section renders before Today section: dateless
      // reminder sits above the dated one.
      final datelessOffset = tester.getTopLeft(find.text('Reminder 2'));
      final datedOffset = tester.getTopLeft(find.text('Reminder 1'));
      expect(datelessOffset.dy, lessThan(datedOffset.dy));
      expect(
        find.text('${l.remindersLoadedSectionToday} · ${_monthDay(nowDt)}'),
        findsOneWidget,
      );
    });

    testWidgets('shows only dateless reminder with No date chip', (
      tester,
    ) async {
      await tester.pumpWidget(pumpApp([makeReminder('1', '')]));
      final l = AppLocalizations.of(
        tester.element(find.byType(RemindersLoadedWidget)),
      )!;

      expect(find.text('Reminder 1'), findsOneWidget);
      // Trailing chip + header both show the No date label.
      expect(find.text(l.remindersLoadedSectionNoDate), findsNWidgets(2));
    });

    testWidgets('parses display format with time into Today group', (
      tester,
    ) async {
      final nowDt = DateTime.now();
      final day = nowDt.day.toString().padLeft(2, '0');
      final month = nowDt.month.toString().padLeft(2, '0');
      final withTime = '$day/$month/${nowDt.year} 09:30';

      await tester.pumpWidget(pumpApp([makeReminder('1', withTime)]));
      final l = AppLocalizations.of(
        tester.element(find.byType(RemindersLoadedWidget)),
      )!;

      expect(
        find.text('${l.remindersLoadedSectionToday} · ${_monthDay(nowDt)}'),
        findsOneWidget,
      );
      expect(find.text('Reminder 1'), findsOneWidget);
    });

    testWidgets('renders only the end note when there are no reminders', (
      tester,
    ) async {
      await tester.pumpWidget(pumpApp(const []));
      final l = AppLocalizations.of(
        tester.element(find.byType(RemindersLoadedWidget)),
      )!;

      expect(find.byType(ReminderWidget), findsNothing);
      expect(find.text(l.remindersAllCaughtUp), findsOneWidget);
      expect(find.text(l.remindersLoadedSectionToday), findsNothing);
    });

    testWidgets('renders long content at 320x640 without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final nowDt = DateTime.now();
      const longTitle =
          'A very long reminder title that has to wrap across '
          'several lines on a narrow phone screen';
      const longBody =
          'A long body that also wraps and is clamped to two '
          'lines so the card stays readable at the smallest supported width.';
      final reminders = [
        makeReminder(
          '1',
          fmt(nowDt),
        ).copyWith(title: longTitle, body: longBody),
        makeReminder('2', ''),
        makeReminder(
          '3',
          fmt(nowDt.add(const Duration(days: 3))),
        ).copyWith(repeatRule: 'weekly'),
      ];

      await tester.pumpWidget(pumpApp(reminders));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byType(ReminderWidget), findsWidgets);
      expect(find.text(longTitle), findsOneWidget);

      await tester.drag(find.byType(CustomScrollView), const Offset(0, -500));
      await tester.pump();

      expect(tester.takeException(), isNull);
    });
  });
}

DateTime now() => DateTime.now();

String _monthDay(DateTime d) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[d.month - 1]} ${d.day}';
}
