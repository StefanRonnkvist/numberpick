plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

import java.io.FileInputStream
import java.util.Properties

// Signing values come from android/key.properties, which is deliberately kept
// out of version control. Absence of the file must not break the build: release
// then falls back to debug signing so `flutter build` still produces output.
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
val hasKeystoreProperties = keystorePropertiesFile.exists()
if (hasKeystoreProperties) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

val requiredSigningKeys =
    listOf("storeFile", "storePassword", "keyAlias", "keyPassword")
// storeFile may be an absolute path (e.g. C:\\Users\\...\\release-keystore.jks);
// Gradle can send backslashes inside `C:` paths on some JDKs, so normalise them.
val releaseStoreFile = keystoreProperties.getProperty("storeFile")
    ?.replace('\\', '/')
    ?.let { rootProject.file(it) }
val isReleaseSigningConfigured =
    hasKeystoreProperties &&
        requiredSigningKeys.all { !keystoreProperties.getProperty(it).isNullOrBlank() } &&
        releaseStoreFile?.exists() == true

if (!isReleaseSigningConfigured) {
    logger.warn(
        "WARNING: android/key.properties is missing or incomplete, so the release " +
            "build will be signed with the debug key. Add valid signing details before " +
            "uploading to Google Play.",
    )
}

android {
    namespace = "com.stefanronnkvist.paid.numberpick"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    signingConfigs {
        if (isReleaseSigningConfigured) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = releaseStoreFile
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.stefanronnkvist.paid.numberpick"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = if (isReleaseSigningConfigured) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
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
