import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

val keystorePropertiesFile = rootProject.file("key.properties")
val keystoreProperties = Properties()
val hasReleaseSigning = keystorePropertiesFile.exists()
if (hasReleaseSigning) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.leak.app.leak"
    // Pinned rather than flutter.compileSdkVersion: flutter_secure_storage
    // 11.x needs compileSdk 37, ahead of what AGP 9.0.1 (see
    // android/settings.gradle.kts) supports - see pubspec.yaml, pinned
    // to flutter_secure_storage ^10.3.1 instead.
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildFeatures {
        // Needed for the per-flavor app_name resValue() calls below.
        resValues = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.leak.app.leak"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // `dev`: launcher icon visible, for day-to-day testing.
    // `stealth`: no launcher icon (see src/main/AndroidManifest.xml),
    // opens only via the `ephemeral://` deep link — the real sideload
    // distribution flavor. Both can be installed side by side thanks
    // to `dev`'s applicationIdSuffix.
    flavorDimensions += "visibility"
    productFlavors {
        create("dev") {
            dimension = "visibility"
            applicationIdSuffix = ".dev"
            resValue("string", "app_name", "Leak Dev")
        }
        create("stealth") {
            dimension = "visibility"
            // Deliberately generic - shown in Settings > Apps and the
            // notification sender name once the launcher icon is gone.
            // Override with -PstealthAppName=... if you want another.
            val stealthAppName = (project.findProperty("stealthAppName") as String?) ?: "Notes"
            resValue("string", "app_name", stealthAppName)
        }
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // Falls back to debug signing (as the Flutter template
            // does) until key.properties exists - see
            // android_sideload/generate_keystore.sh.
            signingConfig = if (hasReleaseSigning) {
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
