import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services") apply false
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

fun signingValue(property: String, envName: String): String? {
    val fromFile = keystoreProperties.getProperty(property)?.trim()
    if (!fromFile.isNullOrEmpty()) {
        return fromFile
    }
    return System.getenv(envName)?.trim()?.takeIf { it.isNotEmpty() }
}

val storeFilePath = signingValue("storeFile", "ANDROID_KEYSTORE_PATH")
val storePassword = signingValue("storePassword", "ANDROID_KEYSTORE_PASSWORD")
val keyAliasValue = signingValue("keyAlias", "ANDROID_KEY_ALIAS")
val keyPassword = signingValue("keyPassword", "ANDROID_KEY_PASSWORD")
val hasReleaseKeystore =
    !storeFilePath.isNullOrEmpty() &&
        !storePassword.isNullOrEmpty() &&
        !keyAliasValue.isNullOrEmpty() &&
        !keyPassword.isNullOrEmpty()

android {
    namespace = "com.tangleapp.game"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.tangleapp.game"
        // 24 matches the launcher-icon config and the Flutter default.
        // 36 is the Play target required for updates after August 2026.
        minSdk = 24
        targetSdk = 36
        // `--build-number` sets flutter.versionCode. ANDROID_BUILD_NUMBER overrides it.
        versionCode = System.getenv("ANDROID_BUILD_NUMBER")?.toIntOrNull() ?: flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKeystore) {
            create("release") {
                storeFile = rootProject.file(storeFilePath!!)
                this.storePassword = storePassword
                keyAlias = keyAliasValue
                this.keyPassword = keyPassword
            }
        }
    }

    buildTypes {
        release {
            // Debug signing keeps a local release build working before the upload key exists.
            signingConfig =
                if (hasReleaseKeystore) {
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

if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}
