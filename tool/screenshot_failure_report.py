#!/usr/bin/env python3
"""Turns a failed screenshot run into a readable CI report.

`tool/run_screenshot_tests.sh` can write the Flutter test JSON reporter stream
(`SCREENSHOT_REPORT_JSON`) and tee the human-readable log. When the suite
fails, this script:

  * lists every failing test with its file and line,
  * lists the `failures/**` PNGs Flutter wrote (master, test, isolated diff and
    masked diff),
  * writes a Markdown report to the GitHub step summary, and
  * emits `::error file=...,line=...::` annotations so the pull request shows
    the failure on the changed test file instead of only a red job.

It is a reporting step: it exits 0 even when tests failed. The CI job fails in
a following step, after the report and artifacts have been published.

Usage:
    python3 tool/screenshot_failure_report.py \
        --report "$RUNNER_TEMP/screenshot-report.json" \
        --log "$RUNNER_TEMP/screenshot-output.txt" \
        --summary "$GITHUB_STEP_SUMMARY"
"""

from __future__ import annotations

import argparse
import json
import os
import posixpath
import re
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Sequence
from urllib.parse import unquote, urlparse

ROOT = Path(__file__).resolve().parent.parent

ANSI = re.compile(r"\x1b\[[0-9;]*[A-Za-z]")
GOLDEN_MISMATCH = re.compile(r'Golden\s+"([^"]+)"[^\n]*?does not match[^\n]*')
GOLDEN_REASON = re.compile(r'Golden\s+"([^"]+)"\s*:\s*([^\n]+)')
FAILED_TEST_LINE = re.compile(r"^\d\d:\d\d\s+\+\d+(?:\s+-\d+)?: (.*?) \[E\]$", re.MULTILINE)


@dataclass(frozen=True)
class Failure:
    """One failing screenshot test."""

    name: str
    path: str = ""
    line: int | None = None
    message: str = ""


def clean(text: str) -> str:
    """Strips ANSI escapes and normalises whitespace."""
    return " ".join(ANSI.sub("", text or "").split())


def relative_path(root: Path, candidate: str) -> str:
    """Returns a repo-relative path for a test URL or absolute path."""
    raw = candidate
    if candidate.startswith("file:"):
        raw = unquote(urlparse(candidate).path)
    path = Path(raw)
    try:
        return path.resolve().relative_to(root.resolve()).as_posix()
    except (OSError, ValueError):
        return raw.replace("\\", "/")


def resolve_golden(golden: str, test_path: str) -> str:
    """Resolves a golden path reported relative to the test file."""
    if test_path and not golden.startswith(("/", "test/")):
        joined = posixpath.normpath(
            posixpath.join(posixpath.dirname(test_path), golden)
        )
        if joined.startswith("test/"):
            return joined
    return golden


def parse_report(report_path: Path, root: Path) -> list[Failure]:
    """Reads the Flutter JSON reporter stream and returns failing tests."""
    if not report_path.is_file():
        return []
    tests: dict[int, dict[str, object]] = {}
    errors: dict[int, list[str]] = {}
    failures: dict[tuple[str, str, int | None], Failure] = {}
    try:
        lines = report_path.read_text(encoding="utf-8").splitlines()
    except OSError:
        return []
    for line in lines:
        try:
            event = json.loads(line)
        except json.JSONDecodeError:
            continue
        kind = event.get("type")
        if kind == "testStart":
            test = event.get("test") or {}
            if isinstance(test, dict) and isinstance(test.get("id"), int):
                tests[test["id"]] = test
        elif kind == "error":
            test_id = event.get("testID")
            if isinstance(test_id, int):
                errors.setdefault(test_id, []).append(str(event.get("error") or ""))
        elif kind == "testDone":
            test_id = event.get("testID")
            if not isinstance(test_id, int):
                continue
            if event.get("hidden") or event.get("result") not in ("failure", "error"):
                continue
            test = tests.get(test_id, {})
            name = clean(str(test.get("name") or "screenshot test"))
            # `url` points at widget_tester.dart; `root_url`/`root_line` are
            # the `testWidgets(...)` call site in the actual test file.
            path = relative_path(
                root,
                str(test.get("root_url") or test.get("url") or ""),
            )
            line_number = test.get("root_line")
            if not isinstance(line_number, int):
                line_number = test.get("line")
            line = line_number if isinstance(line_number, int) else None
            message = clean(errors.get(test_id, [""])[0])
            failures[(name, path, line)] = Failure(name, path, line, message)

    # Some Flutter versions report the error after testDone; keep those too.
    for test_id, messages in errors.items():
        test = tests.get(test_id)
        if not test:
            continue
        line_number = test.get("root_line")
        if not isinstance(line_number, int):
            line_number = test.get("line")
        key = (
            clean(str(test.get("name") or "screenshot test")),
            relative_path(
                root,
                str(test.get("root_url") or test.get("url") or ""),
            ),
            line_number if isinstance(line_number, int) else None,
        )
        if key not in failures:
            failures[key] = Failure(key[0], key[1], key[2], clean(messages[0]))
    return sorted(failures.values(), key=lambda failure: (failure.path, failure.line or 0))


def golden_mismatches_from_text(text: str) -> list[tuple[str, str]]:
    """Returns (golden path, difference) pairs from a test log."""
    found: dict[str, str] = {}
    for match in GOLDEN_REASON.finditer(text):
        found[match.group(1)] = clean(match.group(2))
    for match in GOLDEN_MISMATCH.finditer(text):
        found.setdefault(match.group(1), clean(match.group(0)))
    return sorted(found.items())


def parse_golden_log(log_path: Path) -> list[tuple[str, str]]:
    """Returns the golden baselines that mismatched, with their reason."""
    if not log_path.is_file():
        return []
    try:
        text = ANSI.sub("", log_path.read_text(encoding="utf-8"))
    except OSError:
        return []
    return golden_mismatches_from_text(text)


def parse_log(log_path: Path, root: Path) -> list[Failure]:
    """Falls back to the human-readable log when the JSON report is missing."""
    if not log_path.is_file():
        return []
    try:
        text = ANSI.sub("", log_path.read_text(encoding="utf-8"))
    except OSError:
        return []
    failures: dict[tuple[str, str], Failure] = {}
    for golden, reason in golden_mismatches_from_text(text):
        failures[(golden, "")] = Failure(
            name=f"Golden mismatch: {Path(golden).name}",
            path=golden,
            message=reason,
        )
    for match in FAILED_TEST_LINE.finditer(text):
        name = clean(match.group(1))
        failures[(name, "-")] = Failure(name=name, message="test failed")
    return sorted(failures.values(), key=lambda failure: failure.name)


def find_diff_artifacts(root: Path) -> list[str]:
    """Returns the `failures/**` PNGs Flutter wrote during the run."""
    test_dir = root / "test"
    if not test_dir.is_dir():
        return []
    found = []
    for path in test_dir.rglob("*.png"):
        relative = path.relative_to(root).as_posix()
        if "/failures/" in relative:
            found.append(relative)
    return sorted(found)


def escape_cell(text: str, limit: int = 160) -> str:
    """Escapes a value for a Markdown table cell."""
    value = clean(text).replace("|", "\\|")
    if len(value) > limit:
        value = value[: limit - 1].rstrip() + "…"
    return value or "—"


def render_markdown(
    failures: Sequence[Failure],
    diffs: Sequence[str],
    artifact_url: str | None = None,
    goldens: Sequence[tuple[str, str]] = (),
) -> str:
    """Returns the step-summary Markdown for a screenshot failure."""
    lines: list[str] = ["## ❌ Screenshot tests failed", ""]
    if not failures and not diffs and not goldens:
        return "## ✅ No screenshot failures were reported.\n"

    if failures:
        lines.append(
            f"**{len(failures)}** screenshot test(s) failed. The rendered widget "
            "no longer matches its baseline under `test/goldens/`."
        )
        lines.append("")
        lines.extend(
            [
                "| Test | File | Difference |",
                "| --- | --- | --- |",
            ]
        )
        for failure in failures:
            location = failure.path or "unknown file"
            if failure.line:
                location = f"{location}:{failure.line}"
            lines.append(
                "| %s | %s | %s |"
                % (
                    escape_cell(failure.name),
                    escape_cell(location),
                    escape_cell(failure.message),
                )
            )
        lines.append("")
    if goldens:
        lines.extend(
            [
                "### Golden baselines",
                "",
                "| Golden | Difference |",
                "| --- | --- |",
            ]
        )
        lines.extend(
            "| %s | %s |" % (escape_cell(golden), escape_cell(reason))
            for golden, reason in goldens
        )
        lines.append("")
    if artifact_url:
        lines.append(
            "The diff images (master, test and isolated diff per failure) are "
            "in the `screenshot-failures` artifact: "
            f"[download]({artifact_url})."
        )
        lines.append("")
    if diffs:
        lines.extend(
            [
                f"<details><summary>Diff images ({len(diffs)})</summary>",
                "",
            ]
        )
        lines.extend(f"- `{path}`" for path in diffs)
        lines.extend(["", "</details>", ""])
    lines.extend(
        [
            "### How to fix",
            "",
            "1. Open the diff artifact and inspect which widget or screen moved.",
            "2. If the change is intended, regenerate the baselines on Linux with",
            "   the Flutter version from `.fvmrc`:",
            "   `bash tool/run_screenshot_tests.sh --update`",
            "3. Review every changed PNG under `test/goldens/` and commit it with",
            "   the widget code in this pull request.",
            "4. If the change is unintended, fix the widget and rerun",
            "   `bash tool/run_screenshot_tests.sh`.",
            "",
            "See `.agents/references/testing.md#screenshot-gate`.",
        ]
    )
    return "\n".join(lines) + "\n"


def annotations(failures: Sequence[Failure]) -> list[str]:
    """Returns GitHub Actions error annotations for the failing tests."""
    found = []
    for failure in failures:
        message = failure.name
        if failure.message:
            message += ": " + failure.message
        location = ""
        if failure.path:
            location = " file=" + failure.path
            if failure.line:
                location += ",line=" + str(failure.line)
        found.append(f"::error{location}::{message}")
    return found


def write_summary(path: str | None, markdown: str) -> None:
    """Appends the report to a GitHub step-summary file."""
    if not path:
        return
    try:
        with open(path, "a", encoding="utf-8") as summary:
            summary.write(markdown + "\n")
    except OSError as error:
        print(f"::warning::Could not write the screenshot summary: {error}")


def build_parser() -> argparse.ArgumentParser:
    """Builds the command line parser."""
    parser = argparse.ArgumentParser(
        description=__doc__,
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )
    parser.add_argument(
        "--report",
        default=os.environ.get("SCREENSHOT_REPORT_JSON", ""),
        help="Flutter JSON reporter file. Defaults to SCREENSHOT_REPORT_JSON.",
    )
    parser.add_argument(
        "--log",
        default=os.environ.get("SCREENSHOT_LOG", ""),
        help="Human-readable test log used as a fallback. Defaults to SCREENSHOT_LOG.",
    )
    parser.add_argument(
        "--summary",
        default=os.environ.get("GITHUB_STEP_SUMMARY", ""),
        help="Markdown file to append to. Defaults to GITHUB_STEP_SUMMARY.",
    )
    parser.add_argument(
        "--artifact-url",
        default=os.environ.get("SCREENSHOT_ARTIFACT_URL", ""),
        help="Link to the uploaded diff artifact. Defaults to SCREENSHOT_ARTIFACT_URL.",
    )
    parser.add_argument(
        "--root",
        default=os.environ.get("SCREENSHOT_REPORT_ROOT", str(ROOT)),
        help="Repository root (defaults to the checkout containing this script).",
    )
    return parser


def main(argv: Sequence[str] | None = None) -> int:
    """Runs the report and always exits 0 (the CI job fails afterwards)."""
    args = build_parser().parse_args(argv)
    root = Path(args.root).resolve()
    report_path = Path(args.report) if args.report else None
    log_path = Path(args.log) if args.log else None
    failures = parse_report(report_path, root) if report_path else []
    if not failures and log_path:
        failures = parse_log(log_path, root)
    goldens = parse_golden_log(log_path) if log_path else []
    if failures and len(failures) == 1:
        # Resolve paths like ../goldens/widgets/note_card.png against the test
        # file, and show the repo path in the report.
        goldens = [
            (resolve_golden(golden, failures[0].path), reason)
            for golden, reason in goldens
        ]
    if len(failures) == 1 and len(goldens) == 1:
        # The JSON error event is generic ("Test failed. See exception logs
        # above."); replace it with the actual golden path and pixel reason.
        golden, reason = goldens[0]
        failures = [
            Failure(failures[0].name, failures[0].path, failures[0].line, f"{golden}: {reason}")
        ]
    diffs = find_diff_artifacts(root)
    markdown = render_markdown(
        failures,
        diffs,
        args.artifact_url or None,
        goldens,
    )
    print(markdown)
    write_summary(args.summary or None, markdown)
    if os.environ.get("GITHUB_ACTIONS") == "true":
        for annotation in annotations(failures):
            print(annotation)
    return 0


if __name__ == "__main__":
    sys.exit(main())
