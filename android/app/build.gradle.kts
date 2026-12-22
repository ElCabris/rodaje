import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// La clave de publicación nunca entra al repositorio: se lee del archivo que
// diga RODAJE_FIRMA, o de android/key.properties. Ver «Compartir un APK» en el
// README.
val firma = (System.getenv("RODAJE_FIRMA")?.let { file(it) } ?: rootProject.file("key.properties"))
    .takeIf { it.exists() }
    ?.let { f -> Properties().apply { FileInputStream(f).use { load(it) } } }

android {
    namespace = "app.rodaje"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // Lo exigen las notificaciones programadas en versiones antiguas de Android.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // Definitivo una vez publicada la app: no se puede cambiar sin perder usuarios.
        applicationId = "app.rodaje"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (firma != null) {
            create("publicacion") {
                storeFile = file(firma.getProperty("storeFile"))
                storePassword = firma.getProperty("storePassword")
                keyAlias = firma.getProperty("keyAlias")
                keyPassword = firma.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // Sin la clave de publicación, la de depuración: sirve para probar,
            // no para compartir, porque nadie podría actualizar después.
            signingConfig = signingConfigs.getByName(if (firma != null) "publicacion" else "debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

flutter {
    source = "../.."
}
