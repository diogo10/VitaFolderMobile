import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_mira_core/auth/apple_sign_in_handler.dart';
import 'package:house_mira_core/auth/auth_service.dart';
import 'package:house_mira_core/auth/google_sign_in_handler.dart';
import 'package:house_mira_core/functions/edget_functions.dart';
import 'package:house_mira_core/widgets/sand/sand_primary_button.dart';
import 'package:house_mira_people/presentation/cubit/invite_people_cubit.dart';
import 'package:house_mira_people/presentation/views/invite_people_screen.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MockGoogleSignInHandler extends Mock implements IGoogleSignInHandler {}

class _MockAppleSignInHandler extends Mock implements IAppleSignInHandler {}

class _MockAuthService extends Mock implements AuthService {}

/// Counts `resend-email-v1` invocations instead of hitting Supabase.
class _RecordingEdgetFunctions extends EdgetFunctions {
  _RecordingEdgetFunctions() : super();

  int sendEmailCalls = 0;
  bool succeed = false;

  @override
  Future<bool> sendEmail({
    required String to,
    required String locale,
    String? inviterName,
    String? familyName,
    String? inviteCode,
    String? familyCode,
  }) async {
    sendEmailCalls++;
    return succeed;
  }
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await Supabase.initialize(
      url: 'http://localhost:54321',
      publishableKey: 'fake-publishable-key-for-tests',
    );
  });

  Widget pumpScreen({String? familyName, String? inviteCode}) {
    return MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: BlocProvider<InvitePeopleCubit>(
          create: (_) => InvitePeopleCubit(edgetFunctions: EdgetFunctions()),
          child: Provider<AuthService>(
            create: (_) => AuthService(
              supabaseClient: Supabase.instance.client,
              googleSignInHandler: _MockGoogleSignInHandler(),
              appleSignInHandler: _MockAppleSignInHandler(),
            ),
            child: InvitePeopleScreen(
              familyName: familyName,
              inviteCode: inviteCode,
            ),
          ),
        ),
      ),
    );
  }

  group('InvitePeopleScreen', () {
    testWidgets('builds without crashing when familyName is null', (
      tester,
    ) async {
      await tester.pumpWidget(pumpScreen());
      await tester.pump();

      expect(find.byType(InvitePeopleScreen), findsOneWidget);
      expect(find.byType(SandPrimaryButton), findsOneWidget);
    });

    testWidgets('shows family name in the description when provided', (
      tester,
    ) async {
      await tester.pumpWidget(pumpScreen(familyName: 'Smith Family'));
      await tester.pump();

      expect(find.textContaining('Smith Family'), findsOneWidget);
    });

    testWidgets('shows hero title, email field and send button', (
      tester,
    ) async {
      await tester.pumpWidget(pumpScreen(familyName: 'Smith Family'));
      await tester.pump();

      final l = await AppLocalizations.delegate.load(const Locale('en'));
      expect(find.text(l.invitePeopleHeroTitle), findsOneWidget);
      expect(find.text(l.invitePeopleSend), findsOneWidget);
      expect(find.byType(TextFormField), findsOneWidget);
    });
  });

  group('InvitePeopleScreen client-side validation', () {
    late _MockAuthService authService;
    late _RecordingEdgetFunctions edgetFunctions;
    late InvitePeopleCubit cubit;

    setUp(() {
      authService = _MockAuthService();
      when(() => authService.isLoggedIn()).thenReturn(true);
      when(() => authService.currentUser).thenReturn(null);
      when(() => authService.getProfileName()).thenAnswer((_) async => null);

      edgetFunctions = _RecordingEdgetFunctions();
      cubit = InvitePeopleCubit(edgetFunctions: edgetFunctions);
    });

    tearDown(() async {
      await cubit.close();
    });

    Future<AppLocalizations> pumpValidationScreen(WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: BlocProvider<InvitePeopleCubit>.value(
              value: cubit,
              child: Provider<AuthService>.value(
                value: authService,
                child: const InvitePeopleScreen(),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      return AppLocalizations.of(
        tester.element(find.byType(InvitePeopleScreen)),
      )!;
    }

    SandPrimaryButton sendButton(WidgetTester tester) =>
        tester.widget<SandPrimaryButton>(find.byType(SandPrimaryButton));

    testWidgets('keeps send disabled for an empty email and never sends', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      try {
        await pumpValidationScreen(tester);

        expect(
          find.bySemanticsIdentifier('invite-email-field'),
          findsOneWidget,
        );
        expect(
          find.bySemanticsIdentifier('invite-send-button'),
          findsOneWidget,
        );
        expect(sendButton(tester).onPressed, isNull);

        await tester.tap(find.byType(SandPrimaryButton));
        await tester.pump();

        expect(edgetFunctions.sendEmailCalls, 0);
        expect(find.bySemanticsIdentifier('invite-error'), findsNothing);
      } finally {
        handle.dispose();
      }
    });

    testWidgets('surfaces a required error after the email is cleared', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      try {
        final l = await pumpValidationScreen(tester);
        final field = find.byType(TextFormField);

        await tester.enterText(field, 'family@example.com');
        await tester.pump();
        await tester.enterText(field, '');
        await tester.pump();

        expect(find.bySemanticsIdentifier('invite-error'), findsOneWidget);
        expect(find.text(l.signUpEmailRequired), findsOneWidget);
        expect(sendButton(tester).onPressed, isNull);

        await tester.tap(find.byType(SandPrimaryButton));
        await tester.pump();

        expect(edgetFunctions.sendEmailCalls, 0);
      } finally {
        handle.dispose();
      }
    });

    testWidgets('rejects a malformed email inline and never sends', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      try {
        final l = await pumpValidationScreen(tester);

        await tester.enterText(find.byType(TextFormField), 'not-an-email');
        await tester.pump();

        expect(find.bySemanticsIdentifier('invite-error'), findsOneWidget);
        expect(find.text(l.signUpEmailInvalid), findsOneWidget);
        expect(sendButton(tester).onPressed, isNull);

        await tester.tap(find.byType(SandPrimaryButton));
        await tester.pump();

        expect(edgetFunctions.sendEmailCalls, 0);
      } finally {
        handle.dispose();
      }
    });

    testWidgets('enables send for a valid email', (tester) async {
      await pumpValidationScreen(tester);

      await tester.enterText(find.byType(TextFormField), 'family@example.com');
      await tester.pump();

      expect(sendButton(tester).onPressed, isNotNull);
      expect(edgetFunctions.sendEmailCalls, 0);
    });

    testWidgets('invokes the invite function once for a valid email', (
      tester,
    ) async {
      await pumpValidationScreen(tester);

      await tester.enterText(find.byType(TextFormField), 'family@example.com');
      await tester.pump();
      await tester.tap(find.byType(SandPrimaryButton));
      await tester.pumpAndSettle();

      expect(edgetFunctions.sendEmailCalls, 1);
    });
  });
}
