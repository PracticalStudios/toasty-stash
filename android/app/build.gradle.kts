import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing (R29, SECURITY-PRIVACY §1): read from a gitignored
// key.properties (storeFile, storePassword, keyAlias, keyPassword) at
// android/key.properties, or at the path in CHAMP_KEY_PROPERTIES. The
// passwords live only in tooling/signing/signing-secrets.txt (gitignored);
// tooling/build_owner_apks.sh --release writes key.properties from it.
//
// Data safety (2026-10-03): a release build WITHOUT the file FAILS. It
// never falls back to the debug key: Android installs an update only when
// it is signed with the same key as the installed app, and the only way
// past a key mismatch is uninstalling, which deletes all of the user's
// on-phone data. Debug and profile builds (owner test builds) are signed
// with the debug key as before and need no key.properties.
// CHAMP_REQUIRE_RELEASE_SIGNING=1 additionally fails EVERY build (also
// debug/profile) without the file (CI release job).
val keyPropertiesFile: File =
    System.getenv("CHAMP_KEY_PROPERTIES")?.takeIf { it.isNotBlank() }?.let { file(it) }
        ?: rootProject.file("key.properties")
val keyProperties = Properties()
val hasReleaseKey = keyPropertiesFile.isFile
val missingReleaseKeyMessage =
    "No release signing key: ${keyPropertiesFile.path} does not exist. A release " +
        "build is never signed with the debug key (an update signed with another " +
        "key cannot install over the app; uninstalling deletes the user's data). " +
        "Use tooling/build_owner_apks.sh --release, or a debug/profile build."
if (hasReleaseKey) {
    FileInputStream(keyPropertiesFile).use { keyProperties.load(it) }
    for (name in listOf("storeFile", "storePassword", "keyAlias", "keyPassword")) {
        if (keyProperties.getProperty(name).isNullOrBlank()) {
            throw GradleException("key.properties is missing '$name' (${keyPropertiesFile.path})")
        }
    }
} else if (System.getenv("CHAMP_REQUIRE_RELEASE_SIGNING") == "1") {
    throw GradleException(
        "CHAMP_REQUIRE_RELEASE_SIGNING=1 but no key.properties at ${keyPropertiesFile.path}",
    )
} else if (gradle.startParameter.taskNames.any { it.contains("release", ignoreCase = true) }) {
    // assembleRelease / bundleRelease (flutter build apk|appbundle --release):
    // fail before anything is built.
    throw GradleException(missingReleaseKeyMessage)
}
if (!hasReleaseKey) {
    // Also when a release variant is built through a task without "release"
    // in its name (`assemble`, `build`): the release package / bundle
    // signing step fails instead of producing an APK signed with another key.
    tasks.configureEach {
        if (name == "packageRelease" || name == "signReleaseBundle") {
            doFirst { throw GradleException(missingReleaseKeyMessage) }
        }
    }
}

android {
    namespace = "toasty.stash"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "toasty.stash"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 26
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                storeFile = file(keyProperties.getProperty("storeFile"))
                storePassword = keyProperties.getProperty("storePassword")
                keyAlias = keyProperties.getProperty("keyAlias")
                keyPassword = keyProperties.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Without the key there is no signing config at all (never the
            // debug key); the checks above stop the build first. Flutter's
            // profile build type copies the debug type, not this one.
            if (hasReleaseKey) {
                signingConfig = signingConfigs.getByName("release")
            }
            // R8 + resource shrinking (DISTRIBUTION-COMPLIANCE §4). Flutter's
            // plugin turns these on as well; set here so the intent is explicit.
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}


