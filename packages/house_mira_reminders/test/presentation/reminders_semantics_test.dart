import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_mira_core/auth/auth_service.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/subscriptions/subscription_service.dart';
import 'package:house_mira_people/domain/repository/people_repository.dart';
import 'package:house_mira_reminders/application/is_at_reminder_limit_usecase.dart';
import 'package:house_mira_reminders/application/reminder_notification_service.dart';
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
import 'package:house_mira_reminders/presentation/widgets/reminders_calendar_widget.dart';
import 'package:house_mira_reminders/presentation/widgets/reminders_header_widget.dart';
import 'package:house_mira_reminders/presentation/widgets/reminders_loaded_widget.dart';
import 'package:mocktail/mocktail.dart';

/// Pins the semantics identifiers the device e2e suite locates by
/// (`e2e/tests/reminders.e2e.ts`). Renaming or dropping one fails there on a
/// real emulator with a much slower feedback loop, so it is pinned here first.
class _MockAuthService extends Mock implements AuthService {}

class _MockPeopleRepository extends Mock implements PeopleRepository {}

class _MockReminderRepository extends Mock implements ReminderRepository {}

class _MockCreateReminderUsecase extends Mock
    implements CreateReminderUsecase {}

class _MockUpdateReminderUsecase extends Mock
    implements UpdateReminderUsecase {}

class _MockGetReminderUsecase extends Mock implements GetReminderUsecase {}

/// Paid by default: these tests are about locators, not the paywall.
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
  Widget pumpApp(Widget child) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );
  }

  RemindersCubit buildRemindersCubit() {
    final repository = _MockReminderRepository();
    return RemindersCubit(
      getReminderUsecase: _MockGetReminderUsecase(),
      peopleRepository: _MockPeopleRepository(),
      authService: _MockAuthService(),
      reminderRepository: repository,
      notificationService: _NoopNotificationService(),
      isAtReminderLimitUsecase: IsAtReminderLimitUsecase(
        subscriptionService: _PaidSubscriptions(),
        reminderRepository: repository,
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

  testWidgets('header exposes add, view toggle and filter identifiers', (
    tester,
  ) async {
    await withSemantics(tester, () async {
      await tester.pumpWidget(
        pumpApp(
          const RemindersHeaderWidget(
            title: 'Reminders',
            onAddPressed: _noop,
            onCalendarPressed: _noop,
            onFilterPressed: _noop,
          ),
        ),
      );

      for (final identifier in [
        'reminders-add-button',
        'reminders-view-toggle',
        'reminders-filter-button',
      ]) {
        expect(
          find.bySemanticsIdentifier(identifier),
          findsOneWidget,
          reason: identifier,
        );
      }
    });
  });

  testWidgets('calendar view exposes its identifier', (tester) async {
    await withSemantics(tester, () async {
      await tester.pumpWidget(
        pumpApp(const RemindersCalendarWidget(reminders: [])),
      );

      expect(find.bySemanticsIdentifier('reminders-calendar'), findsOneWidget);
    });
  });

  testWidgets('editor exposes fields, pickers, repeat options and save', (
    tester,
  ) async {
    await withSemantics(tester, () async {
      final notifications = _NoopNotificationService();
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: BlocProvider<CreateReminderCubit>(
            create: (_) => CreateReminderCubit(
              createReminderUsecase: _MockCreateReminderUsecase(),
              updateReminderUsecase: _MockUpdateReminderUsecase(),
              authService: _MockAuthService(),
              peopleRepository: _MockPeopleRepository(),
              notificationService: notifications,
              isAtReminderLimitUsecase: IsAtReminderLimitUsecase(
                subscriptionService: _PaidSubscriptions(),
                reminderRepository: _MockReminderRepository(),
              ),
            ),
            child: const CreateReminderScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final identifier in [
        'reminder-editor-title',
        'reminder-editor-body',
        'reminder-editor-date',
        'reminder-editor-time',
        'reminder-editor-repeat-never',
        'reminder-editor-repeat-daily',
        'reminder-editor-repeat-weekly',
        'reminder-editor-repeat-monthly',
        'reminder-editor-repeat-yearly',
        'reminder-editor-save',
      ]) {
        expect(
          find.bySemanticsIdentifier(identifier),
          findsOneWidget,
          reason: identifier,
        );
      }
    });
  });

  testWidgets('card menu and delete dialog expose identifiers', (tester) async {
    await withSemantics(tester, () async {
      final cubit = buildRemindersCubit();
      addTearDown(cubit.close);
      const reminder = ReminderEntity(
        id: '1',
        title: 'Water the plants',
        body: '',
        type: ReminderType.chores,
        dueDate: '',
        repeatRule: 'never',
        status: 'pending',
        createdBy: 'Mom',
        createdAt: '',
      );

      await tester.pumpWidget(
        pumpApp(
          BlocProvider<RemindersCubit>.value(
            value: cubit,
            child: const CustomScrollView(
              slivers: [
                RemindersLoadedWidget(reminders: [reminder]),
              ],
            ),
          ),
        ),
      );

      expect(find.bySemanticsIdentifier('reminder-card-1'), findsOneWidget);

      await tester.tap(find.bySemanticsIdentifier('reminder-card-1'));
      await tester.pumpAndSettle();
      expect(find.bySemanticsIdentifier('reminder-menu-edit'), findsOneWidget);
      expect(
        find.bySemanticsIdentifier('reminder-menu-remove'),
        findsOneWidget,
      );

      await tester.tap(find.bySemanticsIdentifier('reminder-menu-remove'));
      await tester.pumpAndSettle();
      expect(
        find.bySemanticsIdentifier('reminder-delete-cancel'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsIdentifier('reminder-delete-confirm'),
        findsOneWidget,
      );
    });
  });
}

void _noop() {}
