import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("com.google.gms.google-services")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing: android/key.properties (git-ignored; see key.properties.example).
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
} else {
    logger.warn("WARNING: android/key.properties is missing: the release APK will be signed with the DEBUG key and must NOT be distributed.")
}

android {
    namespace = "org.schoolfollowup.school_followup"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "org.schoolfollowup.school_followup"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            // Without key.properties (CI, fresh clone) the release falls back to the
            // debug key so the build still works; such an APK must never be published.
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

flutter {
    source = "../.."
}

// google-services.json is generated and git-ignored (it holds the Firebase API key): run
// `tools/prepare-firebase.sh dev` (debug/profile) or `prod` (release) first. The plugin reads
// src/<buildType>/google-services.json; fail early with that instruction when it is missing.
tasks.configureEach {
    val match = Regex("process(Debug|Profile|Release)GoogleServices").matchEntire(name) ?: return@configureEach
    val buildType = match.groupValues[1].lowercase()
    val env = if (buildType == "release") "prod" else "dev"
    val json = file("src/$buildType/google-services.json")
    doFirst {
        if (!json.exists()) {
            throw GradleException(
                "android/app/src/$buildType/google-services.json is missing. Run `tools/prepare-firebase.sh $env` " +
                    "from the repo root first (see app/README.md).",
            )
        }
    }
}
