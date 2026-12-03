"""Fixture tests for tool/check_e2e_mode_usage.sh.

Run: python3 -m unittest tool.test_check_e2e_mode_usage -v
"""

import os
import subprocess
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parent / "check_e2e_mode_usage.sh"

FLAG_FILE = "packages/house_mira_core/lib/config/build_flags.dart"
ONBOARDING_VIEW = (
    "packages/house_mira_onboarding/lib/presentation/views/onboarding_view.dart"
)
ONBOARDING_HERO = (
    "packages/house_mira_onboarding/lib/presentation/views/"
    "onboarding_hero_widget.dart"
)
ACCOUNT_HEADER = (
    "packages/house_mira_account/lib/presentation/views/"
    "account_no_account_header_widget.dart"
)
REMINDER_EDITOR = (
    "packages/house_mira_reminders/lib/presentation/screens/"
    "create_reminder_screen.dart"
)
NOTIFICATION_PERMISSION = (
    "packages/house_mira_account/lib/application/"
    "notification_permission_service.dart"
)


class CheckE2eModeUsageTest(unittest.TestCase):
    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.root = Path(self._tmp.name)
        self.write(
            FLAG_FILE,
            "abstract final class BuildFlags {\n"
            "  static const e2eMode = bool.fromEnvironment('E2E_MODE');\n"
            "}\n",
        )
        # Two page-transition branches, exactly like OnboardingView.
        self.write(
            ONBOARDING_VIEW,
            "class OnboardingView {\n"
            "  void _onSkip() {\n"
            "    if (BuildFlags.e2eMode) {\n"
            "      _pageController.jumpToPage(2);\n"
            "      return;\n"
            "    }\n"
            "  }\n"
            "  void _onNext() {\n"
            "    if (BuildFlags.e2eMode) {\n"
            "      _pageController.jumpToPage(1);\n"
            "      return;\n"
            "    }\n"
            "  }\n"
            "}\n",
        )
        self.write(
            ONBOARDING_HERO,
            "class _FloatAnimationState {\n"
            "  void initState() {\n"
            "    if (!BuildFlags.e2eMode) {\n"
            "      _controller = AnimationController(vsync: this);\n"
            "    }\n"
            "  }\n"
            "}\n"
            "class _PulseAnimationState {\n"
            "  void initState() {\n"
            "    if (!BuildFlags.e2eMode) {\n"
            "      _controller = AnimationController(vsync: this);\n"
            "    }\n"
            "  }\n"
            "}\n",
        )
        self.write(
            ACCOUNT_HEADER,
            "class _FloatAnimationState {\n"
            "  void initState() {\n"
            "    if (!BuildFlags.e2eMode) {\n"
            "      _controller = AnimationController(vsync: this);\n"
            "    }\n"
            "  }\n"
            "}\n",
        )
        # Two deterministic native-input branches, like the reminder editor.
        self.write(
            REMINDER_EDITOR,
            "class CreateReminderScreen {\n"
            "  Future<void> _pickDueDate() async {\n"
            "    if (BuildFlags.e2eMode) {\n"
            "      setState(\n"
            "        () => _dueDate = DateTime.now().add(Duration(days: 2)),\n"
            "      );\n"
            "      return;\n"
            "    }\n"
            "  }\n"
            "  Future<void> _pickDueTime() async {\n"
            "    if (BuildFlags.e2eMode) {\n"
            "      setState(() => _dueTime = TimeOfDay(hour: 9, minute: 0));\n"
            "      return;\n"
            "    }\n"
            "  }\n"
            "}\n",
        )
        self.write(
            NOTIFICATION_PERMISSION,
            "class NotificationPermissionService {\n"
            "  Future<NotificationPermissionResult> request() async {\n"
            "    if (BuildFlags.e2eMode) {\n"
            "      return NotificationPermissionResult.granted;\n"
            "    }\n"
            "    return NotificationPermissionResult.denied;\n"
            "  }\n"
            "}\n",
        )
        self.write("lib/main.dart", "void main() {}\n")

    def tearDown(self) -> None:
        self._tmp.cleanup()

    def write(self, rel: str, text: str) -> None:
        path = self.root / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")

    def run_check(self) -> subprocess.CompletedProcess[str]:
        env = os.environ.copy()
        env["E2E_MODE_CHECK_ROOT"] = str(self.root)
        return subprocess.run(
            ["bash", str(SCRIPT)],
            capture_output=True,
            text=True,
            env=env,
            check=False,
        )

    def assert_passes(self) -> None:
        result = self.run_check()
        self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn("limited to animation/transition timing", result.stdout)

    def assert_fails(self, message: str) -> None:
        result = self.run_check()
        self.assertNotEqual(result.returncode, 0, result.stdout + result.stderr)
        self.assertIn(message, result.stdout + result.stderr)

    def test_allowed_animation_branches_pass(self) -> None:
        self.assert_passes()

    def test_new_reference_outside_allowlist_fails(self) -> None:
        self.write(
            "lib/features/home/domain/example.dart",
            "void load() {\n"
            "  if (BuildFlags.e2eMode) {\n"
            "    skipPersistence();\n"
            "  }\n"
            "}\n",
        )
        self.assert_fails("outside the animation/transition allowlist")

    def test_behavior_branch_in_allowlisted_file_fails(self) -> None:
        self.write(
            ONBOARDING_VIEW,
            "class OnboardingView {\n"
            "  void _onSkip() {\n"
            "    if (BuildFlags.e2eMode) {\n"
            "      skipWritingCompletion();\n"
            "    }\n"
            "  }\n"
            "  void _onNext() {\n"
            "    if (BuildFlags.e2eMode) {\n"
            "      _pageController.jumpToPage(1);\n"
            "    }\n"
            "  }\n"
            "}\n",
        )
        self.assert_fails("must be a jumpToPage call")

    def test_missing_allowlisted_branch_fails(self) -> None:
        self.write(
            ACCOUNT_HEADER,
            "class _FloatAnimationState {\n"
            "  void initState() {\n"
            "    _controller = AnimationController(vsync: this);\n"
            "  }\n"
            "}\n",
        )
        self.assert_fails("expected 1 e2eMode branch(es), found 0")

    def test_native_input_branch_must_apply_state(self) -> None:
        self.write(
            REMINDER_EDITOR,
            "class CreateReminderScreen {\n"
            "  Future<void> _pickDueDate() async {\n"
            "    if (BuildFlags.e2eMode) {\n"
            "      skipWritingDueDate();\n"
            "    }\n"
            "  }\n"
            "  Future<void> _pickDueTime() async {\n"
            "    if (BuildFlags.e2eMode) {\n"
            "      setState(() => _dueTime = TimeOfDay(hour: 9, minute: 0));\n"
            "    }\n"
            "  }\n"
            "}\n",
        )
        self.assert_fails("must apply a deterministic value with setState")

    def test_permission_branch_must_return_granted(self) -> None:
        self.write(
            NOTIFICATION_PERMISSION,
            "class NotificationPermissionService {\n"
            "  Future<NotificationPermissionResult> request() async {\n"
            "    if (BuildFlags.e2eMode) {\n"
            "      return NotificationPermissionResult.denied;\n"
            "    }\n"
            "  }\n"
            "}\n",
        )
        self.assert_fails("must return granted")

    def test_comment_and_doc_comment_mentions_are_ignored(self) -> None:
        self.write(
            "lib/features/home/domain/example.dart",
            "// BuildFlags.e2eMode is not allowed to gate persistence.\n"
            "/// See [BuildFlags.e2eMode] for the animation seam.\n"
            "/// bool.fromEnvironment('E2E_MODE') is the definition.\n"
            "void load() {}\n",
        )
        self.assert_passes()

    def test_raw_environment_read_outside_flag_file_fails(self) -> None:
        self.write(
            "lib/features/home/domain/example.dart",
            "const raw = bool.fromEnvironment('E2E_MODE');\n",
        )
        self.assert_fails("raw bool.fromEnvironment bypasses")

    def test_flag_definition_must_stay_canonical(self) -> None:
        self.write(
            FLAG_FILE,
            "abstract final class BuildFlags {\n"
            "  static const e2eMode = false;\n"
            "}\n",
        )
        self.assert_fails("must define")


if __name__ == "__main__":
    unittest.main()
