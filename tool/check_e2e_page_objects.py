#!/usr/bin/env python3
"""Restrict raw e2e locator calls to page-object classes.

The device suite uses a Page Object model: every locator (`getByTestId`,
`getByRole`, `getByText`, `device.locator`, …) lives under `e2e/pages/`.
Tests and support modules compose page objects and assert through the typed
locators or action methods those objects expose, which keeps a semantics-id
change to one edit and stops suites from drifting into copy-based queries.

Usage:
    python3 tool/check_e2e_page_objects.py
    E2E_PAGE_OBJECT_CHECK_ROOT=/tmp/fixture python3 tool/check_e2e_page_objects.py
"""

from __future__ import annotations

import os
import re
import sys
from pathlib import Path

PAGES_DIR = "e2e/pages"

RAW_LOCATOR_PATTERNS = (
    re.compile(
        r"\bgetBy(?:TestId|Role|Label|Placeholder|Text|DisplayValue)\s*\("
    ),
    re.compile(r"\b(?:screen|device)\s*\.\s*locator\s*\("),
)

# Generated, installed and report output never belong to the source scan.
SKIPPED_DIRS = {"node_modules", ".e2e"}


def repository_root() -> Path:
    override = os.environ.get("E2E_PAGE_OBJECT_CHECK_ROOT")
    if override:
        return Path(override).resolve()
    return Path(__file__).resolve().parent.parent


def e2e_sources(root: Path) -> list[tuple[Path, str]]:
    """Every e2e TypeScript source outside the page-object directory."""
    e2e = root / "e2e"
    sources: list[tuple[Path, str]] = []
    for path in sorted(e2e.rglob("*.ts")):
        if any(part in SKIPPED_DIRS for part in path.parts):
            continue
        relative = path.relative_to(root).as_posix()
        if relative.startswith(f"{PAGES_DIR}/"):
            continue
        sources.append((path, relative))
    return sources


def is_comment(line: str) -> bool:
    stripped = line.lstrip()
    return (
        stripped.startswith("//")
        or stripped.startswith("*")
        or stripped.startswith("/*")
    )


def find_violations(root: Path) -> list[str]:
    violations: list[str] = []
    for path, relative in e2e_sources(root):
        try:
            lines = path.read_text(encoding="utf-8").splitlines()
        except OSError as error:
            violations.append(f"{relative}: cannot read file: {error}")
            continue

        for number, line in enumerate(lines, start=1):
            if is_comment(line):
                continue
            for pattern in RAW_LOCATOR_PATTERNS:
                match = pattern.search(line)
                if match is None:
                    continue
                call = match.group(0).removesuffix("(").strip()
                violations.append(
                    f"{relative}:{number}: raw locator `{call}`; move it "
                    f"into a page object under {PAGES_DIR}/."
                )
                break
    return violations


def main() -> int:
    root = repository_root()
    pages = root / PAGES_DIR
    if not pages.is_dir():
        print(
            f"::error::{PAGES_DIR}/ is missing; raw e2e locators have no "
            "allowed home.",
            file=sys.stderr,
        )
        return 1

    violations = find_violations(root)
    if violations:
        for violation in violations:
            print(f"::error::{violation}", file=sys.stderr)
        print(
            "E2E locators must live in page objects under "
            f"{PAGES_DIR}/; tests compose them instead of querying the screen.",
            file=sys.stderr,
        )
        return 1

    print("E2E locators are encapsulated in page objects under e2e/pages/.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
