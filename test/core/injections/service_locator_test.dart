import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_mira/core/injections/service_locator.dart';
import 'package:house_mira_account/presentation/cubit/account_cubit.dart';
import 'package:house_mira_core/analytics/analytics_service.dart';
import 'package:house_mira_core/auth/auth_service.dart';
import 'package:house_mira_core/config/remote_config_service.dart';
import 'package:house_mira_core/functions/edget_functions.dart';
import 'package:house_mira_core/local_storage/local_storage_datasource.dart';
import 'package:house_mira_core/notifications/notification_sender.dart';
import 'package:house_mira_core/observability/app_logger.dart';
import 'package:house_mira_core/observability/crash_reporter.dart';
import 'package:house_mira_core/observability/performance_tracer.dart';
import 'package:house_mira_core/subscriptions/subscription_service.dart';
import 'package:house_mira_home/domain/usecase/get_home_data_usecase.dart';
import 'package:house_mira_home/domain/usecase/has_reminders_usecase.dart';
import 'package:house_mira_home/presentation/cubit/home_cubit.dart';
import 'package:house_mira_notes/application/is_at_note_limit_usecase.dart';
import 'package:house_mira_notes/domain/repository/notes_repository.dart';
import 'package:house_mira_notes/domain/usecase/create_note_usecase.dart';
import 'package:house_mira_notes/domain/usecase/delete_note_usecase.dart';
import 'package:house_mira_notes/domain/usecase/get_notes_usecase.dart';
import 'package:house_mira_notes/domain/usecase/update_note_usecase.dart';
import 'package:house_mira_notes/presentation/cubit/notes_cubit.dart';
import 'package:house_mira_onboarding/data/datasource/onboarding_local_datasource.dart';
import 'package:house_mira_paywall/domain/repository/paywall_repository.dart';
import 'package:house_mira_paywall/domain/usecase/get_paywall_data_usecase.dart';
import 'package:house_mira_paywall/domain/usecase/restore_purchases_usecase.dart';
import 'package:house_mira_paywall/domain/usecase/start_trial_usecase.dart';
import 'package:house_mira_people/domain/repository/people_repository.dart';
import 'package:house_mira_people/domain/usecase/create_family_usecase.dart';
import 'package:house_mira_people/domain/usecase/delete_family_usecase.dart';
import 'package:house_mira_people/domain/usecase/get_my_family_id_usecase.dart';
import 'package:house_mira_people/domain/usecase/get_people_usecase.dart';
import 'package:house_mira_people/domain/usecase/join_family_usecase.dart';
import 'package:house_mira_people/domain/usecase/remove_member_usecase.dart';
import 'package:house_mira_people/domain/usecase/update_family_name_usecase.dart';
import 'package:house_mira_people/presentation/cubit/people_cubit.dart';
import 'package:house_mira_reminders/application/is_at_reminder_limit_usecase.dart';
import 'package:house_mira_reminders/application/reminder_notification_service.dart';
import 'package:house_mira_reminders/domain/repository/reminder_repository.dart';
import 'package:house_mira_reminders/domain/usecase/create_reminder_usecase.dart';
import 'package:house_mira_reminders/domain/usecase/get_reminder_usecase.dart';
import 'package:house_mira_reminders/domain/usecase/update_reminder_usecase.dart';
import 'package:house_mira_reminders/presentation/cubit/reminders_cubit.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../mock_firebase.dart';

class _MockCrashReporter extends Mock implements CrashReporter {}

/// RevenueCat is reached through [SubscriptionService], so a mock of the
/// service keeps the SDK out of the graph.
class _MockSubscriptionService extends Mock implements SubscriptionService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockCrashReporter crashReporter;
  late _MockSubscriptionService subscriptionService;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    setupFirebaseMock();
    await Firebase.initializeApp();
    // ServiceLocator resolves Supabase.instance.client for AuthService and
    // the feature repositories, so the client must exist before init.
    await Supabase.initialize(
      url: 'https://mock.supabase.co',
      publishableKey: 'mock-anon-key',
    );
  });

  setUp(() async {
    await slInstance.reset();
    crashReporter = _MockCrashReporter();
    subscriptionService = _MockSubscriptionService();
    await ServiceLocator().init(
      crashReporter: crashReporter,
      tracer: NoOpPerformanceTracer(),
      subscriptionService: subscriptionService,
    );
  });

  tearDown(() async {
    await slInstance.reset();
  });

  group('ServiceLocator.init', () {
    test('uses the injected Crashlytics and RevenueCat mocks', () {
      expect(
        slInstance<CrashReporter>(instanceName: 'crashReporter'),
        same(crashReporter),
      );
      expect(
        slInstance<SubscriptionService>(instanceName: 'subscriptionService'),
        same(subscriptionService),
      );
    });

    test('resolves every registered singleton without throwing', () {
      final resolvers = <String, Object? Function()>{
        'crashReporter': () =>
            slInstance<CrashReporter>(instanceName: 'crashReporter'),
        'appLogger': () => slInstance<AppLogger>(instanceName: 'appLogger'),
        'performanceTracer': () =>
            slInstance<PerformanceTracer>(instanceName: 'performanceTracer'),
        'analyticsService': () =>
            slInstance<AnalyticsService>(instanceName: 'analyticsService'),
        'authService': () =>
            slInstance<AuthService>(instanceName: 'authService'),
        'edgetFunctions': () =>
            slInstance<EdgetFunctions>(instanceName: 'edgetFunctions'),
        'onboardingLocalDatasource': () =>
            slInstance<OnboardingLocalDatasource>(
              instanceName: 'onboardingLocalDatasource',
            ),
        'localStorageDatasource': () => slInstance<LocalStorageDatasource>(
          instanceName: 'localStorageDatasource',
        ),
        'subscriptionService': () => slInstance<SubscriptionService>(
          instanceName: 'subscriptionService',
        ),
        'remoteConfigService': () => slInstance<RemoteConfigService>(
          instanceName: 'remoteConfigService',
        ),
        'peopleRepositoryImpl': () => slInstance<PeopleRepository>(
          instanceName: 'peopleRepositoryImpl',
        ),
        'getPeopleUsecase': () =>
            slInstance<GetPeopleUsecase>(instanceName: 'getPeopleUsecase'),
        'getMyFamilyIdUsecase': () => slInstance<GetMyFamilyIdUsecase>(
          instanceName: 'getMyFamilyIdUsecase',
        ),
        'createFamilyUsecase': () => slInstance<CreateFamilyUsecase>(
          instanceName: 'createFamilyUsecase',
        ),
        'joinFamilyUsecase': () =>
            slInstance<JoinFamilyUsecase>(instanceName: 'joinFamilyUsecase'),
        'updateFamilyNameUsecase': () => slInstance<UpdateFamilyNameUsecase>(
          instanceName: 'updateFamilyNameUsecase',
        ),
        'removeMemberUsecase': () => slInstance<RemoveMemberUsecase>(
          instanceName: 'removeMemberUsecase',
        ),
        'deleteFamilyUsecase': () => slInstance<DeleteFamilyUsecase>(
          instanceName: 'deleteFamilyUsecase',
        ),
        'notesRepositoryImpl': () =>
            slInstance<NotesRepository>(instanceName: 'notesRepositoryImpl'),
        'getNotesUsecase': () =>
            slInstance<GetNotesUsecase>(instanceName: 'getNotesUsecase'),
        'createNoteUsecase': () =>
            slInstance<CreateNoteUsecase>(instanceName: 'createNoteUsecase'),
        'updateNoteUsecase': () =>
            slInstance<UpdateNoteUsecase>(instanceName: 'updateNoteUsecase'),
        'deleteNoteUsecase': () =>
            slInstance<DeleteNoteUsecase>(instanceName: 'deleteNoteUsecase'),
        'isAtNoteLimitUsecase': () => slInstance<IsAtNoteLimitUsecase>(
          instanceName: 'isAtNoteLimitUsecase',
        ),
        'reminderNotificationService': () =>
            slInstance<IReminderNotificationService>(
              instanceName: 'reminderNotificationService',
            ),
        'reminderRepositoryImpl': () => slInstance<ReminderRepository>(
          instanceName: 'reminderRepositoryImpl',
        ),
        'getReminderUsecase': () => slInstance<GetReminderUsecase>(
          instanceName: 'getReminderUsecase',
        ),
        'createReminderUsecase': () => slInstance<CreateReminderUsecase>(
          instanceName: 'createReminderUsecase',
        ),
        'updateReminderUsecase': () => slInstance<UpdateReminderUsecase>(
          instanceName: 'updateReminderUsecase',
        ),
        'isAtReminderLimitUsecase': () => slInstance<IsAtReminderLimitUsecase>(
          instanceName: 'isAtReminderLimitUsecase',
        ),
        'getHomeDataUsecase': () => slInstance<GetHomeDataUsecase>(
          instanceName: 'getHomeDataUsecase',
        ),
        'hasRemindersUsecase': () => slInstance<HasRemindersUsecase>(
          instanceName: 'hasRemindersUsecase',
        ),
        'paywallRepositoryImpl': () => slInstance<PaywallRepository>(
          instanceName: 'paywallRepositoryImpl',
        ),
        'getPaywallDataUsecase': () => slInstance<GetPaywallDataUsecase>(
          instanceName: 'getPaywallDataUsecase',
        ),
        'startTrialUsecase': () =>
            slInstance<StartTrialUsecase>(instanceName: 'startTrialUsecase'),
        'restorePurchasesUsecase': () => slInstance<RestorePurchasesUsecase>(
          instanceName: 'restorePurchasesUsecase',
        ),
      };

      for (final entry in resolvers.entries) {
        expect(
          entry.value,
          returnsNormally,
          reason: '${entry.key} should resolve from the graph',
        );
        expect(entry.value(), isNotNull, reason: entry.key);
      }
    });

    test('resolves every cubit factory registered by name', () async {
      final homeCubit = slInstance<HomeCubit>(instanceName: 'homeCubit');
      final peopleCubit = slInstance<PeopleCubit>(instanceName: 'peopleCubit');
      final remindersCubit = slInstance<RemindersCubit>(
        instanceName: 'remindersCubit',
      );
      final notesCubit = slInstance<NotesCubit>(instanceName: 'notesCubit');
      final accountCubit = slInstance<AccountCubit>(
        instanceName: 'accountCubit',
      );

      addTearDown(homeCubit.close);
      addTearDown(peopleCubit.close);
      addTearDown(remindersCubit.close);
      addTearDown(notesCubit.close);
      addTearDown(accountCubit.close);

      expect(
        slInstance.isRegistered<HomeCubit>(instanceName: 'homeCubit'),
        isTrue,
      );
      expect(
        slInstance.isRegistered<PeopleCubit>(instanceName: 'peopleCubit'),
        isTrue,
      );
      expect(
        slInstance.isRegistered<RemindersCubit>(
          instanceName: 'remindersCubit',
        ),
        isTrue,
      );
      expect(
        slInstance.isRegistered<NotesCubit>(instanceName: 'notesCubit'),
        isTrue,
      );
      expect(
        slInstance.isRegistered<AccountCubit>(instanceName: 'accountCubit'),
        isTrue,
      );
    });

    test('shares one notification service across both registered types', () {
      final notificationService = slInstance<IReminderNotificationService>(
        instanceName: 'reminderNotificationService',
      );
      final sender = slInstance<NotificationSender>(
        instanceName: 'reminderNotificationService',
      );

      expect(sender, same(notificationService));
    });
  });
}
