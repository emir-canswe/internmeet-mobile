plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    // Flutter eklentisi, Android ve Kotlin eklentilerinden sonra gelmelidir.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.internmeet.internmeet_mobile"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Uygulamanın benzersiz kimliği; Firebase'deki kayıtla aynı olmalı.
        // https://developer.android.com/studio/build/application-id.html
        applicationId = "com.internmeet.internmeet_mobile"
        // Aşağıdaki değerler uygulamanın ihtiyacına göre değiştirilebilir.
        // Ayrıntı: https://flutter.dev/to/review-gradle-config.
        minSdk = 24 // Android 7.0 (NFR-10)
        targetSdk = flutter.targetSdkVersion
        // Sürüm kodu pubspec.yaml'dan gelir. APK işlemci türüne göre bölünürse Flutter buna kendiliğinden
        // 1000 * ABI_VERSION ekler. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // Eklenmesin istenirse derlerken `-P force-version-code-ignoring-abi=true` kullanılır.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Yayın sürümü için kendi imza ayarımızı ekle.
            // Şimdilik debug anahtarıyla imzalanıyor, böylece `flutter run --release` çalışıyor.
            signingConfig = signingConfigs.getByName("debug")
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
