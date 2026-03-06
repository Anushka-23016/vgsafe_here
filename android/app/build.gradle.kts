plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    // Note: KSP is removed for the demo as we discussed
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.vision_guard"
    compileSdk = 36

    kotlin {
        jvmToolchain(17)
    }

    defaultConfig {
        applicationId = "com.example.vision_guard"
        minSdk = 24
        targetSdk = 36
        versionCode = 1
        versionName = "1.0"
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }
}

dependencies {
    implementation("androidx.camera:camera-camera2:1.3.1")
    implementation("com.google.android.material:material:1.12.0")
    implementation("org.jetbrains.kotlin:kotlin-stdlib:2.2.20")

    // ML Kit & Camera
    implementation("androidx.camera:camera-camera2:1.3.1")
    implementation("com.google.mlkit:face-detection:16.1.6")
    implementation("androidx.camera:camera-view:1.3.1")
    implementation("androidx.camera:camera-lifecycle:1.3.1")

    // Lifecycle (required for LifecycleService)
    implementation("androidx.lifecycle:lifecycle-service:2.8.4")
    implementation("androidx.lifecycle:lifecycle-runtime-ktx:2.8.4")
    implementation("androidx.lifecycle:lifecycle-process:2.8.4")
}