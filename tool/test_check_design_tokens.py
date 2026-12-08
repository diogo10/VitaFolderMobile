"""Fixture tests for tool/check_design_tokens.py.

Run: python3 -m unittest tool.test_check_design_tokens -v
"""

import os
import subprocess
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parent / "check_design_tokens.py"

CLEAN = """import 'package:house_mira_core/theme/sand_palette.dart';

const color = SandPalette.sand500;
const size = 16;
final padding = EdgeInsets.all(16);
final box = SizedBox(height: 24);
final radius = BorderRadius.circular(AppConstants.radiusLG);
const text = TextStyle(
  fontSize: AppConstants.fontSizeBodyMedium,
  fontFamily: AppConstants.fontFamily,
  color: Colors.transparent,
);
"""


class CheckDesignTokensTest(unittest.TestCase):
    def setUp(self) -> None:
        self._tmp = tempfile.TemporaryDirectory()
        self.root = Path(self._tmp.name)

    def tearDown(self) -> None:
        self._tmp.cleanup()

    def write(self, rel: str, content: str) -> None:
        path = self.root / rel
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(content, encoding="utf-8")

    def run_check(self):
        return subprocess.run(
            ["python3", str(SCRIPT)],
            env={**os.environ, "DESIGN_TOKEN_CHECK_ROOT": str(self.root)},
            capture_output=True,
            text=True,
            check=False,
        )

    def test_clean_file_passes(self) -> None:
        self.write("lib/feature.dart", CLEAN)
        result = self.run_check()
        self.assertEqual(result.returncode, 0, result.stdout)

    def test_palette_file_may_spell_colors_out(self) -> None:
        self.write(
            "packages/house_mira_core/lib/theme/sand_palette.dart",
            "const sand = Color(0xFF8B7355);\n",
        )
        result = self.run_check()
        self.assertEqual(result.returncode, 0, result.stdout)

    def test_raw_hex_fails(self) -> None:
        self.write("lib/feature.dart", "const color = Color(0xFF8B7355);\n")
        result = self.run_check()
        self.assertEqual(result.returncode, 1)
        self.assertIn("raw color literal", result.stdout)

    def test_named_material_color_fails(self) -> None:
        self.write("lib/feature.dart", "const color = Colors.white;\n")
        result = self.run_check()
        self.assertEqual(result.returncode, 1)
        self.assertIn("Colors.white", result.stdout)

    def test_numeric_radius_fails(self) -> None:
        self.write("lib/feature.dart", "final radius = BorderRadius.circular(18);\n")
        result = self.run_check()
        self.assertEqual(result.returncode, 1)
        self.assertIn("numeric border radius", result.stdout)

    def test_numeric_font_size_fails(self) -> None:
        self.write("lib/feature.dart", "const text = TextStyle(fontSize: 13);\n")
        result = self.run_check()
        self.assertEqual(result.returncode, 1)
        self.assertIn("numeric fontSize", result.stdout)

    def test_literal_font_family_fails(self) -> None:
        self.write(
            "lib/feature.dart", "const text = TextStyle(fontFamily: 'Outfit');\n"
        )
        result = self.run_check()
        self.assertEqual(result.returncode, 1)
        self.assertIn("literal fontFamily", result.stdout)

    def test_odd_gap_fails(self) -> None:
        self.write("lib/feature.dart", "final gap = SizedBox(height: 7);\n")
        result = self.run_check()
        self.assertEqual(result.returncode, 1)
        self.assertIn("off the 2px layout ladder", result.stdout)

    def test_hairline_gap_passes(self) -> None:
        self.write("lib/feature.dart", "final line = SizedBox(height: 1);\n")
        result = self.run_check()
        self.assertEqual(result.returncode, 0, result.stdout)

    def test_multiline_edge_insets_are_checked(self) -> None:
        self.write(
            "lib/feature.dart",
            "final padding = EdgeInsets.symmetric(\n"
            "  horizontal: 7,\n"
            "  vertical: 3,\n"
            ");\n",
        )
        result = self.run_check()
        self.assertEqual(result.returncode, 1)
        self.assertIn("off the 2px layout ladder", result.stdout)

    def test_tests_are_out_of_scope(self) -> None:
        self.write("test/feature_test.dart", "const color = Color(0xFF8B7355);\n")
        result = self.run_check()
        self.assertEqual(result.returncode, 0, result.stdout)


if __name__ == "__main__":
    unittest.main()
