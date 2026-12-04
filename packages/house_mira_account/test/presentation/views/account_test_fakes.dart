import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_mira_account/presentation/cubit/account_cubit.dart';
import 'package:house_mira_account/presentation/cubit/account_state.dart';
import 'package:house_mira_core/auth/apple_sign_in_handler.dart';
import 'package:house_mira_core/auth/auth_service.dart';
import 'package:house_mira_core/auth/google_sign_in_handler.dart';
import 'package:house_mira_core/generated/app_localizations.dart';
import 'package:house_mira_core/subscriptions/subscription_service.dart';
import 'package:house_mira_people/domain/repository/people_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TestSupabaseClient extends Mock implements SupabaseClient {}

class TestGoogleSignInHandler extends Mock implements IGoogleSignInHandler {}

class TestAppleSignInHandler extends Mock implements IAppleSignInHandler {}

/// Configurable [AuthService] double shared by the account widget tests.
///
/// Every method records the call and optionally throws the configured
/// error, so the cubit listener branches can be exercised without a
/// Supabase client or network access.
class TestAuthService extends AuthService {
  TestAuthService({
    this.profile,
    this.profileName,
    this.signedInUser,
  }) : super(
         supabaseClient: TestSupabaseClient(),
         googleSignInHandler: TestGoogleSignInHandler(),
         appleSignInHandler: TestAppleSignInHandler(),
       );

  ({String? name, String? email})? profile;
  String? profileName;
  User? signedInUser;

  Exception? profileError;
  Exception? updateNameError;
  Exception? signInError;
  Exception? signOutError;
  Exception? deleteError;
  Exception? resetError;
  Exception? googleError;
  Exception? appleError;

  int getCurrentProfileCalls = 0;
  int getProfileNameCalls = 0;
  int updateNameCalls = 0;
  int signInCalls = 0;
  int signOutCalls = 0;
  int deleteCalls = 0;
  int resetCalls = 0;
  int googleSignInCalls = 0;
  int appleSignInCalls = 0;

  String? lastUpdatedName;
  String? lastSignInEmail;
  String? lastSignInPassword;
  String? lastResetEmail;

  @override
  Future<({String? name, String? email})?> getCurrentProfile() async {
    getCurrentProfileCalls++;
    if (profileError != null) throw profileError!;
    return profile;
  }

  @override
  User? get currentUser => signedInUser;

  @override
  Future<String?> getProfileName() async {
    getProfileNameCalls++;
    if (profileError != null) throw profileError!;
    return profileName;
  }

  @override
  Future<void> updateName(String name) async {
    updateNameCalls++;
    lastUpdatedName = name;
    if (updateNameError != null) throw updateNameError!;
  }

  @override
  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    lastSignInEmail = email;
    lastSignInPassword = password;
    if (signInError != null) throw signInError!;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    if (signOutError != null) throw signOutError!;
  }

  @override
  Future<void> deleteAccount() async {
    deleteCalls++;
    if (deleteError != null) throw deleteError!;
  }

  @override
  Future<void> resetPassword(String email) async {
    resetCalls++;
    lastResetEmail = email;
    if (resetError != null) throw resetError!;
  }

  @override
  Future<User?> signInWithGoogle() async {
    googleSignInCalls++;
    if (googleError != null) throw googleError!;
    return signedInUser;
  }

  @override
  Future<User?> signInWithApple() async {
    appleSignInCalls++;
    if (appleError != null) throw appleError!;
    return signedInUser;
  }
}

/// [PeopleRepository] double for the account cubit.
///
/// The widget tests drive the cubit state directly, so no repository
/// method is expected to be called; mocktail fails loudly if one is.
class TestPeopleRepository extends Mock implements PeopleRepository {}

/// [AccountCubit] whose state the widget tests drive directly.
///
/// `loadAccount` is a no-op so `AccountView.initState` cannot race a forced
/// state; the state under test is emitted explicitly via [forceState].
class TestAccountCubit extends AccountCubit {
  TestAccountCubit({TestAuthService? authService})
    : super(
        authService: authService ?? TestAuthService(),
        peopleRepository: TestPeopleRepository(),
        subscriptionService: SubscriptionService(),
        authSignedInStream: const Stream<bool>.empty(),
      );

  @override
  Future<void> loadAccount() async {}

  void forceState(AccountState state) => emit(state);
}

/// Asset bundle returning a valid transparent PNG for every asset.
///
/// The account package does not bundle the app-shell avatar images that
/// `NoAccountView` renders, and package tests run without the root
/// pubspec's asset manifest. Resolving the real assets would fail the
/// test with "Unable to load asset"; this stub keeps the widget tree
/// renderable while the fake manifest suppresses variant lookups.
class TestAssetBundle extends AssetBundle {
  static final Uint8List _png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8'
    'z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
  );

  @override
  Future<ByteData> load(String key) async => ByteData.sublistView(_png);

  @override
  Future<T> loadStructuredBinaryData<T>(
    String key,
    FutureOr<T> Function(ByteData data) parser,
  ) async {
    if (key == 'AssetManifest.bin') {
      return parser(
        const StandardMessageCodec().encodeMessage(const <String, Object>{})!,
      );
    }
    return super.loadStructuredBinaryData(key, parser);
  }
}

/// Wraps [home] with the app localizations and the package asset stub.
Widget localizedApp(Widget home, {AssetBundle? bundle}) {
  return DefaultAssetBundle(
    bundle: bundle ?? TestAssetBundle(),
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    ),
  );
}

/// Localized strings resolved from the currently pumped [context].
AppLocalizations l10nOf(WidgetTester context, Finder finder) =>
    AppLocalizations.of(context.element(finder))!;

/// Pumps a single frame plus a short animation tick.
///
/// `NoAccountView` hosts a forever-repeating animation, so
/// `pumpAndSettle` would never return; a bounded pump keeps snackbar and
/// route animations observable without settling.
Future<void> pumpBounded(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
}
