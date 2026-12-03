import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Test-wide setup for the root suite.
///
/// Golden tests must render the same pixels on every machine. `flutter test`
/// uses the engine's Ahem test font, but any text that asks for one of the
/// app's bundled families (Figtree/Outfit) would otherwise fall back to a
/// host font. Loading the fonts from the bundle guarantees the exact bytes
/// committed to the repository are used locally and in CI.
///
/// Keep this in sync with `pubspec.yaml` `flutter: fonts:`. The asset list is
/// read from `FontManifest.json` so a newly declared family is picked up
/// automatically.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();

  // `flutter test` pins [defaultTargetPlatform] to Android regardless of the
  // host, so Material typography is already deterministic. Fonts are the one
  // remaining input that can come from the machine instead of the repository.
  setUpAll(_loadBundledFonts);

  await testMain();
}

Future<void> _loadBundledFonts() async {
  final manifest = json.decode(
    await rootBundle.loadString('FontManifest.json'),
  ) as List<dynamic>;

  for (final entry in manifest.cast<Map<String, dynamic>>()) {
    final loader = FontLoader(entry['family'] as String);
    for (final font
        in (entry['fonts'] as List<dynamic>).cast<Map<String, dynamic>>()) {
      loader.addFont(rootBundle.load(font['asset'] as String));
    }
    await loader.load();
  }
}
