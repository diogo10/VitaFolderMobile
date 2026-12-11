"""Fixture tests for tool/check_screenshot_coverage.py.

Run: python3 -m unittest tool.test_check_screenshot_coverage -v
"""

from __future__ import annotations

import os
import subprocess
import tempfile
import unittest
from pathlib import Path

from tool import check_screenshot_coverage as gate

WIDGET_SOURCE = """import 'package:flutter/widgets.dart';

class NoteCardWidget extends StatelessWidget {
  const NoteCardWidget({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox();
}
"""

SCREENSHOT_TEST = """@Tags(['screenshot'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:house_mira_notes/presentation/widgets/note_card_widget.dart';

void main() {
  testWidgets('note card', (tester) async {
    await expectLater(
      find.byType(NoteCardWidget),
      matchesGoldenFile('../goldens/widgets/note_card.png'),
    );
  });
}
"""

UI_PATH = "packages/house_mira_notes/lib/presentation/widgets/note_card_widget.dart"
TEST_PATH = "test/widgets/note_card_screenshot_test.dart"
GOLDEN_PATH = "test/goldens/widgets/note_card.png"


class CheckScreenshotCoverageTest(unittest.TestCase):
    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.root = Path(self._tmp.name)
        self.write("pubspec.yaml", "name: house_mira\n")

    def tearDown(self) -> None:
        self._tmp.cleanup()

    def write(self, relative: str, content: str) -> None:
        path = self.root / relative
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8")

    def evaluate(self, *changes: gate.Change) -> gate.GateResult:
        return gate.evaluate(self.root, list(changes))

    def test_ui_change_without_screenshot_change_fails(self) -> None:
        self.write(UI_PATH, WIDGET_SOURCE)
        self.write(TEST_PATH, SCREENSHOT_TEST)
        result = self.evaluate(gate.Change("M", UI_PATH))
        self.assertFalse(result.ok)
        self.assertIn(UI_PATH, result.ui_changes)

    def test_ui_change_with_updated_golden_passes(self) -> None:
        self.write(UI_PATH, WIDGET_SOURCE)
        self.write(TEST_PATH, SCREENSHOT_TEST)
        self.write(GOLDEN_PATH, "png")
        result = self.evaluate(gate.Change("M", UI_PATH), gate.Change("M", GOLDEN_PATH))
        self.assertTrue(result.ok, result.failures)

    def test_ui_change_with_updated_screenshot_test_passes(self) -> None:
        self.write(UI_PATH, WIDGET_SOURCE)
        self.write(TEST_PATH, SCREENSHOT_TEST)
        result = self.evaluate(gate.Change("M", UI_PATH), gate.Change("M", TEST_PATH))
        self.assertTrue(result.ok, result.failures)

    def test_new_widget_needs_its_own_screenshot_test(self) -> None:
        new_widget = "packages/house_mira_notes/lib/presentation/widgets/new_widget.dart"
        self.write(new_widget, WIDGET_SOURCE.replace("NoteCardWidget", "NewWidget"))
        self.write(TEST_PATH, SCREENSHOT_TEST)
        self.write(GOLDEN_PATH, "png")
        result = self.evaluate(
            gate.Change("A", new_widget),
            gate.Change("M", GOLDEN_PATH),
        )
        self.assertFalse(result.ok)
        self.assertEqual(result.uncovered_added, (new_widget,))

    def test_new_widget_with_its_screenshot_test_passes(self) -> None:
        new_widget = "packages/house_mira_notes/lib/presentation/widgets/new_widget.dart"
        new_test = "test/widgets/new_widget_screenshot_test.dart"
        self.write(new_widget, WIDGET_SOURCE.replace("NoteCardWidget", "NewWidget"))
        self.write(
            new_test,
            SCREENSHOT_TEST.replace("NoteCardWidget", "NewWidget")
            .replace("note_card_widget.dart", "new_widget.dart")
            .replace("note_card.png", "new_widget.png"),
        )
        result = self.evaluate(
            gate.Change("A", new_widget),
            gate.Change("A", new_test),
            gate.Change("A", "test/goldens/widgets/new_widget.png"),
        )
        self.assertTrue(result.ok, result.failures)

    def test_new_theme_file_only_needs_a_screenshot_change(self) -> None:
        theme = "packages/house_mira_core/lib/theme/new_token.dart"
        self.write(theme, "const token = 1;\n")
        self.write(TEST_PATH, SCREENSHOT_TEST)
        self.write(GOLDEN_PATH, "png")
        result = self.evaluate(gate.Change("A", theme), gate.Change("M", GOLDEN_PATH))
        self.assertTrue(result.ok, result.failures)

    def test_orphan_golden_does_not_satisfy_the_gate(self) -> None:
        self.write(UI_PATH, WIDGET_SOURCE)
        self.write(TEST_PATH, SCREENSHOT_TEST)
        orphan = "test/goldens/widgets/orphan.png"
        self.write(orphan, "png")
        result = self.evaluate(gate.Change("M", UI_PATH), gate.Change("A", orphan))
        self.assertFalse(result.ok)
        self.assertEqual(result.orphan_goldens, (orphan,))

    def test_golden_test_without_screenshot_tag_fails(self) -> None:
        self.write(UI_PATH, WIDGET_SOURCE)
        self.write(
            TEST_PATH,
            SCREENSHOT_TEST.replace("@Tags(['screenshot'])\n", ""),
        )
        self.write(GOLDEN_PATH, "png")
        result = self.evaluate(gate.Change("M", UI_PATH), gate.Change("M", TEST_PATH))
        self.assertFalse(result.ok)
        self.assertEqual(result.missing_tags, (TEST_PATH,))

    def test_cubit_change_does_not_require_a_screenshot(self) -> None:
        cubit = "packages/house_mira_notes/lib/presentation/cubit/notes_cubit.dart"
        self.write(cubit, "class NotesCubit {}\n")
        result = self.evaluate(gate.Change("M", cubit))
        self.assertTrue(result.ok, result.failures)

    def test_deleted_ui_file_does_not_require_a_screenshot(self) -> None:
        result = self.evaluate(gate.Change("D", UI_PATH))
        self.assertTrue(result.ok, result.failures)

    def test_parse_name_status_handles_renames(self) -> None:
        changes = gate.parse_name_status(
            "M\ttest/widgets/a_test.dart\n"
            "R100\tpackages/a/lib/presentation/widgets/old.dart\t"
            "packages/a/lib/presentation/widgets/new.dart\n"
        )
        self.assertEqual(changes[0], gate.Change("M", "test/widgets/a_test.dart"))
        self.assertEqual(
            changes[1],
            gate.Change(
                "R100",
                "packages/a/lib/presentation/widgets/new.dart",
                "packages/a/lib/presentation/widgets/old.dart",
            ),
        )
        self.assertTrue(changes[1].added)

    def test_package_uri_for_package_and_app_shell_files(self) -> None:
        self.assertEqual(
            gate.package_uri(UI_PATH, self.root),
            "package:house_mira_notes/presentation/widgets/note_card_widget.dart",
        )
        self.assertEqual(
            gate.package_uri("lib/app.dart", self.root),
            "package:house_mira/app.dart",
        )

    def test_cli_detects_an_unscreenshotted_change_in_git(self) -> None:
        self.write(UI_PATH, WIDGET_SOURCE)
        self.write(TEST_PATH, SCREENSHOT_TEST)
        subprocess.run(["git", "init", "-q"], cwd=self.root, check=True)
        subprocess.run(
            ["git", "add", "."], cwd=self.root, check=True
        )
        subprocess.run(
            [
                "git",
                "-c",
                "user.name=Test",
                "-c",
                "user.email=test@example.com",
                "commit",
                "-qm",
                "base",
            ],
            cwd=self.root,
            check=True,
        )
        self.write(UI_PATH, WIDGET_SOURCE.replace("SizedBox()", "SizedBox(height: 8)"))
        result = subprocess.run(
            [
                "python3",
                str(Path(gate.__file__).resolve()),
                "--root",
                str(self.root),
                "--base",
                "HEAD",
            ],
            capture_output=True,
            text=True,
            check=False,
        )
        self.assertEqual(result.returncode, 1, result.stdout + result.stderr)
        self.assertIn(UI_PATH, result.stdout)


if __name__ == "__main__":
    unittest.main()
