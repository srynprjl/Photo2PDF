import java.util.Properties

// The Android SDK arrives from three places, in this order: `sdk.dir` in
// android/local.properties (which the Flutter tool writes on every build, from
// its own `flutter config --android-sdk` or from ANDROID_HOME), then
// ANDROID_HOME, then ANDROID_SDK_ROOT. A folder can exist and still be useless:
// no platform installed, or the licences never accepted. AGP then stops with a
// licence traceback that does not say what to do, so the folder is checked here
// first, before the app module configures, and the message says the fix.
val androidSdkDir: File? = run {
    val local = file("local.properties")
    val properties = Properties()
    if (local.exists()) {
        local.inputStream().use { properties.load(it) }
    }
    val path =
        properties.getProperty("sdk.dir")
            ?: System.getenv("ANDROID_HOME")
            ?: System.getenv("ANDROID_SDK_ROOT")
    path?.takeIf { it.isNotBlank() }?.let(::File)
}

/** What is wrong with [dir], or `null` when it can build this project. */
fun sdkProblem(dir: File?): String? {
    if (dir == null) {
        return "no Android SDK is set (no sdk.dir, ANDROID_HOME or ANDROID_SDK_ROOT)"
    }
    if (!dir.isDirectory) {
        return "the folder does not exist"
    }
    val platforms = dir.resolve("platforms").list()?.filter { it.startsWith("android-") }
    if (platforms.isNullOrEmpty()) {
        return "no SDK platform is installed in platforms/"
    }
    if (!dir.resolve("licenses/android-sdk-license").isFile) {
        return "the SDK licences are not accepted (no licenses/android-sdk-license)"
    }
    val ndk = dir.resolve("ndk")
    if (!ndk.isDirectory || ndk.list().isNullOrEmpty()) {
        return "no NDK is installed in ndk/ (Flutter needs the NDK for its plugins)"
    }
    return null
}

sdkProblem(androidSdkDir)?.let { problem ->
    throw GradleException(
        """
        The Android SDK cannot build this app: $problem.
          SDK: ${androidSdkDir?.absolutePath ?: "(none)"}

        Fix it in one of these ways:
          1. Use the local SDK this project may already have:
                 ./packaging/android/build-apk.sh --release
          2. Put an SDK in place and let the script find it:
                 ./packaging/android/setup-sdk.sh .toolchain/android-sdk
          3. Point at an SDK you already have:
                 export ANDROID_HOME=/path/to/android-sdk
                 flutter build apk --release

        The script sets ANDROID_HOME only for its own run; your flutter config is
        not touched. See README.md, "Build from source".
        """.trimIndent(),
    )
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

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
