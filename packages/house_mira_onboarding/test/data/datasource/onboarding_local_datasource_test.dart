import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_mira_onboarding/data/datasource/onboarding_local_datasource.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const storageKey = 'onboarding_completed';
  const legacyChannel = MethodChannel('plugins.flutter.io/shared_preferences');

  late OnboardingLocalDatasource datasource;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    datasource = OnboardingLocalDatasource();
  });

  group('isOnboardingCompleted', () {
    test('returns false on fresh initialization', () async {
      expect(await datasource.isOnboardingCompleted(), isFalse);
    });

    test('returns true when the completed flag is already stored', () async {
      SharedPreferences.setMockInitialValues({storageKey: true});

      expect(await datasource.isOnboardingCompleted(), isTrue);
    });

    test('returns false when a different key is stored', () async {
      SharedPreferences.setMockInitialValues({'unrelated': true});

      expect(await datasource.isOnboardingCompleted(), isFalse);
    });
  });

  group('completeOnboarding', () {
    test('transitions the flag from false to true', () async {
      expect(await datasource.isOnboardingCompleted(), isFalse);

      await datasource.completeOnboarding();

      expect(await datasource.isOnboardingCompleted(), isTrue);
    });

    test('writes the expected preferences key', () async {
      await datasource.completeOnboarding();

      final prefs = await SharedPreferences.getInstance();

      expect(prefs.getBool(storageKey), isTrue);
    });

    test('is idempotent on repeat calls', () async {
      await datasource.completeOnboarding();
      await datasource.completeOnboarding();
      await datasource.completeOnboarding();

      final prefs = await SharedPreferences.getInstance();

      expect(await datasource.isOnboardingCompleted(), isTrue);
      expect(prefs.getBool(storageKey), isTrue);
    });

    test('is visible to a new datasource instance', () async {
      await datasource.completeOnboarding();

      expect(
        await OnboardingLocalDatasource().isOnboardingCompleted(),
        isTrue,
      );
    });

    test('resets to the default when preferences are cleared', () async {
      await datasource.completeOnboarding();
      expect(await datasource.isOnboardingCompleted(), isTrue);

      SharedPreferences.setMockInitialValues({});

      expect(await datasource.isOnboardingCompleted(), isFalse);
    });
  });

  test('runs without invoking unmocked platform channels', () async {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(legacyChannel, (call) async {
      calls.add(call);
      throw UnimplementedError('Unexpected platform call: ${call.method}');
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(legacyChannel, null),
    );

    expect(await datasource.isOnboardingCompleted(), isFalse);
    await datasource.completeOnboarding();
    expect(await datasource.isOnboardingCompleted(), isTrue);

    expect(calls, isEmpty);
  });
}
