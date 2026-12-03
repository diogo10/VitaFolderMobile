import 'package:integration_test/integration_test.dart';

import '../test/support/critical_path_harness.dart';

/// Device entrypoint for the critical-path journey:
/// onboarding → home → reminders → people.
///
/// The mocks, flow steps and test bodies live in
/// `test/support/critical_path_harness.dart`, shared with the host mirror
/// (`test/integration/critical_path_test.dart`), so the two cannot drift.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  defineCriticalPathTests();
}
