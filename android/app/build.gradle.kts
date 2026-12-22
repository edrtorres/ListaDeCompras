import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Etapa 9: la llave de subida a Google Play. Sus datos van en
// android/key.properties (no se sube a GitHub, ver .gitignore):
//   storePassword=...
//   keyPassword=...
//   keyAlias=subida
//   storeFile=C:/ruta/a/subida.jks
// Sin ese archivo, el release se firma con la llave de depuración, que sirve
// para probar en el teléfono pero Google Play la rechaza.
val propiedadesLlave = Properties().apply {
    val archivo = rootProject.file("key.properties")
    if (archivo.exists()) archivo.inputStream().use { load(it) }
}
val hayLlaveDeSubida = propiedadesLlave.getProperty("storeFile") != null

android {
    namespace = "hn.quasar504.listadecompras"
    // Google Play exige apuntar a la API más reciente (targetSdk 36).
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // No se puede cambiar después de publicar en Google Play.
        applicationId = "hn.quasar504.listadecompras"
        // Android 8.0+: permite usar solo el ícono adaptativo vectorial.
        minSdk = 26
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hayLlaveDeSubida) {
            create("subida") {
                storeFile = file(propiedadesLlave.getProperty("storeFile"))
                storePassword = propiedadesLlave.getProperty("storePassword")
                keyAlias = propiedadesLlave.getProperty("keyAlias")
                keyPassword = propiedadesLlave.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName(
                if (hayLlaveDeSubida) "subida" else "debug",
            )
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
