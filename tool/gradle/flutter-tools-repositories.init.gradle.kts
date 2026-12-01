// Makes Flutter's included Gradle build resolve its Kotlin plugins from a
// Maven Central mirror instead of the rate-limited origin.
//
// Why this exists:
//   `android/settings.gradle.kts` includes the Flutter SDK's Gradle plugin via
//   `pluginManagement { includeBuild("<flutter>/packages/flutter_tools/gradle") }`.
//   That included build only declares `dependencyResolutionManagement`
//   repositories; it has no `pluginManagement` block, so its plugin requests
//   (the embedded Kotlin DSL plugin and `kotlin("jvm") 2.2.20`) default to the
//   Gradle Plugin Portal alone.
//
//   The portal serves the Kotlin plugin POMs itself but redirects their
//   dependencies (`kotlin-gradle-plugins-bom`, `kotlin-stdlib`, ...) to Maven
//   Central. When that redirect is slow or answers 404 the build fails with:
//
//     Could not find org.jetbrains.kotlin:kotlin-gradle-plugins-bom:2.2.20
//       Searched in: https://plugins.gradle.org/m2/...
//
//   Maven Central itself also answers `429 Too Many Requests` to shared CI
//   runner IPs when many builds start at once, failing the same way:
//
//     Could not GET '.../kotlin-stdlib/2.2.0/kotlin-stdlib-2.2.0.pom'.
//       Received status code 429 from server: Too Many Requests
//
//   Google mirrors Maven Central on Cloud Storage
//   (https://maven-central.storage-download.googleapis.com/maven2/), which is
//   not subject to those shared-IP throttles. Every Gradle build in this repo
//   therefore lists the mirror before the origin; the mirror only helps if it
//   is tried first, so `tool/test_gradle_repositories.py` guards the order.
//
//   An init script is the only seam available: Flutter invokes the Gradle
//   wrapper directly, so there is no `--init-script` flag to pass, but Gradle
//   applies every script in `$GRADLE_USER_HOME/init.d` to each build in the
//   composite, including the included Flutter tools build.
//
// Install it with `bash tool/install_gradle_init_script.sh` (CI does this in
// every job that builds an Android artifact).
val mavenCentralMirror = "https://maven-central.storage-download.googleapis.com/maven2/"

beforeSettings {
    val includedFlutterGradle = rootDir.invariantSeparatorsPath
        .endsWith("packages/flutter_tools/gradle")
    if (includedFlutterGradle) {
        pluginManagement.repositories {
            // Put the mirror first so the Kotlin plugin marker and its
            // dependencies resolve from the same repository without hitting
            // Maven Central's rate limit. Keep the plugin portal as a
            // fallback: the embedded `org.gradle.kotlin.kotlin-dsl` plugin is
            // only published there.
            clear()
            maven(mavenCentralMirror)
            google()
            mavenCentral()
            gradlePluginPortal()
        }
        // The included build resolves its own dependencies (kotlin-stdlib and
        // friends) through this block; prepend the mirror so those lookups do
        // not fall back to the throttled origin either.
        dependencyResolutionManagement.repositories {
            maven(mavenCentralMirror)
            google()
            mavenCentral()
        }
    }
}
