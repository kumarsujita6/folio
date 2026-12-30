import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

val envKeystorePath = System.getenv("FOLIO_KEYSTORE_PATH")
val envKeystorePassword = System.getenv("FOLIO_KEYSTORE_PASSWORD")
val envKeyAlias = System.getenv("FOLIO_KEY_ALIAS")
val envKeyPassword = System.getenv("FOLIO_KEY_PASSWORD")

val hasEnvSigning = !envKeystorePath.isNullOrBlank() &&
    !envKeystorePassword.isNullOrBlank() &&
    !envKeyAlias.isNullOrBlank() &&
    !envKeyPassword.isNullOrBlank() &&
    file(envKeystorePath).exists()

val hasFileSigning = keystorePropertiesFile.exists() &&
    !keystoreProperties.getProperty("storeFile").isNullOrBlank() &&
    file(keystoreProperties.getProperty("storeFile")).exists()

android {
    namespace = "com.folio.finance"
    // A native dependency can contribute x86 libraries even when Flutter
    // compiles the Dart application for ARM only. Never advertise an ABI
    // without a matching app, runtime and SQLCipher library.
    val targets = providers.gradleProperty("target-platform").orNull?.split(",")?.toSet()
    val dualArm = targets == setOf("android-arm", "android-arm64")
    val arm64Only = targets == setOf("android-arm64")
    if (dualArm || arm64Only) {
        packaging {
            if (arm64Only) jniLibs.excludes.add("**/armeabi-v7a/**")
            jniLibs.excludes.addAll(listOf("**/x86/**", "**/x86_64/**"))
        }
        if (providers.gradleProperty("split-per-abi").orNull != "true") {
            defaultConfig.ndk {
                abiFilters.clear()
                abiFilters.add("arm64-v8a")
                if (dualArm) abiFilters.add("armeabi-v7a")
            }
        }
    }
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.folio.finance"
        minSdk = 24
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
    }

    signingConfigs {
        if (hasEnvSigning) {
            create("release") {
                storeFile = file(envKeystorePath!!)
                storePassword = envKeystorePassword
                keyAlias = envKeyAlias
                keyPassword = envKeyPassword
                enableV1Signing = true
                enableV2Signing = true
                enableV3Signing = true
            }
        } else if (hasFileSigning) {
            create("release") {
                storeFile = file(keystoreProperties.getProperty("storeFile"))
                storePassword = keystoreProperties.getProperty("storePassword")
                keyAlias = keystoreProperties.getProperty("keyAlias")
                keyPassword = keystoreProperties.getProperty("keyPassword")
                enableV1Signing = true
                enableV2Signing = true
                enableV3Signing = true
            }
        }
    }

    buildTypes {
        release {
            signingConfig = if (hasEnvSigning || hasFileSigning) {
                signingConfigs.getByName("release")
            } else {
                null // No release signing fallback. Unsigned output cannot pass CI.
            }
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

dependencies {
    testImplementation("junit:junit:4.13.2")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
