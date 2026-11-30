import java.net.URI
import java.util.Base64
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

val releasePropertiesFile = rootProject.file("key.properties").takeIf { it.isFile }
gradle.taskGraph.whenReady {
    if (allTasks.none { it.project == project && it.name.contains("Release") }) return@whenReady
    val apiUrl = providers.gradleProperty("dart-defines").orNull.orEmpty().split(',')
        .mapNotNull { runCatching { Base64.getDecoder().decode(it).decodeToString() }.getOrNull() }
        .singleOrNull { it.startsWith("API_URL=") }?.substringAfter('=')
    val uri = runCatching { apiUrl?.let(URI::create) }.getOrNull()
    val host = uri?.host?.lowercase()?.trimEnd('.')
    if (uri?.scheme?.lowercase() !in setOf("http", "https") || host == null ||
        host in setOf("localhost", "[::1]") || host.startsWith("127.")) {
        throw GradleException("Android release requires a non-local API_URL. Pass --dart-define-from-file=env.json with the production API URL.")
    }
    if (releasePropertiesFile == null)
        throw GradleException("Android release requires android/key.properties. Provide it with the release keystore path and credentials.")
}
android {
    namespace = "com.worshiplog.apps"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions { jvmTarget = JavaVersion.VERSION_17.toString() }
    defaultConfig {
        applicationId = "com.worshiplog.apps"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }
    releasePropertiesFile?.let { propertiesFile ->
        val properties = Properties()
        propertiesFile.inputStream().use(properties::load)
        signingConfigs.create("release") {
            storeFile = file(properties.getProperty("storeFile"))
            storePassword = properties.getProperty("storePassword")
            keyAlias = properties.getProperty("keyAlias")
            keyPassword = properties.getProperty("keyPassword")
            enableV1Signing = true
        }
    }
    buildTypes.named("release") { signingConfig = signingConfigs.findByName("release") }
}
flutter { source = "../.." }
dependencies { coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4") }
