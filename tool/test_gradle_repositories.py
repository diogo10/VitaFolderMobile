"""Guards the Android repository setup against Maven Central rate limits.

Maven Central answers `429 Too Many Requests` to shared CI runner IPs when many
builds start at the same time, and the Gradle Plugin Portal redirects Kotlin
artifact lookups to it, so a build fails even when the portal itself is healthy.
That failed the `build-budgets` job in CI.

Every Gradle build in this repo therefore lists Google's Maven Central mirror
before the origin. The mirror is only useful if it is consulted first, and the
init script only helps if CI installs it before an Android build, so both are
asserted here.
"""

from __future__ import annotations

import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MIRROR_URL = "https://maven-central.storage-download.googleapis.com/maven2/"
# The init script declares the URL once and references it by name.
MIRROR_REFERENCE = "mavenCentralMirror"

GRADLE_FILES = (
    Path("tool/gradle/flutter-tools-repositories.init.gradle.kts"),
    Path("android/settings.gradle.kts"),
    Path("android/build.gradle.kts"),
)

INIT_SCRIPT = "tool/install_gradle_init_script.sh"
WORKFLOWS = Path(".github/workflows")
ANDROID_BUILD = re.compile(r"flutter\s+build\s+(?:apk|appbundle)\b")


def repository_blocks(source: str) -> list[str]:
    """Returns the body of every `repositories { ... }` block in `source`."""
    blocks = []
    for match in re.finditer(r"repositories\s*\{", source):
        depth = 1
        cursor = match.end()
        start = cursor
        while cursor < len(source) and depth > 0:
            if source[cursor] == "{":
                depth += 1
            elif source[cursor] == "}":
                depth -= 1
            cursor += 1
        blocks.append(source[start : cursor - 1])
    return blocks


class MavenCentralMirrorOrderTest(unittest.TestCase):
    """The mirror must be declared before the throttled origin."""

    def test_each_gradle_file_exists(self) -> None:
        for relative_path in GRADLE_FILES:
            self.assertTrue(
                (ROOT / relative_path).is_file(),
                f"missing Gradle repository file: {relative_path}",
            )

    def test_mirror_precedes_maven_central(self) -> None:
        for relative_path in GRADLE_FILES:
            source = (ROOT / relative_path).read_text(encoding="utf-8")
            checked = 0
            for block in repository_blocks(source):
                origin = block.find("mavenCentral()")
                if origin == -1:
                    continue
                mirror = min(
                    (index for index in (
                        block.find(MIRROR_URL),
                        block.find(MIRROR_REFERENCE),
                    ) if index != -1),
                    default=-1,
                )
                self.assertNotEqual(
                    -1,
                    mirror,
                    f"{relative_path}: a repositories block resolves from "
                    "Maven Central without the mirror; shared CI runners get "
                    "HTTP 429 from the origin",
                )
                self.assertLess(
                    mirror,
                    origin,
                    f"{relative_path}: the mirror must be declared before "
                    "mavenCentral() or Gradle never reaches it",
                )
                checked += 1
            self.assertGreater(
                checked,
                0,
                f"{relative_path}: no repositories block declares mavenCentral()",
            )

    def test_mirror_constant_is_google_maven_central(self) -> None:
        for relative_path in GRADLE_FILES:
            source = (ROOT / relative_path).read_text(encoding="utf-8")
            if MIRROR_REFERENCE not in source:
                continue
            self.assertIn(
                f'val {MIRROR_REFERENCE} = "{MIRROR_URL}"',
                source,
                f"{relative_path}: {MIRROR_REFERENCE} must be Google's Maven "
                "Central mirror",
            )

    def test_included_flutter_build_gets_plugin_management(self) -> None:
        # The Flutter tools build ships no pluginManagement block of its own;
        # without one the Kotlin plugins come from the plugin portal alone,
        # whose redirects fail with 404/429.
        source = (ROOT / GRADLE_FILES[0]).read_text(encoding="utf-8")
        self.assertIn("pluginManagement.repositories", source)
        self.assertIn("flutter_tools/gradle", source)


class AndroidWorkflowsInstallInitScriptTest(unittest.TestCase):
    """A workflow that builds an APK must install the init script first."""

    def test_every_android_build_installs_the_init_script(self) -> None:
        workflows = sorted(WORKFLOWS.glob("*.yml"))
        self.assertTrue(workflows, "no workflows found")
        builders = []
        for workflow in workflows:
            lines = (ROOT / workflow).read_text(encoding="utf-8").splitlines()
            build_line = next(
                (index for index, line in enumerate(lines) if ANDROID_BUILD.search(line)),
                None,
            )
            if build_line is None:
                continue
            builders.append(workflow.name)
            install_line = next(
                (index for index, line in enumerate(lines) if INIT_SCRIPT in line),
                None,
            )
            self.assertIsNotNone(
                install_line,
                f"{workflow.name} builds an Android artifact without running "
                f"{INIT_SCRIPT}; Kotlin plugins then resolve from the plugin "
                "portal and Maven Central, which throttle CI runners",
            )
            self.assertLess(
                install_line,
                build_line,
                f"{workflow.name} must install the init script before the build",
            )
        self.assertGreater(len(builders), 0, "no workflow builds an Android artifact")


if __name__ == "__main__":
    unittest.main()
