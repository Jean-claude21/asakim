plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keys = System.getenv("ASAKIM_KEYSTORE")

android {
    namespace = "digital.kete.asakim"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "digital.kete.asakim"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (keys != null) {
            create("release") {
                storeFile = file(keys)
                storePassword = System.getenv("ASAKIM_KEYSTORE_PASSWORD")
                keyAlias = "asakim"
                keyPassword = System.getenv("ASAKIM_KEYSTORE_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            // Without the key (a contribution from outside), the debug key is used.
            signingConfig = signingConfigs.getByName(if (keys != null) "release" else "debug")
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
