import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android Gradle plugin.
    id("dev.flutter.flutter-gradle-plugin")
}

// Firebase: android/app/google-services.json 이 있을 때만 플러그인 적용.
// 파일이 없으면 조용히 빠지지 않고 경고를 남긴다(스토어 빌드에서 Firebase가
// 빠진 산출물을 정상으로 착각하지 않기 위해서다).
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
} else {
    logger.warn("google-services.json이 없어 Firebase Android 플러그인을 적용하지 않습니다.")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.morpheus_academy.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    // Suppress obsolete Java 8 source/target warnings (from some dependency processing / ML Kit)
    // and unchecked operations notes.
    tasks.withType<JavaCompile>().configureEach {
        options.compilerArgs.addAll(
            listOf(
                "-Xlint:-options",   // suppress "source/target value 8 is obsolete"
                "-Xlint:-unchecked"  // reduce "uses unchecked or unsafe operations" noise from ML Kit deps
            )
        )
    }

    defaultConfig {
        applicationId = "com.morpheus_academy.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Play는 AAB→APK 때 .so 를 비압축 mmap 한다. 레거시 압축은 실행 즉시 종료를 만든다.
    packaging {
        jniLibs {
            useLegacyPackaging = false
        }
    }

    signingConfigs {
        if (keystorePropertiesFile.exists()) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = keystoreProperties["storeFile"]?.let { rootProject.file(it) }
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        debug {
            // debug 빌드는 항상 debug 서명이다. release 키로 서명한 debug
            // 산출물이 스토어용으로 혼동되는 일을 막는다.
            signingConfig = signingConfigs.getByName("debug")
        }
        release {
            // Keep optimization explicit (Flutter also enables these by default).
            isMinifyEnabled = true
            isShrinkResources = true
            // 서명 파일이 없으면 아래 taskGraph 검사가 release 패키징을
            // 즉시 실패시킨다. debug 서명으로 조용히 대체하지 않는다.
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
            // Native debug symbols (SYMBOL_TABLE) are included in the AAB for Play Console.
            ndk {
                debugSymbolLevel = "SYMBOL_TABLE"
            }
        }
    }
}

flutter {
    source = "../.."
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

// Also configure Kotlin compile tasks for any remaining warnings from deps
tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
    compilerOptions {
        // jvmTarget already set above; add freeCompilerArgs if specific suppression needed in future
    }
}

// release 산출물은 서명 자산이 있을 때만 만든다. key.properties가 없거나
// 필수 항목·키스토어 파일이 빠져 있으면 패키징 전에 실패한다(값은 출력하지 않음).
gradle.taskGraph.whenReady {
    val releasePackaging = allTasks.any { task ->
        val name = task.name.lowercase()
        name.contains("release") &&
            (name.contains("bundle") || name.contains("package") || name.contains("assemble"))
    }
    if (releasePackaging) {
        if (!keystorePropertiesFile.exists()) {
            throw GradleException(
                "release 서명 파일(key.properties)이 없어 스토어 산출물을 만들 수 없습니다. " +
                    "debug 서명으로 대체하지 않습니다."
            )
        }
        val requiredKeys = listOf("keyAlias", "keyPassword", "storeFile", "storePassword")
        val missingKeys = requiredKeys.filter { keystoreProperties[it] == null }
        if (missingKeys.isNotEmpty()) {
            throw GradleException("key.properties 필수 항목이 빠져 있습니다: $missingKeys")
        }
        val storeFile = rootProject.file(keystoreProperties["storeFile"] as String)
        if (!storeFile.exists()) {
            throw GradleException("key.properties가 가리키는 키스토어 파일이 없습니다.")
        }
    }
}
