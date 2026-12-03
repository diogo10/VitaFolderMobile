import '../support/critical_path_harness.dart';

/// Host entrypoint for the critical-path journey:
/// onboarding → home → reminders → people.
///
/// Runs under plain `flutter_test` so `flutter test --coverage` (and CI
/// without an emulator) still pins the navigation contract. The mocks, flow
/// steps and test bodies live in `test/support/critical_path_harness.dart`,
/// shared with the device entrypoint
/// (`integration_test/critical_path_test.dart`), so the two cannot drift.
void main() => defineCriticalPathTests();
