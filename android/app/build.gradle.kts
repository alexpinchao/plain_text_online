import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Redirect build output to <project>/build/app/ where Flutter CLI expects artifacts.
// This fixes the cross-drive path resolution bug on Windows with F:\ drive.
layout.buildDirectory.set(file("${rootProject.projectDir.parent}/build/app"))

// Load signing configuration from key.properties
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(keystorePropertiesFile.inputStream())
}

android {
    namespace = "com.example.plain_text_online"
    compileSdk = 36
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.plain_text_online"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties["keyAlias"] as String?
            // PKCS12 keystores created by keytool reuse the store password as the
            // key password unless set explicitly. Using the store password here
            // works for the vast majority of Flutter signing setups.
            val sp = keystoreProperties["storePassword"] as String?
            keyPassword = sp
            storeFile = keystoreProperties["storeFile"]?.let { rootProject.file(it) }
            storePassword = sp
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            // Minification disabled for first release.
            // Enable after verifying R8 keep-rules on internal testing track.
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

flutter {
    source = "../.."
}
