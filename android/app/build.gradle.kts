import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

                                                                        
                                                                    
val keyProps = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}
val hasReleaseKey = keyProps.getProperty("storeFile") != null

val isReleaseBuild = gradle.startParameter.taskNames.any { it.contains("release", ignoreCase = true) }

                                                                            
                                                                        
if (isReleaseBuild && !hasReleaseKey) {
    throw GradleException(
        "android/key.properties is missing: refusing to sign a release build with the debug key. " +
            "Create the keystore and key.properties first (see SECURITY.md)."
    )
}

                                                                         
                                                                        
                                                                               
if (isReleaseBuild && System.getenv("FOGGY_MIRRORS_FIRST") == "1" &&
    System.getenv("FOGGY_ALLOW_MIRRORS_RELEASE") != "1") {
    throw GradleException(
        "Release builds must not use FOGGY_MIRRORS_FIRST=1 (unverified mirrors). " +
            "Build the release on a network that reaches google()/mavenCentral(), " +
            "or set FOGGY_ALLOW_MIRRORS_RELEASE=1 if you accept that risk."
    )
}

android {
    namespace = "com.example.foggy"
                                                                               
    compileSdk = maxOf(flutter.compileSdkVersion, 36)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "app.foggy.mobile"
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                storeFile = rootProject.file(keyProps.getProperty("storeFile"))
                storePassword = keyProps.getProperty("storePassword")
                keyAlias = keyProps.getProperty("keyAlias")
                keyPassword = keyProps.getProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
                                                                              
            if (hasReleaseKey) {
                signingConfig = signingConfigs.getByName("release")
            }
        }
    }
}

flutter {
    source = "../.."
}