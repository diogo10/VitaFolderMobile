"""Fixture tests for tool/check_e2e_page_objects.py.

Run: python3 -m unittest tool.test_check_e2e_page_objects -v
"""

from __future__ import annotations

import os
import subprocess
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parent / "check_e2e_page_objects.py"


class CheckE2ePageObjectsTest(unittest.TestCase):
    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.root = Path(self._tmp.name)
        self.write("e2e/pages/base_page.ts", "export class BasePage {}\n")
        self.write(
            "e2e/support/naming.ts",
            "export const RUN_PREFIX = 'e2e-test-';\n",
        )

    def tearDown(self) -> None:
        self._tmp.cleanup()

    def write(self, relative: str, content: str) -> None:
        path = self.root / relative
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8")

    def run_check(self) -> subprocess.CompletedProcess[str]:
        environment = {
            **os.environ,
            "E2E_PAGE_OBJECT_CHECK_ROOT": str(self.root),
        }
        return subprocess.run(
            ["python3", str(SCRIPT)],
            cwd=self.root,
            env=environment,
            text=True,
            capture_output=True,
            check=False,
        )

    def test_page_objects_may_call_raw_locators(self) -> None:
        self.write(
            "e2e/pages/onboarding_page.ts",
            "export class OnboardingPage {\n"
            "  readonly slide = this.screen.getByTestId('onboarding-slide-1');\n"
            "  readonly next = this.screen.getByRole('button', /^Next/);\n"
            "}\n",
        )
        self.write(
            "e2e/tests/onboarding.e2e.ts",
            "const pages = createPages(fixtures);\n"
            "await pages.onboarding.skipToLastSlide();\n",
        )

        result = self.run_check()

        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("encapsulated in page objects", result.stdout)

    def test_raw_locator_in_a_test_fails_with_its_location(self) -> None:
        self.write(
            "e2e/tests/notes.e2e.ts",
            "test('create', async ({ screen }) => {\n"
            "  await screen.getByTestId('notes-add-button').tap();\n"
            "});\n",
        )

        result = self.run_check()

        self.assertEqual(result.returncode, 1)
        self.assertIn("e2e/tests/notes.e2e.ts:2", result.stderr)
        self.assertIn("getByTestId", result.stderr)
        self.assertIn("e2e/pages/", result.stderr)

    def test_raw_role_query_in_support_fails(self) -> None:
        self.write(
            "e2e/support/helpers.ts",
            "export const card = (screen: Screen, title: string) =>\n"
            "  screen.getByRole('button', { name: title });\n",
        )

        result = self.run_check()

        self.assertEqual(result.returncode, 1)
        self.assertIn("e2e/support/helpers.ts:2", result.stderr)
        self.assertIn("getByRole", result.stderr)

    def test_device_locator_outside_pages_fails(self) -> None:
        self.write(
            "e2e/tests/reminders.e2e.ts",
            "const card = device.locator('id=reminder-card-1');\n",
        )

        result = self.run_check()

        self.assertEqual(result.returncode, 1)
        self.assertIn("device.locator", result.stderr)

    def test_comment_only_lines_are_ignored(self) -> None:
        self.write(
            "e2e/tests/clean.e2e.ts",
            "// Never call screen.getByTestId from a test.\n"
            " * Old note: device.locator('id=x') lived here.\n"
            "const pages = createPages(fixtures);\n",
        )

        result = self.run_check()

        self.assertEqual(result.returncode, 0, result.stderr)

    def test_missing_pages_directory_fails(self) -> None:
        (self.root / "e2e/pages/base_page.ts").unlink()
        (self.root / "e2e/pages").rmdir()

        result = self.run_check()

        self.assertEqual(result.returncode, 1)
        self.assertIn("e2e/pages/ is missing", result.stderr)


if __name__ == "__main__":
    unittest.main()
