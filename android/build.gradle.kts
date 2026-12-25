import com.android.build.api.dsl.CommonExtension
import com.android.build.api.variant.AndroidComponentsExtension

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

// Since Android 37, the SDK names its platforms with a minor version ("android-37.0"). When a module
// only asks for 37, Gradle downloads the missing platform, then looks for "android-37" and does not
// find it: the build fails on a machine that does not have the platform yet, such as the CI.
// The minor version is added here, because the plugins of pub.dev are concerned too.
val firstApiLevelWithMinorVersion = 37

subprojects {
    plugins.withId("com.android.base") {
        extensions.configure<AndroidComponentsExtension<out CommonExtension, *, *>>("androidComponents") {
            finalizeDsl { android ->
                val compileSdk = android.compileSdk ?: return@finalizeDsl

                if (compileSdk >= firstApiLevelWithMinorVersion && android.compileSdkMinor == null) {
                    android.compileSdkMinor = 0
                }
            }
        }
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
