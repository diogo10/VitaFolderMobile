#!/usr/bin/env python3
"""Fails a pull request when a UI/layout change skips screenshot testing.

Agents and contributors change widgets, views, screens, pages, theme tokens,
sand-kit components, fonts and image assets all the time. Every one of those
changes can move pixels, so the change must update or add a screenshot
(golden) test in the same pull request. This gate makes that rule executable:

  * a changed UI source file requires at least one changed screenshot test or
    golden PNG (``test/goldens/**/*.png``),
  * a newly added widget/view/screen/page must be referenced by a screenshot
    test, so "add screenshot testing" is not satisfied by updating an
    unrelated baseline,
  * a changed golden PNG must be rendered by a screenshot test, so an orphan
    baseline is not evidence either,
  * a changed test that renders a golden must carry the ``screenshot`` tag,
    otherwise the dedicated CI job would never run it.

The check compares the pull request's base commit with the working tree
(locally) or the checked-out head (CI):

    python3 tool/check_screenshot_coverage.py
    python3 tool/check_screenshot_coverage.py --base origin/main
    SCREENSHOT_GATE_BASE=<sha> python3 tool/check_screenshot_coverage.py

The CI job ``screenshot-guard`` runs it with the pull request base SHA. It
runs before the pixel comparison, so a pull request that forgot to update the
screenshots fails with an actionable message instead of a bare pixel diff.
"""

from __future__ import annotations

import argparse
import os
import posixpath
import re
import subprocess
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Sequence

ROOT = Path(__file__).resolve().parent.parent

SCREENSHOT_TAG = re.compile(r"@Tags\(\s*\[[^\]]*['\"]screenshot['\"][^\]]*\]")
GOLDEN_CALL = re.compile(r"\bmatchesGoldenFile\s*\(")
GOLDEN_LITERAL = re.compile(r"matchesGoldenFile\(\s*['\"]([^'\"]+)['\"]")
CLASS_DECL = re.compile(r"\bclass\s+([A-Z][A-Za-z0-9_]*)")
EXTENDS_DECL = re.compile(
    r"\bclass\s+([A-Z][A-Za-z0-9_]*)[^{;]*?\bextends\s+([A-Za-z0-9_<>, .?]+)"
)
WIDGET_BASE = re.compile(
    r"(?:StatelessWidget|StatefulWidget|HookWidget|ConsumerWidget|"
    r"ConsumerStatefulWidget|AnimatedWidget|InheritedWidget|RenderObjectWidget)$"
)
WIDGET_NAME = re.compile(
    r"(?:Widget|View|Screen|Page|Layout|Sheet|Dialog|Card|Tile|Header|Footer|"
    r"Banner|Field|Button)$"
)
ROOT_PACKAGE = re.compile(r"^name:\s*([A-Za-z_][A-Za-z0-9_]*)\s*$", re.MULTILINE)


@dataclass(frozen=True)
class Change:
    """One entry of ``git diff --name-status``."""

    status: str
    path: str
    old_path: str | None = None

    @property
    def added(self) -> bool:
        """Whether the path is new (a rename keeps the new path in ``path``)."""
        return self.status.startswith(("A", "R", "C"))


@dataclass(frozen=True)
class GateResult:
    """The verdict of the screenshot coverage gate."""

    ui_changes: tuple[str, ...]
    screenshot_changes: tuple[str, ...]
    uncovered_added: tuple[str, ...]
    missing_tags: tuple[str, ...]
    orphan_goldens: tuple[str, ...]
    failures: tuple[str, ...]

    @property
    def ok(self) -> bool:
        """Whether every UI change came with screenshot evidence."""
        return not self.failures


def read_text(root: Path, relative: str) -> str:
    """Returns a file's text, or an empty string when it cannot be read."""
    try:
        return (root / relative).read_text(encoding="utf-8")
    except OSError:
        return ""


def is_generated(relative: str) -> bool:
    """Returns whether a path is generated or is a DI/config entry point."""
    name = relative.rsplit("/", 1)[-1]
    return (
        "/generated/" in relative
        or name.endswith((".g.dart", ".freezed.dart"))
        or name.endswith("_service_locator.dart")
    )


def is_ui_source(relative: str) -> bool:
    """Returns whether a path can change what a screen renders.

    Kept deliberately broad: a missed layout change is worse than asking for a
    screenshot update on a widget-file refactor. Cubits, domain/application
    code, router tables and generated files stay out so the gate only fires on
    UI layers.
    """
    if relative.startswith("assets/fonts/") and relative.endswith(
        (".ttf", ".otf", ".woff", ".woff2")
    ):
        return True
    if relative.startswith("assets/images/"):
        return True
    if not relative.endswith(".dart"):
        return False
    if is_generated(relative):
        return False

    if relative.startswith("packages/"):
        if "/lib/" not in relative:
            return False
        source = relative.split("/lib/", 1)[1]
        return (
            (source.startswith("presentation/") and not source.startswith("presentation/cubit/"))
            or source.startswith("theme/")
            or source.startswith("widgets/")
        )

    if relative.startswith("lib/"):
        source = relative[len("lib/") :]
        return (
            source.startswith("presentation/")
            or source.startswith("theme/")
            or source.startswith("widgets/")
            or relative == "lib/app.dart"
        )

    return False


def is_screenshot_test_source(source: str) -> bool:
    """Returns whether a Dart test is part of the screenshot suite."""
    return bool(SCREENSHOT_TAG.search(source) or GOLDEN_CALL.search(source))


def is_screenshot_artifact(root: Path, relative: str) -> bool:
    """Returns whether a path is a screenshot test, baseline or harness."""
    if relative.startswith("test/goldens/") and relative.endswith(".png"):
        return True
    if relative == "test/flutter_test_config.dart":
        # Loads the bundled fonts before the suite; changing it moves pixels.
        return True
    if relative.startswith("test/") and relative.endswith(".dart"):
        return is_screenshot_test_source(read_text(root, relative))
    return False


def screenshot_test_files(root: Path) -> list[tuple[str, str]]:
    """Returns (relative path, source) for every screenshot test in the repo."""
    found: list[tuple[str, str]] = []
    test_dir = root / "test"
    if not test_dir.is_dir():
        return found
    for path in sorted(test_dir.rglob("*_test.dart")):
        relative = path.relative_to(root).as_posix()
        source = read_text(root, relative)
        if is_screenshot_test_source(source):
            found.append((relative, source))
    return found


def referenced_goldens(screenshot_tests: Sequence[tuple[str, str]]) -> set[str]:
    """Returns the golden paths passed to ``matchesGoldenFile`` in tests.

    Paths are normalised against the test file so a changed baseline must be
    one the suite actually renders; an orphan PNG is not screenshot evidence.
    """
    found: set[str] = set()
    for relative, source in screenshot_tests:
        for match in GOLDEN_LITERAL.finditer(source):
            golden = match.group(1)
            if golden.startswith("test/"):
                found.add(posixpath.normpath(golden))
            else:
                found.add(
                    posixpath.normpath(
                        posixpath.join(posixpath.dirname(relative), golden)
                    )
                )
    return found


def root_package_name(root: Path) -> str:
    """Returns the app package name from pubspec.yaml."""
    match = ROOT_PACKAGE.search(read_text(root, "pubspec.yaml"))
    return match.group(1) if match else "house_mira"


def package_uri(relative: str, root: Path) -> str | None:
    """Returns the package import URI for a production Dart file."""
    if relative.startswith("packages/") and "/lib/" in relative:
        package = relative.split("/", 2)[1]
        source = relative.split("/lib/", 1)[1]
        return f"package:{package}/{source}"
    if relative.startswith("lib/"):
        return f"package:{root_package_name(root)}/{relative[len('lib/') :]}"
    return None


def declared_widget_classes(source: str) -> list[str]:
    """Returns the public widget-like classes a Dart source declares."""
    names: list[str] = []
    for match in CLASS_DECL.finditer(source):
        name = match.group(1)
        if WIDGET_NAME.search(name):
            names.append(name)
    for match in EXTENDS_DECL.finditer(source):
        name = match.group(1)
        bases = match.group(2).split(" with ")[0].replace(" implements ", ",")
        if any(WIDGET_BASE.search(base.strip()) for base in bases.split(",")):
            names.append(name)
    return sorted(set(names))


def is_referenced_by_screenshot_test(
    root: Path,
    relative: str,
    screenshot_tests: Sequence[tuple[str, str]],
) -> bool:
    """Returns whether a source file is imported or named by a screenshot test."""
    uri = package_uri(relative, root)
    if uri is not None and any(uri in source for _, source in screenshot_tests):
        return True
    classes = declared_widget_classes(read_text(root, relative))
    for name in classes:
        pattern = re.compile(r"\b" + re.escape(name) + r"\b")
        if any(pattern.search(source) for _, source in screenshot_tests):
            return True
    return False


def parse_name_status(output: str) -> list[Change]:
    """Parses ``git diff --name-status`` output, including renames."""
    changes: list[Change] = []
    for line in output.splitlines():
        fields = line.split("\t")
        if len(fields) < 2:
            continue
        status = fields[0]
        if status.startswith(("R", "C")) and len(fields) >= 3:
            changes.append(Change(status, fields[2], fields[1]))
        else:
            changes.append(Change(status, fields[1]))
    return changes


def changed_files(root: Path, base: str, head: str | None = None) -> list[Change]:
    """Returns the files changed between the base commit and the head/worktree."""
    command = ["git", "diff", "--name-status", "-M", base]
    if head:
        command.append(head)
    completed = subprocess.run(
        command,
        cwd=root,
        capture_output=True,
        text=True,
        check=False,
    )
    if completed.returncode != 0:
        raise RuntimeError(completed.stderr.strip() or "git diff failed")
    changes = parse_name_status(completed.stdout)
    if head is None:
        untracked = subprocess.run(
            ["git", "ls-files", "--others", "--exclude-standard"],
            cwd=root,
            capture_output=True,
            text=True,
            check=False,
        )
        known = {change.path for change in changes}
        for line in untracked.stdout.splitlines():
            if line and line not in known:
                changes.append(Change("A", line))
    return changes


def evaluate(root: Path, changes: Sequence[Change]) -> GateResult:
    """Applies the screenshot rules to a list of changed files."""
    present = [change for change in changes if not change.status.startswith("D")]
    ui_changes = [change.path for change in present if is_ui_source(change.path)]
    screenshot_changes = [
        change.path
        for change in present
        if is_screenshot_artifact(root, change.path)
    ]

    failures: list[str] = []
    if ui_changes and not screenshot_changes:
        failures.append(
            "UI/layout files changed without a screenshot test update: "
            + ", ".join(ui_changes)
        )

    screenshot_tests = screenshot_test_files(root)
    uncovered_added: list[str] = []
    for change in present:
        if not (change.added and is_ui_source(change.path)):
            continue
        if not declared_widget_classes(read_text(root, change.path)):
            continue
        if not is_referenced_by_screenshot_test(root, change.path, screenshot_tests):
            uncovered_added.append(change.path)
            failures.append(
                "New widget/view/screen has no screenshot test: " + change.path
            )

    missing_tags: list[str] = []
    for change in present:
        if not (change.path.startswith("test/") and change.path.endswith(".dart")):
            continue
        source = read_text(root, change.path)
        if GOLDEN_CALL.search(source) and not SCREENSHOT_TAG.search(source):
            missing_tags.append(change.path)
            failures.append(
                "Golden test is not tagged screenshot (CI would skip it): "
                + change.path
            )

    rendered_goldens = referenced_goldens(screenshot_tests)
    orphan_goldens: list[str] = []
    for path in screenshot_changes:
        if not (path.startswith("test/goldens/") and path.endswith(".png")):
            continue
        if path not in rendered_goldens:
            orphan_goldens.append(path)
            failures.append(
                "Golden PNG is not referenced by any screenshot test: " + path
            )

    return GateResult(
        ui_changes=tuple(ui_changes),
        screenshot_changes=tuple(screenshot_changes),
        uncovered_added=tuple(uncovered_added),
        missing_tags=tuple(missing_tags),
        orphan_goldens=tuple(orphan_goldens),
        failures=tuple(failures),
    )


def resolve_default_base(root: Path) -> str | None:
    """Returns the branch point with main, so a local run needs no arguments.

    The merge base (rather than the moving origin/main tip) keeps UI changes
    that landed on main after this branch started out of the local diff. When
    there is no merge base (e.g. an unrelated history), the ref itself is used.
    """
    for ref in ("origin/main", "main"):
        completed = subprocess.run(
            ["git", "rev-parse", "--verify", "--quiet", ref],
            cwd=root,
            capture_output=True,
            text=True,
            check=False,
        )
        if completed.returncode != 0:
            continue
        merge_base = subprocess.run(
            ["git", "merge-base", ref, "HEAD"],
            cwd=root,
            capture_output=True,
            text=True,
            check=False,
        )
        if merge_base.returncode == 0 and merge_base.stdout.strip():
            return merge_base.stdout.strip()
        return ref
    return None


def explain() -> str:
    """Returns the actionable footer printed with a failed gate."""
    return "\n".join(
        [
            "",
            "Screenshot gate: every widget, view, screen, page, theme token,",
            "sand-kit component, font or image change must update or add",
            "screenshot testing in the same pull request.",
            "",
            "1. Add or update a testWidgets(...) with matchesGoldenFile(...)",
            "   under test/ and tag it @Tags(['screenshot']).",
            "2. Regenerate the baselines on Linux with the Flutter version from",
            "   .fvmrc:",
            "       bash tool/run_screenshot_tests.sh --update",
            "3. Inspect every changed PNG under test/goldens/ and commit it with",
            "   the code change.",
            "4. Run the gate and the suite before pushing:",
            "       python3 tool/check_screenshot_coverage.py",
            "       bash tool/run_screenshot_tests.sh",
            "",
            "Details: .agents/references/testing.md#screenshot-gate",
        ]
    )


def build_parser() -> argparse.ArgumentParser:
    """Builds the command line parser."""
    parser = argparse.ArgumentParser(
        description=__doc__,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )
    parser.add_argument(
        "--base",
        default=os.environ.get("SCREENSHOT_GATE_BASE")
        or os.environ.get("SCREENSHOT_GATE_BASE_SHA"),
        help=(
            "Git commit or ref to compare against. Defaults to "
            "SCREENSHOT_GATE_BASE/SCREENSHOT_GATE_BASE_SHA, then origin/main."
        ),
    )
    parser.add_argument(
        "--head",
        default=None,
        help="Git commit to inspect (defaults to the working tree).",
    )
    parser.add_argument(
        "--root",
        default=os.environ.get("SCREENSHOT_GATE_ROOT", str(ROOT)),
        help="Repository root (defaults to the checkout containing this script).",
    )
    return parser


def main(argv: Sequence[str] | None = None) -> int:
    """Runs the gate and returns the process exit code."""
    args = build_parser().parse_args(argv)
    root = Path(args.root).resolve()
    base = args.base or resolve_default_base(root)
    if not base:
        print(
            "Screenshot gate skipped: no base ref. Pass --base <commit> or set "
            "SCREENSHOT_GATE_BASE."
        )
        return 0
    try:
        changes = changed_files(root, base, args.head)
    except RuntimeError as error:
        print(f"::error::Screenshot gate could not diff against {base}: {error}")
        return 1

    result = evaluate(root, changes)
    if result.ok:
        print(
            "Screenshot gate holds: %d UI change(s) and %d screenshot "
            "artifact(s) updated."
            % (len(result.ui_changes), len(result.screenshot_changes))
        )
        return 0

    for failure in result.failures:
        print("::error::" + failure)
    print(
        "%d screenshot-gate violation(s) against %s:" % (len(result.failures), base)
    )
    for failure in result.failures:
        print("  - " + failure)
    print(explain())
    return 1


if __name__ == "__main__":
    sys.exit(main())
