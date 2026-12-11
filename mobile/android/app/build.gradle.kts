import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "dz.pharmasuite.pharmasuite"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "dz.pharmasuite.pharmasuite"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Deux applications à partir du même code :
    //   pharmasuite : l'application complète (lib/main.dart) ;
    //   choufly     : Choufly seul, « by Synapse startup » (lib/main_choufly.dart).
    // flutter build apk --flavor pharmasuite
    // flutter build apk --flavor choufly -t lib/main_choufly.dart
    flavorDimensions += "application"
    productFlavors {
        create("pharmasuite") {
            dimension = "application"
            applicationId = "dz.pharmasuite.pharmasuite"
            manifestPlaceholders["nomApplication"] = "PharmaSuite"
        }
        create("choufly") {
            dimension = "application"
            applicationId = "dz.synapse.choufly"
            manifestPlaceholders["nomApplication"] = "Choufly"
        }
    }

    // Clé de signature : android/key.properties + app/synapse-release.jks, jamais
    // committés (.gitignore). Sans eux, la release est signée avec la clé de
    // debug ; mais Android refuse une mise à jour signée d'une autre clé : garder
    // ces deux fichiers en lieu sûr et toujours signer avec eux.
    val proprietesCle = Properties().apply {
        val fichier = rootProject.file("key.properties")
        if (fichier.exists()) fichier.inputStream().use { load(it) }
    }
    signingConfigs {
        if (proprietesCle.containsKey("storeFile")) {
            create("release") {
                storeFile = file(proprietesCle.getProperty("storeFile"))
                storePassword = proprietesCle.getProperty("storePassword")
                keyAlias = proprietesCle.getProperty("keyAlias")
                keyPassword = proprietesCle.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")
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
