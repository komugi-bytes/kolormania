plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.komugybytes.mobile.colorfun.colorfun"
    compileSdk = flutter.compileSdkVersion
    // Current Android plugins require NDK 27 or newer. This workstation has a
    // complete NDK 29 install (its NDK 27 directory is only a partial install).
    ndkVersion = "29.0.13113456"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.komugybytes.mobile.colorfun.colorfun"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    flavorDimensions += "game"
    productFlavors {
        create("colorfun") {
            dimension = "game"
            applicationId = "com.komugybytes.mobile.colorfun.colorfun"
            resValue("string", "app_name", "Color Fun")
        }
        create("fruitfun") {
            dimension = "game"
            applicationId = "com.komugybytes.mobile.fruitfun"
            resValue("string", "app_name", "Fruit Fun")
        }
        create("shapefun") {
            dimension = "game"
            applicationId = "com.komugybytes.mobile.shapefun"
            resValue("string", "app_name", "Shape Fun")
        }
        create("candyfun") {
            dimension = "game"
            applicationId = "com.komugybytes.mobile.candyfun"
            resValue("string", "app_name", "Candy Fun")
        }
        create("animalfun") {
            dimension = "game"
            applicationId = "com.komugybytes.mobile.animalfun"
            resValue("string", "app_name", "Animal Fun")
        }
        create("gemfun") {
            dimension = "game"
            applicationId = "com.komugybytes.mobile.gemfun"
            resValue("string", "app_name", "Gem Fun")
        }
        create("spacefun") {
            dimension = "game"
            applicationId = "com.komugybytes.mobile.spacefun"
            resValue("string", "app_name", "Space Fun")
        }
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
