import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:house_mira_core/local_storage/local_storage_datasource.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const legacyChannel = MethodChannel('plugins.flutter.io/shared_preferences');

  late LocalStorageDatasource datasource;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    datasource = LocalStorageDatasource();
  });

  group('getBool', () {
    test('falls back to false when the key is missing', () async {
      expect(await datasource.getBool('missing'), isFalse);
    });

    test(
      'falls back to the provided default when the key is missing',
      () async {
        expect(await datasource.getBool('missing', defaultValue: true), isTrue);
      },
    );

    test('returns the stored true value', () async {
      SharedPreferences.setMockInitialValues({'flag': true});

      expect(await datasource.getBool('flag'), isTrue);
    });

    test('returns a stored false instead of a true default', () async {
      SharedPreferences.setMockInitialValues({'flag': false});

      expect(await datasource.getBool('flag', defaultValue: true), isFalse);
    });
  });

  group('setBool', () {
    test('round-trips a true value', () async {
      await datasource.setBool('flag', value: true);

      expect(await datasource.getBool('flag'), isTrue);
    });

    test('round-trips a false value', () async {
      await datasource.setBool('flag', value: false);

      expect(await datasource.getBool('flag', defaultValue: true), isFalse);
    });

    test('overwrites a previously stored value', () async {
      await datasource.setBool('flag', value: true);
      await datasource.setBool('flag', value: false);

      expect(await datasource.getBool('flag'), isFalse);
    });
  });

  group('getString', () {
    test('returns null when the key is missing', () async {
      expect(await datasource.getString('missing'), isNull);
    });

    test('returns the stored value', () async {
      SharedPreferences.setMockInitialValues({'name': 'Mira'});

      expect(await datasource.getString('name'), 'Mira');
    });
  });

  group('setString', () {
    test('round-trips a value', () async {
      await datasource.setString('name', 'Mira');

      expect(await datasource.getString('name'), 'Mira');
    });

    test('round-trips an empty value', () async {
      await datasource.setString('name', '');

      expect(await datasource.getString('name'), isEmpty);
    });

    test('overwrites a previously stored value', () async {
      await datasource.setString('name', 'Mira');
      await datasource.setString('name', 'Nova');

      expect(await datasource.getString('name'), 'Nova');
    });
  });

  test('keeps boolean and string keys isolated', () async {
    await datasource.setBool('enabled', value: true);
    await datasource.setString('name', 'Mira');

    expect(await datasource.getBool('enabled'), isTrue);
    expect(await datasource.getString('name'), 'Mira');
    expect(await datasource.getBool('missing'), isFalse);
    expect(await datasource.getString('missing'), isNull);
  });

  test('persists values across datasource instances', () async {
    await datasource.setBool('flag', value: true);
    await datasource.setString('name', 'Mira');

    final newDatasource = LocalStorageDatasource();

    expect(await newDatasource.getBool('flag'), isTrue);
    expect(await newDatasource.getString('name'), 'Mira');
  });

  test(
    'reads and writes without invoking unmocked platform channels',
    () async {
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

      await datasource.setBool('flag', value: true);
      await datasource.setString('name', 'Mira');

      expect(await datasource.getBool('flag'), isTrue);
      expect(await datasource.getString('name'), 'Mira');
      expect(calls, isEmpty);
    },
  );
}
