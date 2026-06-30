plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // TODO: يتطلب وجود google-services.json في android/app/
    id("com.google.gms.google-services")
}

android {
    namespace = "com.dex.android"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // تفعيل الـ Desugaring لحل مشكلة مكتبة الـ Notifications
        isCoreLibraryDesugaringEnabled = true

        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    signingConfigs {
        create("release") {
            // القيم تُمرر عبر متغيرات البيئة في CI/CD أو local.properties
            // مثال: ./gradlew bundleRelease -PKEYSTORE_PATH=... -PKEY_ALIAS=...
            storeFile = file(System.getenv("KEYSTORE_PATH") ?: "keystore/release.jks")
            storePassword = System.getenv("KEYSTORE_PASS") ?: ""
            keyAlias = System.getenv("KEY_ALIAS") ?: ""
            keyPassword = System.getenv("KEY_PASS") ?: ""
        }
    }

    defaultConfig {
        applicationId = "com.dex.android"
        multiDexEnabled = true

        // flutter_secure_storage يتطلب minimum SDK 23 (EncryptedSharedPreferences)
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // المكتبة المسؤولة عن دعم الـ Java 8+ features على الإصدارات القديمة
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.3")
    // AppCompat مطلوبة لـ SplashActivity (AppCompatActivity + Theme.AppCompat)
    implementation("androidx.appcompat:appcompat:1.7.0")
    // Play Core مطلوبة لـ SplitInstall (R8 missing classes fix)
    implementation("com.google.android.play:core:1.10.3")
}
