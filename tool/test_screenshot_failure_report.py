"""Fixture tests for tool/screenshot_failure_report.py.

Run: python3 -m unittest tool.test_screenshot_failure_report -v
"""

from __future__ import annotations

import json
import os
import subprocess
import tempfile
import unittest
from pathlib import Path

from tool import screenshot_failure_report as report

TEST_PATH = "test/widgets/widget_screenshot_test.dart"
GOLDEN = "test/goldens/widgets/note_card.png"


class ScreenshotFailureReportTest(unittest.TestCase):
    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.root = Path(self._tmp.name)
        self.write(TEST_PATH, "void main() {}\n")

    def tearDown(self) -> None:
        self._tmp.cleanup()

    def write(self, relative: str, content: str) -> Path:
        path = self.root / relative
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8")
        return path

    def json_report(self) -> Path:
        test_url = (self.root / TEST_PATH).resolve().as_uri()
        events = [
            {
                "type": "testStart",
                "test": {
                    "id": 1,
                    "name": "NoteCardWidget yellow note matches baseline",
                    "url": "package:flutter_test/src/widget_tester.dart",
                    "line": 190,
                    "column": 5,
                    "root_url": test_url,
                    "root_line": 135,
                    "root_column": 5,
                },
            },
            {
                "type": "error",
                "testID": 1,
                "error": (
                    'Golden "test/goldens/widgets/note_card.png" does not match.\n'
                    "The pixels differ."
                ),
                "isFailure": True,
            },
            {"type": "testDone", "testID": 1, "result": "failure", "hidden": False},
        ]
        path = self.root / "screenshot-report.json"
        path.write_text(
            "\n".join(json.dumps(event) for event in events), encoding="utf-8"
        )
        return path

    def test_parse_report_maps_test_file_and_message(self) -> None:
        failures = report.parse_report(self.json_report(), self.root)
        self.assertEqual(len(failures), 1)
        failure = failures[0]
        self.assertEqual(
            failure.name, "NoteCardWidget yellow note matches baseline"
        )
        self.assertEqual(failure.path, TEST_PATH)
        self.assertEqual(failure.line, 135)
        self.assertIn('Golden "test/goldens/widgets/note_card.png"', failure.message)

    def test_parse_log_falls_back_to_golden_paths(self) -> None:
        log = self.write(
            "output.txt",
            '\x1b[31mGolden "test/goldens/widgets/note_card.png" '
            "does not match.\x1b[0m\n"
            "00:03 +4 -1: NoteCardWidget yellow note matches baseline [E]\n",
        )
        failures = report.parse_log(log, self.root)
        names = {failure.name for failure in failures}
        self.assertIn("Golden mismatch: note_card.png", names)
        self.assertIn("NoteCardWidget yellow note matches baseline", names)

    def test_parse_golden_log_reads_the_pixel_reason(self) -> None:
        log = self.write(
            "output.txt",
            'Golden "../goldens/widgets/note_card.png": Pixel test failed, '
            "image sizes do not match.\n",
        )
        self.assertEqual(
            report.parse_golden_log(log),
            [
                (
                    "../goldens/widgets/note_card.png",
                    "Pixel test failed, image sizes do not match.",
                )
            ],
        )

    def test_resolve_golden_uses_the_test_file_directory(self) -> None:
        self.assertEqual(
            report.resolve_golden(
                "../goldens/widgets/note_card.png", TEST_PATH
            ),
            GOLDEN,
        )

    def test_markdown_lists_golden_baselines_with_the_reason(self) -> None:
        markdown = report.render_markdown(
            [report.Failure("Note card", TEST_PATH, 135, "Test failed")],
            [],
            goldens=[
                (
                    "../goldens/widgets/note_card.png",
                    "Pixel test failed, image sizes do not match.",
                )
            ],
        )
        self.assertIn("### Golden baselines", markdown)
        self.assertIn("../goldens/widgets/note_card.png", markdown)
        self.assertIn("image sizes do not match", markdown)

    def test_find_diff_artifacts_only_reads_failures_directories(self) -> None:
        diff = "test/widgets/failures/note_card_testImage.png"
        self.write(diff, "png")
        self.write("test/widgets/not_a_failure.png", "png")
        self.assertEqual(report.find_diff_artifacts(self.root), [diff])

    def test_markdown_lists_failure_diff_and_fix_steps(self) -> None:
        failures = [
            report.Failure(
                name="NoteCardWidget yellow note matches baseline",
                path=TEST_PATH,
                line=135,
                message='Golden "test/goldens/widgets/note_card.png" does not match.',
            )
        ]
        diff = "test/widgets/failures/note_card_testImage.png"
        markdown = report.render_markdown(
            failures, [diff], "https://example.test/actions/artifacts"
        )
        self.assertIn("## ❌ Screenshot tests failed", markdown)
        self.assertIn("NoteCardWidget yellow note matches baseline", markdown)
        self.assertIn("test/widgets/widget_screenshot_test.dart:135", markdown)
        self.assertIn(diff, markdown)
        self.assertIn("https://example.test/actions/artifacts", markdown)
        self.assertIn("bash tool/run_screenshot_tests.sh --update", markdown)

    def test_markdown_escapes_table_cells(self) -> None:
        markdown = report.render_markdown(
            [report.Failure("a | b", "test/a.dart", 1, "x | y")], []
        )
        self.assertIn("a \\| b", markdown)
        self.assertIn("x \\| y", markdown)

    def test_annotations_point_at_the_test_file(self) -> None:
        annotations = report.annotations(
            [report.Failure("Note card", TEST_PATH, 135, "Golden mismatch")]
        )
        self.assertEqual(
            annotations,
            [
                f"::error file={TEST_PATH},line=135::Note card: Golden mismatch"
            ],
        )

    def test_cli_writes_the_step_summary_and_exits_zero(self) -> None:
        summary = self.root / "summary.md"
        result = subprocess.run(
            [
                "python3",
                str(Path(report.__file__).resolve()),
                "--report",
                str(self.json_report()),
                "--summary",
                str(summary),
                "--root",
                str(self.root),
            ],
            capture_output=True,
            text=True,
            check=False,
            env={**os.environ, "GITHUB_ACTIONS": "true"},
        )
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("## ❌ Screenshot tests failed", summary.read_text())
        self.assertIn("::error file=", result.stdout)

    def test_no_failures_renders_a_clean_report(self) -> None:
        markdown = report.render_markdown([], [])
        self.assertIn("No screenshot failures", markdown)


if __name__ == "__main__":
    unittest.main()
