import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:house_mira_core/auth/apple_sign_in_handler.dart';
import 'package:house_mira_core/auth/auth_service.dart';
import 'package:house_mira_core/auth/google_sign_in_handler.dart';
import 'package:house_mira_core/widgets/sand/google_g_icon.dart';
import 'package:house_mira_core/widgets/sand/sand_primary_button.dart';
import 'package:house_mira_login/presentation/cubit/sign_up_cubit.dart';
import 'package:house_mira_login/presentation/views/sign_up_screen.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _MockSupabaseClient extends Mock implements SupabaseClient {}

class _MockGoogleSignInHandler extends Mock implements IGoogleSignInHandler {}

class _MockAppleSignInHandler extends Mock implements IAppleSignInHandler {}

class _FakeAuthService extends AuthService {
  _FakeAuthService()
    : super(
        supabaseClient: _MockSupabaseClient(),
        googleSignInHandler: _MockGoogleSignInHandler(),
        appleSignInHandler: _MockAppleSignInHandler(),
      );

  String? lastSignUpEmail;
  String? lastSignUpPassword;
  String? lastSignUpName;
  bool shouldSucceed = true;
  int googleSignInCalls = 0;
  User? googleStubUser;
  Exception? googleError;
  int appleSignInCalls = 0;
  User? appleStubUser;
  Exception? appleError;

  @override
  Future<User?> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    lastSignUpEmail = email;
    lastSignUpPassword = password;
    lastSignUpName = name;
    if (!shouldSucceed) {
      throw const AuthException('Sign up failed');
    }
    return User.fromJson({'id': 'u1', 'email': email});
  }

  @override
  Future<User?> signInWithGoogle() async {
    googleSignInCalls++;
    if (googleError != null) throw googleError!;
    return googleStubUser;
  }

  @override
  Future<User?> signInWithApple() async {
    appleSignInCalls++;
    if (appleError != null) throw appleError!;
    return appleStubUser;
  }
}

void main() {
  late _FakeAuthService authService;

  setUp(() {
    authService = _FakeAuthService();
  });

  /// Runs [body] with the iOS platform, where the native Sign in with
  /// Apple button is available.
  ///
  /// The override is reset inside the test body: the test framework fails
  /// a test that leaves a foundation debug variable changed.
  Future<void> onIosPlatform(Future<void> Function() body) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await body();
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  }

  Future<void> pumpSignUp(
    WidgetTester tester, {
    bool showAppleLogin = false,
  }) async {
    final router = GoRouter(
      initialLocation: '/sign-up',
      routes: [
        GoRoute(
          path: '/sign-up',
          builder: (context, state) =>
              SignUpView(showAppleLogin: showAppleLogin),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const Scaffold(body: Text('home-shell')),
        ),
        GoRoute(
          path: '/account',
          builder: (context, state) =>
              const Scaffold(body: Text('account-shell')),
        ),
      ],
    );

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<SignUpCubit>(create: (_) => SignUpCubit(authService)),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pump();
  }

  SandPrimaryButton signUpButton(WidgetTester tester) =>
      tester.widget<SandPrimaryButton>(find.byType(SandPrimaryButton));

  /// Fills every sign-up field. The confirm field defaults to [password];
  /// pass [confirmation] to exercise a mismatch.
  Future<void> fillSignUpForm(
    WidgetTester tester, {
    String name = 'John Doe',
    String email = 'user@example.com',
    String password = 'secret12',
    String? confirmation,
  }) async {
    await tester.enterText(find.byType(TextFormField).at(0), name);
    await tester.enterText(find.byType(TextFormField).at(1), email);
    await tester.enterText(find.byType(TextFormField).at(2), password);
    await tester.enterText(
      find.byType(TextFormField).at(3),
      confirmation ?? password,
    );
    await tester.pump();
  }

  group('SignUpView', () {
    testWidgets('renders header, form and footer content', (tester) async {
      await pumpSignUp(tester);

      expect(find.text('HouseMira'), findsOneWidget);
      expect(
        find.textContaining('Join the circle,', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('start organizing.', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.text(
          'Create your account and invite your family members to start '
          'collaborating today.',
        ),
        findsOneWidget,
      );

      expect(find.byType(GoogleGIcon), findsOneWidget);
      expect(find.text('Sign up with Google'), findsOneWidget);
      expect(find.text('OR EMAIL'), findsOneWidget);

      expect(find.text('Full Name'), findsOneWidget);
      expect(find.text('John Doe'), findsOneWidget);
      expect(find.text('Email address'), findsOneWidget);
      expect(find.text('you@example.com'), findsOneWidget);
      expect(find.text('Password'), findsOneWidget);
      expect(find.text('Create a strong password'), findsOneWidget);
      expect(
        find.text(
          'Must be at least 8 characters long with a mix of letters '
          'and numbers.',
        ),
        findsOneWidget,
      );

      expect(find.text('Create Account'), findsOneWidget);
      expect(
        find.textContaining('Already have an account?', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('Sign In', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('Terms of Service', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('Privacy Policy', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('keeps submit disabled for an empty form and never signs up', (
      tester,
    ) async {
      await pumpSignUp(tester);

      expect(signUpButton(tester).onPressed, isNull);

      await tester.ensureVisible(find.byType(SandPrimaryButton));
      await tester.pump();
      await tester.tap(find.byType(SandPrimaryButton));
      await tester.pump();

      expect(authService.lastSignUpEmail, isNull);
      expect(find.text('home-shell'), findsNothing);
    });

    testWidgets(
      'surfaces required errors for cleared fields and never signs up',
      (
        tester,
      ) async {
        await pumpSignUp(tester);
        final l = AppLocalizations.of(tester.element(find.byType(SignUpView)))!;
        final fields = find.byType(TextFormField);

        for (var i = 0; i < 4; i++) {
          await tester.enterText(fields.at(i), 'x');
          await tester.pump();
          await tester.enterText(fields.at(i), '');
          await tester.pump();
        }

        expect(find.text(l.signUpNameRequired), findsOneWidget);
        expect(find.text(l.signUpEmailRequired), findsOneWidget);
        expect(find.text(l.signUpPasswordRequired), findsOneWidget);
        expect(find.text(l.signUpConfirmPasswordRequired), findsOneWidget);
        expect(signUpButton(tester).onPressed, isNull);

        await tester.ensureVisible(find.byType(SandPrimaryButton));
        await tester.tap(find.byType(SandPrimaryButton));
        await tester.pump();

        expect(authService.lastSignUpEmail, isNull);
      },
    );

    testWidgets('shows the required error after a field is cleared', (
      tester,
    ) async {
      await pumpSignUp(tester);
      final nameField = find.byType(TextFormField).at(0);

      await tester.enterText(nameField, 'John');
      await tester.enterText(nameField, '');
      await tester.pump();

      expect(find.text('Please enter your name'), findsOneWidget);
      expect(signUpButton(tester).onPressed, isNull);
    });

    testWidgets('calls signUp with entered credentials and navigates home', (
      tester,
    ) async {
      await pumpSignUp(tester);

      await fillSignUpForm(tester);
      await tester.ensureVisible(find.byType(SandPrimaryButton));
      await tester.pump();
      await tester.tap(find.byType(SandPrimaryButton));
      await tester.pumpAndSettle();

      expect(authService.lastSignUpName, 'John Doe');
      expect(authService.lastSignUpEmail, 'user@example.com');
      expect(authService.lastSignUpPassword, 'secret12');
      expect(find.text('home-shell'), findsOneWidget);
    });

    testWidgets('shows an inline error when sign up fails', (tester) async {
      authService.shouldSucceed = false;
      await pumpSignUp(tester);
      final l = AppLocalizations.of(tester.element(find.byType(SignUpView)))!;

      await fillSignUpForm(tester);
      await tester.ensureVisible(find.byType(SandPrimaryButton));
      await tester.pump();
      await tester.tap(find.byType(SandPrimaryButton));
      await tester.pumpAndSettle();

      expect(find.text(l.signUpUnexpectedError), findsOneWidget);
      expect(find.text('home-shell'), findsNothing);
    });

    testWidgets('navigates to account when tapping Sign In', (tester) async {
      await pumpSignUp(tester);

      await tester.ensureVisible(
        find.textContaining('Sign In', findRichText: true),
      );
      await tester.pump();
      await tester.tap(find.textContaining('Sign In', findRichText: true));
      await tester.pumpAndSettle();

      expect(find.text('account-shell'), findsOneWidget);
    });

    testWidgets('delegates to Google sign-in from Google button', (
      tester,
    ) async {
      await pumpSignUp(tester);

      await tester.ensureVisible(find.text('Sign up with Google'));
      await tester.pump();
      await tester.tap(find.text('Sign up with Google'));
      await tester.pump();

      expect(authService.googleSignInCalls, 1);
    });

    testWidgets('navigates home after successful Google sign-in', (
      tester,
    ) async {
      authService.googleStubUser = User.fromJson({
        'id': 'u1',
        'email': 'user@example.com',
      });
      await pumpSignUp(tester);

      await tester.ensureVisible(find.text('Sign up with Google'));
      await tester.pump();
      await tester.tap(find.text('Sign up with Google'));
      await tester.pumpAndSettle();

      expect(authService.googleSignInCalls, 1);
      expect(find.text('home-shell'), findsOneWidget);
    });

    testWidgets('shows actionable feedback when Google sign-in fails', (
      tester,
    ) async {
      authService.googleError = const AuthException('Google sign-in failed.');
      await pumpSignUp(tester);
      final l = AppLocalizations.of(tester.element(find.byType(SignUpView)))!;

      await tester.ensureVisible(find.text(l.signUpContinueGoogle));
      await tester.pump();
      await tester.tap(find.text(l.signUpContinueGoogle));
      await tester.pumpAndSettle();

      expect(authService.googleSignInCalls, 1);
      expect(find.text(l.signUpGoogleSignInFailed), findsOneWidget);
      expect(find.text('home-shell'), findsNothing);
    });

    testWidgets('renders the Apple button on Apple platforms', (tester) async {
      await onIosPlatform(() async {
        await pumpSignUp(tester, showAppleLogin: true);

        expect(find.text('Sign up with Apple'), findsOneWidget);
        expect(find.byIcon(Icons.apple), findsOneWidget);
      });
    });

    testWidgets('hides the Apple button where it is not available', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      try {
        await pumpSignUp(tester, showAppleLogin: true);

        expect(find.text('Sign up with Apple'), findsNothing);
        expect(find.byIcon(Icons.apple), findsNothing);
        expect(find.text('Sign up with Google'), findsOneWidget);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });

    testWidgets('hides the Apple button while the feature flag is off', (
      tester,
    ) async {
      await onIosPlatform(() async {
        await pumpSignUp(tester);

        expect(find.text('Sign up with Apple'), findsNothing);
        expect(find.byIcon(Icons.apple), findsNothing);
        expect(find.text('Sign up with Google'), findsOneWidget);
      });
    });

    testWidgets('delegates to Apple sign-in from the Apple button', (
      tester,
    ) async {
      await onIosPlatform(() async {
        await pumpSignUp(tester, showAppleLogin: true);

        await tester.ensureVisible(find.text('Sign up with Apple'));
        await tester.pump();
        await tester.tap(find.text('Sign up with Apple'));
        await tester.pump();

        expect(authService.appleSignInCalls, 1);
      });
    });

    testWidgets('navigates home after successful Apple sign-in', (
      tester,
    ) async {
      authService.appleStubUser = User.fromJson({
        'id': 'u1',
        'email': 'user@example.com',
      });
      await onIosPlatform(() async {
        await pumpSignUp(tester, showAppleLogin: true);

        await tester.ensureVisible(find.text('Sign up with Apple'));
        await tester.pump();
        await tester.tap(find.text('Sign up with Apple'));
        await tester.pumpAndSettle();

        expect(authService.appleSignInCalls, 1);
        expect(find.text('home-shell'), findsOneWidget);
      });
    });

    testWidgets('shows actionable feedback when Apple sign-in fails', (
      tester,
    ) async {
      authService.appleError = const AuthException('Apple sign-in failed.');
      await onIosPlatform(() async {
        await pumpSignUp(tester, showAppleLogin: true);
        final l = AppLocalizations.of(tester.element(find.byType(SignUpView)))!;

        await tester.ensureVisible(find.text(l.signUpContinueApple));
        await tester.pump();
        await tester.tap(find.text(l.signUpContinueApple));
        await tester.pumpAndSettle();

        expect(authService.appleSignInCalls, 1);
        expect(find.text(l.signUpAppleSignInFailed), findsOneWidget);
        expect(find.text('home-shell'), findsNothing);
      });
    });
  });

  group('SignUpView client-side validation', () {
    testWidgets('rejects a malformed email inline and never signs up', (
      tester,
    ) async {
      await pumpSignUp(tester);
      final l = AppLocalizations.of(tester.element(find.byType(SignUpView)))!;

      await fillSignUpForm(tester, email: 'not-an-email');

      expect(find.text(l.signUpEmailInvalid), findsOneWidget);
      expect(signUpButton(tester).onPressed, isNull);

      await tester.ensureVisible(find.byType(SandPrimaryButton));
      await tester.tap(find.byType(SandPrimaryButton));
      await tester.pump();

      expect(authService.lastSignUpEmail, isNull);
    });

    testWidgets('rejects a weak password inline and never signs up', (
      tester,
    ) async {
      await pumpSignUp(tester);
      final l = AppLocalizations.of(tester.element(find.byType(SignUpView)))!;

      await fillSignUpForm(tester, password: 'short', confirmation: 'short');

      expect(find.text(l.signUpPasswordTooShort), findsOneWidget);
      expect(signUpButton(tester).onPressed, isNull);

      await tester.ensureVisible(find.byType(SandPrimaryButton));
      await tester.tap(find.byType(SandPrimaryButton));
      await tester.pump();

      expect(authService.lastSignUpEmail, isNull);
    });

    testWidgets('rejects a confirmation mismatch inline and never signs up', (
      tester,
    ) async {
      await pumpSignUp(tester);
      final l = AppLocalizations.of(tester.element(find.byType(SignUpView)))!;

      await fillSignUpForm(
        tester,
        password: 'secret12',
        confirmation: 'secret34',
      );

      expect(find.text(l.signUpPasswordMismatch), findsOneWidget);
      expect(signUpButton(tester).onPressed, isNull);

      await tester.ensureVisible(find.byType(SandPrimaryButton));
      await tester.tap(find.byType(SandPrimaryButton));
      await tester.pump();

      expect(authService.lastSignUpEmail, isNull);
    });

    testWidgets('enables submit once every field is valid', (tester) async {
      await pumpSignUp(tester);

      await fillSignUpForm(tester);

      expect(signUpButton(tester).onPressed, isNotNull);
    });
  });

  group('SignUpView semantics identifiers', () {
    testWidgets('form fields and submit expose the e2e identifiers', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      try {
        await pumpSignUp(tester);

        final email = find.bySemanticsIdentifier('sign-up-email');
        final password = find.bySemanticsIdentifier('sign-up-password');
        final confirm = find.bySemanticsIdentifier('sign-up-confirm-password');
        final submit = find.bySemanticsIdentifier('sign-up-submit');

        expect(email, findsOneWidget);
        expect(password, findsOneWidget);
        expect(confirm, findsOneWidget);
        expect(submit, findsOneWidget);

        expect(
          tester
              .getSemantics(email)
              .getSemanticsData()
              .flagsCollection
              .isTextField,
          isTrue,
        );
        expect(
          tester
              .getSemantics(password)
              .getSemanticsData()
              .flagsCollection
              .isTextField,
          isTrue,
        );
        expect(
          tester
              .getSemantics(confirm)
              .getSemanticsData()
              .flagsCollection
              .isTextField,
          isTrue,
        );
        expect(
          tester
              .getSemantics(submit)
              .getSemanticsData()
              .flagsCollection
              .isButton,
          isTrue,
        );
      } finally {
        handle.dispose();
      }
    });

    testWidgets('inline error exposes the e2e identifier', (tester) async {
      authService.shouldSucceed = false;
      final handle = tester.ensureSemantics();
      try {
        await pumpSignUp(tester);
        await fillSignUpForm(tester);
        await tester.ensureVisible(find.byType(SandPrimaryButton));
        await tester.tap(find.byType(SandPrimaryButton));
        await tester.pumpAndSettle();

        expect(find.bySemanticsIdentifier('sign-up-error'), findsOneWidget);
      } finally {
        handle.dispose();
      }
    });
  });
}
