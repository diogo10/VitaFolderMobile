import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Resolves the l10n directory for both supported entrypoints:
///
/// * `flutter test` from the repository root
/// * `flutter test` from `packages/house_mira_core` (melos / CI package loop)
Directory _l10nDirectory() {
  const candidates = ['lib/l10n', 'packages/house_mira_core/lib/l10n'];
  for (final path in candidates) {
    if (File('$path/app_en.arb').existsSync()) return Directory(path);
  }
  throw StateError(
    'Could not find app_en.arb from ${Directory.current.path}. '
    'Run the suite from the repository root or packages/house_mira_core.',
  );
}

Map<String, dynamic> _readArb(String path) {
  final decoded = jsonDecode(File(path).readAsStringSync());
  if (decoded is! Map<String, dynamic>) {
    throw StateError('$path is not a JSON object.');
  }
  return decoded;
}

/// ARB message keys are every top-level key that is not metadata
/// (`@key` / `@@locale`).
Set<String> _messageKeys(Map<String, dynamic> arb) =>
    arb.keys.where((key) => !key.startsWith('@')).toSet();

/// Reads a message body, failing loudly on a non-string ARB value.
String _message(Map<String, dynamic> arb, String key) {
  final value = arb[key];
  if (value is! String) {
    throw StateError('"$key" must be a string message.');
  }
  return value;
}

/// Placeholder names declared in `@key.placeholders` metadata.
Map<String, dynamic> _declaredPlaceholders(
  Map<String, dynamic> arb,
  String messageKey,
) {
  final metadata = arb['@$messageKey'];
  if (metadata is! Map<String, dynamic>) return const {};
  final placeholders = metadata['placeholders'];
  if (placeholders is! Map<String, dynamic>) return const {};
  return placeholders;
}

/// Declared type for one placeholder, or `null` when it is not a string.
String? _placeholderType(
  Map<String, dynamic> placeholders,
  String name,
) {
  final placeholder = placeholders[name];
  if (placeholder is! Map<String, dynamic>) return null;
  final type = placeholder['type'];
  return type is String ? type : null;
}

/// Extracts the placeholder names referenced by an ICU message.
///
/// Only argument names are collected: plural/select branch selectors
/// (`=1`, `one`, `other`, ...) and literal branch text are ignored. Branch
/// bodies are parsed recursively because they can reference further
/// placeholders (e.g. `other{{count} min ago}`).
Set<String> _placeholdersIn(String message) {
  final names = <String>{};
  _parseMessage(message, 0, message.length, names);
  return names;
}

void _parseMessage(
  String source,
  int start,
  int end,
  Set<String> names,
) {
  var index = start;
  while (index < end) {
    if (source[index] != '{') {
      index++;
      continue;
    }
    final open = index;
    index++;
    index = _skipWhitespace(source, index, end);
    final nameStart = index;
    while (index < end && _isNameChar(source[index])) {
      index++;
    }
    final name = source.substring(nameStart, index);
    if (name.isEmpty) {
      // A literal brace (ARB escapes them as `'{'`): skip its body.
      final close = _matchingBrace(source, open, end);
      index = close == -1 ? end : close + 1;
      continue;
    }
    names.add(name);
    index = _skipWhitespace(source, index, end);
    if (index < end && source[index] == '}') {
      index++; // Simple placeholder, e.g. `{name}`.
      continue;
    }
    if (index >= end || source[index] != ',') {
      final close = _matchingBrace(source, open, end);
      index = close == -1 ? end : close + 1;
      continue;
    }
    index++; // Consume `,`.
    index = _skipWhitespace(source, index, end);
    final typeStart = index;
    while (index < end && _isNameChar(source[index])) {
      index++;
    }
    final type = source.substring(typeStart, index);
    if (type == 'plural' || type == 'select' || type == 'selectordinal') {
      index = _parseBranches(source, index, end, names);
    } else {
      // date/time/number skeletons carry no nested message bodies.
      final close = _matchingBrace(source, open, end);
      index = close == -1 ? end : close + 1;
    }
  }
}

/// Parses `selector {body} ...` pairs and returns the index after the
/// argument's closing brace.
int _parseBranches(
  String source,
  int start,
  int end,
  Set<String> names,
) {
  var index = start;
  while (index < end) {
    index = _skipWhitespace(source, index, end);
    if (index >= end) return end;
    if (source[index] == '}') return index + 1;
    // Selector token, e.g. `=1`, `one` or `other`.
    while (index < end &&
        source[index] != '{' &&
        source[index] != '}' &&
        !_isWhitespace(source[index])) {
      index++;
    }
    index = _skipWhitespace(source, index, end);
    if (index >= end) return end;
    if (source[index] != '{') continue; // Malformed selector; keep scanning.
    final close = _matchingBrace(source, index, end);
    if (close == -1) return end;
    _parseMessage(source, index + 1, close, names);
    index = close + 1;
  }
  return end;
}

int _matchingBrace(String source, int open, int end) {
  var depth = 0;
  for (var index = open; index < end; index++) {
    if (source[index] == '{') depth++;
    if (source[index] == '}') {
      depth--;
      if (depth == 0) return index;
    }
  }
  return -1;
}

int _skipWhitespace(String source, int start, int end) {
  var index = start;
  while (index < end && _isWhitespace(source[index])) {
    index++;
  }
  return index;
}

bool _isWhitespace(String char) =>
    char == ' ' || char == '\n' || char == '\r' || char == '\t';

bool _isNameChar(String char) {
  final code = char.codeUnitAt(0);
  return (code >= 0x41 && code <= 0x5A) || // A-Z
      (code >= 0x61 && code <= 0x7A) || // a-z
      (code >= 0x30 && code <= 0x39) || // 0-9
      code == 0x5F; // _
}

void main() {
  late Map<String, dynamic> english;
  late Map<String, dynamic> portuguese;

  setUpAll(() {
    final directory = _l10nDirectory();
    english = _readArb('${directory.path}/app_en.arb');
    portuguese = _readArb('${directory.path}/app_pt.arb');
  });

  group('ARB locale parity', () {
    test('declares the expected locales', () {
      expect(english['@@locale'], 'en');
      expect(portuguese['@@locale'], 'pt');
    });

    test('defines the same message keys in both locales', () {
      expect(
        _messageKeys(portuguese),
        equals(_messageKeys(english)),
        reason: 'Every app_en.arb message needs an app_pt.arb translation.',
      );
    });

    test('has no orphaned metadata entries', () {
      final messageKeys = _messageKeys(english);
      final metadataKeys = english.keys
          .where((key) => key.startsWith('@') && !key.startsWith('@@'))
          .map((key) => key.substring(1));
      expect(metadataKeys.toSet().difference(messageKeys), isEmpty);
    });

    test('has a non-empty translation for every message', () {
      for (final (locale, arb) in [
        ('en', english),
        ('pt', portuguese),
      ]) {
        for (final key in _messageKeys(arb)) {
          expect(
            _message(arb, key).trim(),
            isNotEmpty,
            reason: '$locale.$key must not be empty or whitespace only.',
          );
        }
      }
    });

    test('uses the same placeholders in both locales', () {
      for (final key in _messageKeys(english)) {
        expect(
          _placeholdersIn(_message(portuguese, key)),
          equals(_placeholdersIn(_message(english, key))),
          reason:
              'Placeholders for "$key" must match between app_en.arb and '
              'app_pt.arb.',
        );
      }
    });

    test('declares every template placeholder used by the message', () {
      for (final key in _messageKeys(english)) {
        expect(
          _declaredPlaceholders(english, key).keys.toSet(),
          equals(_placeholdersIn(_message(english, key))),
          reason:
              'The @$key metadata must declare exactly the placeholders used '
              'in the app_en.arb message.',
        );
      }
    });

    test('declares the same placeholder metadata in both locales', () {
      for (final key in _messageKeys(english)) {
        final template = _declaredPlaceholders(english, key);
        final translation = _declaredPlaceholders(portuguese, key);
        expect(
          translation.keys.toSet(),
          equals(template.keys.toSet()),
          reason: 'Placeholder metadata for "$key" must match across locales.',
        );
        for (final name in template.keys) {
          expect(
            _placeholderType(translation, name),
            equals(_placeholderType(template, name)),
            reason: 'Placeholder "$name" in "$key" must keep its type.',
          );
        }
      }
    });
  });

  group('placeholder extraction', () {
    test('finds simple placeholders', () {
      expect(_placeholdersIn('{count} members · {family}'), {
        'count',
        'family',
      });
    });

    test('finds plural placeholders without branch selectors', () {
      expect(
        _placeholdersIn(
          '{count, plural, =1{1 min ago} other{{count} min ago}}',
        ),
        {'count'},
      );
    });

    test('finds select placeholders without branch literals', () {
      expect(
        _placeholdersIn(
          '{gender, select, male{He} female{She} other{They}}',
        ),
        {'gender'},
      );
    });

    test('finds nested placeholders inside plural branches', () {
      expect(
        _placeholdersIn(
          '{count, plural, =1{{name} has one} '
          'other{{name} has {count}}}',
        ),
        {'count', 'name'},
      );
    });

    test('ignores date skeletons and literal braces', () {
      expect(_placeholdersIn("{date, date, short} at {'{'}"), {'date'});
    });
  });
}
