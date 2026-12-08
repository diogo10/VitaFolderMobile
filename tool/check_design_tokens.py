#!/usr/bin/env python3
"""Guards the DESIGN.md token contract.

`DESIGN.md` mirrors the Dart tokens. This check keeps the mirror honest by
failing when production UI code bypasses them:

  1. no raw `Color(0x...)` literals (the palette files are the only home),
  2. no named `Colors.*` (except `Colors.transparent`),
  3. no numeric `BorderRadius.circular(N)` / `Radius.circular(N)`,
  4. no numeric `fontSize:`,
  5. no literal `fontFamily: '...'` (Figtree/Outfit live in AppConstants),
  6. layout gaps stay on the 2px ladder (only 1px is allowed as an odd value).

Usage:
    python3 tool/check_design_tokens.py
    DESIGN_TOKEN_CHECK_ROOT=/tmp/fixture python3 tool/check_design_tokens.py
"""

import os
import re
import sys
from pathlib import Path

ROOT = Path(
    os.environ.get(
        "DESIGN_TOKEN_CHECK_ROOT",
        Path(__file__).resolve().parent.parent,
    )
)

# The only files allowed to spell colors out.
PALETTE_FILES = {
    "packages/house_mira_core/lib/theme/sand_palette.dart",
    "packages/house_mira_notes/lib/presentation/utils/note_color_palette.dart",
}

RAW_HEX = re.compile(r"\bColor\(0x[0-9A-Fa-f]+")
NAMED_COLOR = re.compile(r"\bColors\.([A-Za-z_][A-Za-z0-9_]*)")
NUMERIC_RADIUS = re.compile(r"\b(BorderRadius|Radius)\.circular\(\s*\d")
NUMERIC_FONT_SIZE = re.compile(r"\bfontSize:\s*\d")
LITERAL_FONT_FAMILY = re.compile(r"\bfontFamily:\s*['\"]")

SIMPLE_SPACING = (
    re.compile(r"SizedBox\((?:height|width):\s*(\d+)\b"),
    re.compile(r"SizedBox\.square\([^)]*\bdimension:\s*(\d+)\b"),
    re.compile(r"EdgeInsets\.all\(\s*(\d+)\s*\)"),
    re.compile(r"\b(?:spacing|runSpacing):\s*(\d+)\b"),
)

# Calls whose arguments are layout values: EdgeInsets.symmetric(...) and
# friends are read with balanced parentheses so multi-line calls and nested
# builders are handled.
EDGE_CALLS = ("EdgeInsets.symmetric", "EdgeInsets.only", "EdgeInsets.fromLTRB")
POSITIONED_CALL = "Positioned("
EDGE_ARGUMENT = re.compile(
    r"\b(?:horizontal|vertical|left|right|top|bottom):\s*(\d+)\b"
)

PRODUCTION_DIRS = ("lib", "packages")


def production_files():
    """Yield every production Dart file with its repo-relative path."""
    found = []
    lib = ROOT / "lib"
    if lib.is_dir():
        found.extend(lib.rglob("*.dart"))
    packages = ROOT / "packages"
    if packages.is_dir():
        for package in sorted(packages.iterdir()):
            lib_dir = package / "lib"
            if lib_dir.is_dir():
                found.extend(lib_dir.rglob("*.dart"))
    for path in sorted(found):
        yield path, path.relative_to(ROOT).as_posix()


def balanced_arguments(source, call):
    """Yield (start, inner) for every `<call>(...)` with balanced parens."""
    start = 0
    while True:
        index = source.find(call, start)
        if index == -1:
            return
        position = index + len(call)
        depth = 1
        while position < len(source) and depth:
            if source[position] == "(":
                depth += 1
            elif source[position] == ")":
                depth -= 1
            position += 1
        yield index, source[index + len(call) : position - 1]
        start = position


def line_of(source, offset):
    return source.count("\n", 0, offset) + 1


def off_ladder(values):
    return [value for value in values if value % 2 == 1 and value != 1]


def spacing_violations(source):
    """Return (line, value) pairs for off-ladder layout values."""
    found = []
    for pattern in SIMPLE_SPACING:
        for match in pattern.finditer(source):
            found.append((line_of(source, match.start()), int(match.group(1))))
    for call in EDGE_CALLS + (POSITIONED_CALL,):
        for start, inner in balanced_arguments(source, call):
            line = line_of(source, start)
            for match in EDGE_ARGUMENT.finditer(inner):
                found.append((line, int(match.group(1))))
    return [(line, value) for line, value in found if value % 2 == 1 and value != 1]


def main():
    failures = []

    for path, rel in production_files():
        if rel in PALETTE_FILES:
            continue
        try:
            lines = path.read_text(encoding="utf-8").splitlines()
        except OSError as error:  # pragma: no cover - unreadable source
            failures.append("%s: cannot read (%s)" % (rel, error))
            continue

        source = "\n".join(lines)

        for number, line in enumerate(lines, start=1):
            if line.strip().startswith("//"):
                continue

            if RAW_HEX.search(line):
                failures.append(
                    "%s:%d: raw color literal. Use a SandPalette, StatusColors, "
                    "AccentColors, RoleColors or ReminderTypeColors token "
                    "(see DESIGN.md -> Colors)." % (rel, number)
                )

            for match in NAMED_COLOR.finditer(line):
                if match.group(1) != "transparent":
                    failures.append(
                        "%s:%d: Colors.%s bypasses the sand palette. Use a "
                        "token from sand_palette.dart." % (rel, number, match.group(1))
                    )

            if NUMERIC_RADIUS.search(line):
                failures.append(
                    "%s:%d: numeric border radius. Use AppConstants.radiusXS.."
                    "radiusFull (see DESIGN.md -> Shapes)." % (rel, number)
                )

            if NUMERIC_FONT_SIZE.search(line):
                failures.append(
                    "%s:%d: numeric fontSize. Use an AppConstants.fontSize* "
                    "token (see DESIGN.md -> Typography)." % (rel, number)
                )

            if LITERAL_FONT_FAMILY.search(line):
                failures.append(
                    "%s:%d: literal fontFamily. Use AppConstants.fontFamily or "
                    "AppConstants.fontFamilyDisplay." % (rel, number)
                )

        for line_number, value in spacing_violations(source):
            failures.append(
                "%s:%d: %dpx is off the 2px layout ladder. Use an even value "
                "(1px is reserved for hairlines)." % (rel, line_number, value)
            )

    if failures:
        for failure in failures:
            print("::error::" + failure)
        print("%d design-token violation(s)." % len(failures))
        return 1

    print(
        "Design tokens hold: colors, radii, type and layout only use DESIGN.md tokens."
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
