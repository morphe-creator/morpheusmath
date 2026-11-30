import org.gradle.api.tasks.compile.JavaCompile

plugins {
    // Explicitly declare Kotlin plugin at root with apply false.
    // This helps Flutter's built-in Kotlin support and reduces KGP warnings
    // from plugins like flutter_tts that still reference the plugin internally.
    id("org.jetbrains.kotlin.android") version "2.4.0" apply false  // Aligned to Flutter 3.47 template Kotlin 2.4.0 / AGP 9.1.0.
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

subprojects {
    buildscript {
        configurations.configureEach {
            if (name == "classpath") {
                resolutionStrategy {
                    force("com.android.tools.build:gradle:9.1.0")
                }
            }
        }
    }
}

/**
 * ML Kit ???�러그인???�직 Java 8 �?컴파?�할 ???�오?? * "source/target value 8 is obsolete" 경고�?줄인??
 *
 * 주의: JavaCompile ??sourceCompatibility �?직접 바꾸�? * Android bootclasspath 가 깨져 android.* �?�?찾을 ???�음.
 * ??AGP compileOptions �??�리�? javac ?�는 -Xlint ?�제�?추�?.
 */
fun Project.configurePluginJavaWarnings() {
    // AGP android.compileOptions ??17 (가?�할 ?�만)
    fun bumpAndroidCompileOptions() {
        val androidExt = extensions.findByName("android") ?: return
        try {
            val compileOptions = androidExt.javaClass
                .methods
                .firstOrNull { it.name == "getCompileOptions" && it.parameterCount == 0 }
                ?.invoke(androidExt) ?: return
            val setSource = compileOptions.javaClass.methods.firstOrNull {
                it.name == "setSourceCompatibility" && it.parameterCount == 1
            }
            val setTarget = compileOptions.javaClass.methods.firstOrNull {
                it.name == "setTargetCompatibility" && it.parameterCount == 1
            }
            setSource?.invoke(compileOptions, JavaVersion.VERSION_17)
            setTarget?.invoke(compileOptions, JavaVersion.VERSION_17)
        } catch (_: Exception) {
            // ?�러그인 ?�장 ?�?�이 ?�르�??�킵
        }
    }

    if (state.executed) {
        bumpAndroidCompileOptions()
    } else {
        afterEvaluate { bumpAndroidCompileOptions() }
    }

    // javac 경고 ?�제�?(source/target 강제 금�? ??Android SDK classpath ?��?)
    tasks.withType<JavaCompile>().configureEach {
        options.isDeprecation = false
        val args = options.compilerArgs
        for (flag in listOf(
            "-Xlint:-options",
            "-Xlint:-unchecked",
            "-Xlint:-deprecation",
            "-nowarn",
        )) {
            if (!args.contains(flag)) {
                args.add(flag)
            }
        }
    }
}

subprojects {
    configurePluginJavaWarnings()
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

