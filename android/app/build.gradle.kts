import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

/*=================*/
/* RELEASE SIGNING */
/*=================*/
// Release signing key, described by android/key.properties: never committed (see android/.gitignore
// and android/key.properties.example). The CI writes this file from the secrets of the repository,
// just before the build, with the keystore next to this file (android/app/release-keystore.jks).
//
// Without it, a release build is signed with the debug key, so that `flutter build apk --release`
// works on any machine. A debug-signed APK installs on a phone, but no store accepts it.
val releaseKeystorePropertiesFile = rootProject.file("key.properties")
val releaseKeystoreProperties = Properties()

if (releaseKeystorePropertiesFile.exists()) {
    releaseKeystorePropertiesFile.inputStream().use { releaseKeystoreProperties.load(it) }
}

/** A value of key.properties, with a clear error when it is missing. */
fun releaseKeystoreProperty(name: String): String {
    return releaseKeystoreProperties.getProperty(name)?.takeIf { it.isNotBlank() }
        ?: throw GradleException(
            "android/key.properties must define '$name', see android/key.properties.example"
        )
}

if (!releaseKeystorePropertiesFile.exists()) {
    // Printed once, only when a release task is about to run
    gradle.taskGraph.whenReady {
        if (allTasks.any { task -> task.name.endsWith("Release") }) {
            logger.warn(
                "WARNING: android/key.properties not found, the release build is signed with " +
                    "the DEBUG key. To sign with the release key, see android/key.properties.example."
            )
        }
    }
}

android {
    namespace = "fr.florobart.anthos"

    // permission_handler_android compiles against Android 37 and requires the application to do the
    // same (checked by the AAR metadata), while Flutter still proposes 36. The target, which changes
    // the behaviour of the application, stays the one of Flutter.
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "fr.florobart.anthos"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // From the "version: X.Y.Z+N" line of pubspec.yaml, written by the CI at each release
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // The Android Gradle plugin adds to the APK the list of its dependencies, encrypted for
    // Google only: F-Droid refuses this unreadable block. The App Bundle keeps it.
    dependenciesInfo {
        includeInApk = false
    }

    signingConfigs {
        if (releaseKeystorePropertiesFile.exists()) {
            create("release") {
                // A relative path is resolved from the android/app/ folder, where the CI writes
                // the keystore (storeFile=release-keystore.jks)
                storeFile = file(releaseKeystoreProperty("storeFile"))
                storePassword = releaseKeystoreProperty("storePassword")
                keyAlias = releaseKeystoreProperty("keyAlias")
                keyPassword = releaseKeystoreProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Unused code and resources are removed: smaller APK, faster start. The icons that
            // audio_service reaches by name are kept by res/raw/keep.xml
            isMinifyEnabled = true
            isShrinkResources = true
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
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
