import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.sheersh.zap"
    compileSdk = 37
    ndkVersion = "29.0.14206865"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.sheersh.zap"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 28
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildFeatures {
        resValues = true
    }

    flavorDimensions.add("environment")
    productFlavors {
        create("dev") {
            dimension = "environment"
            applicationIdSuffix = ".dev"
            resValue("string", "app_name", "Zap Dev")
        }
        create("prod") {
            dimension = "environment"
            resValue("string", "app_name", "Zap")
        }
    }

    // Native libs and dex stay uncompressed (the minSdk 28 default), so the
    // platform maps them straight from the APK instead of extracting a second
    // copy at install. That needs 16 KB-aligned ELF segments; the release lane
    // runs scripts/check_16kb_page_alignment.py on the AAB before upload.
    packaging {
        dex {
            useLegacyPackaging = false
        }
        jniLibs {
            useLegacyPackaging = false
        }
    }

    // Load keystore info
    val keystoreProperties = Properties()
    val keystorePropertiesFile = rootProject.file("key.properties")
    val hasKeystore = keystorePropertiesFile.exists()
    if (hasKeystore) {
        keystoreProperties.load(FileInputStream(keystorePropertiesFile))
    }

    signingConfigs {
        if (hasKeystore) {
            create("release") {
                keyAlias = keystoreProperties["keyAlias"] as String?
                keyPassword = keystoreProperties["keyPassword"] as String?
                storeFile = keystoreProperties["storeFile"]?.let { file(it) }
                storePassword = keystoreProperties["storePassword"] as String?
            }
        }
    }

    buildTypes {
        release {
            if (hasKeystore) {
                signingConfig = signingConfigs.getByName("release")
            }
            // Enable code shrinking and obfuscation with R8
            isMinifyEnabled = true
            // Enable resource shrinking
            isShrinkResources = true
            // The optimize variant omits -dontoptimize so R8 can optimise DEX code.
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
    }
}

flutter {
    source = "../.."
}

// === zap_crypto: Rust AES-GCM for transfers ===
// Cross-compiles native/zap_crypto for each shipped ABI with the NDK's clang as
// linker and packages libzap_crypto.so as a jniLib. Without cargo or a rustup
// target the ABI is skipped and transfers fall back to the Dart cipher pool;
// release CI sets ZAP_REQUIRE_NATIVE_CRYPTO=1 to make that a build failure.
val zapCryptoDir = rootProject.file("../native/zap_crypto")
val zapCryptoJniLibs = layout.buildDirectory.dir("generated/zapCryptoJniLibs")
val zapCryptoCargoTarget = layout.buildDirectory.dir("zapCryptoCargo")
val zapCryptoNdk = androidComponents.sdkComponents.ndkDirectory
val zapCryptoMinSdk = 28

val buildZapCrypto = tasks.register("buildZapCrypto") {
    description = "Builds libzap_crypto.so for every shipped Android ABI."
    inputs.dir(zapCryptoDir.resolve("src"))
    inputs.files(zapCryptoDir.resolve("Cargo.toml"), zapCryptoDir.resolve("Cargo.lock"))
    inputs.property("requireNative", System.getenv("ZAP_REQUIRE_NATIVE_CRYPTO") ?: "")
    outputs.dir(zapCryptoJniLibs)
    val manifest = zapCryptoDir.resolve("Cargo.toml")
    val outRoot = zapCryptoJniLibs
    val cargoTarget = zapCryptoCargoTarget
    val ndk = zapCryptoNdk
    doLast {
        val require = System.getenv("ZAP_REQUIRE_NATIVE_CRYPTO") == "1"
        fun skip(reason: String) {
            if (require) throw GradleException("zap_crypto: $reason")
            logger.warn("zap_crypto: $reason; using the Dart cipher pool.")
        }
        fun run(vararg cmd: String, env: Map<String, String> = emptyMap()): Pair<Int, String> =
            try {
                val pb = ProcessBuilder(*cmd).redirectErrorStream(true)
                pb.environment().putAll(env)
                val proc = pb.start()
                val text = proc.inputStream.bufferedReader().readText()
                proc.waitFor() to text
            } catch (e: java.io.IOException) {
                -1 to (e.message ?: "")
            }

        val installed = run("rustup", "target", "list", "--installed")
        if (installed.first != 0) return@doLast skip("rustup/cargo not found")
        val os = System.getProperty("os.name").lowercase()
        val host = when {
            os.contains("windows") -> "windows-x86_64"
            os.contains("mac") -> "darwin-x86_64"
            else -> "linux-x86_64"
        }
        val clangSuffix = if (os.contains("windows")) ".cmd" else ""
        val llvmBin = ndk.get().asFile.resolve("toolchains/llvm/prebuilt/$host/bin")
        // ABI to (Rust triple, NDK clang prefix).
        val abis = mapOf(
            "arm64-v8a" to ("aarch64-linux-android" to "aarch64-linux-android"),
            "armeabi-v7a" to ("armv7-linux-androideabi" to "armv7a-linux-androideabi"),
            "x86_64" to ("x86_64-linux-android" to "x86_64-linux-android"),
        )
        for ((abi, pair) in abis) {
            val (triple, clang) = pair
            if (!installed.second.lines().contains(triple)) {
                skip("rustup target $triple not installed ($abi)")
                continue
            }
            val linker = llvmBin.resolve("$clang$zapCryptoMinSdk-clang$clangSuffix")
            val linkerVar = "CARGO_TARGET_${triple.uppercase().replace('-', '_')}_LINKER"
            val (code, log) = run(
                "cargo", "build", "--release", "--locked", "--lib",
                "--manifest-path", manifest.path,
                "--target", triple,
                "--target-dir", cargoTarget.get().asFile.path,
                env = mapOf(linkerVar to linker.path),
            )
            if (code != 0) throw GradleException("zap_crypto build failed for $abi:\n$log")
            val built = cargoTarget.get().asFile.resolve("$triple/release/libzap_crypto.so")
            built.copyTo(outRoot.get().asFile.resolve("$abi/libzap_crypto.so"), overwrite = true)
        }
    }
}

// The SourceSet API takes files, not Providers; the task above fills it.
android.sourceSets.getByName("main").jniLibs.srcDir(zapCryptoJniLibs.get().asFile)
tasks.matching { it.name.startsWith("merge") && it.name.endsWith("JniLibFolders") }
    .configureEach { dependsOn(buildZapCrypto) }

// A release build without key.properties would be silently unsigned and
// could not be uploaded, so stop it unless an unsigned build is asked for.
gradle.taskGraph.whenReady {
    val buildsRelease = allTasks.any { task ->
        task.project == project &&
            (task.name.startsWith("assemble") || task.name.startsWith("bundle")) &&
            task.name.endsWith("Release")
    }
    val allowUnsigned = System.getenv("ZAP_ALLOW_UNSIGNED_RELEASE") == "true"
    if (buildsRelease && !rootProject.file("key.properties").exists() && !allowUnsigned) {
        throw GradleException(
            "Release builds need android/key.properties. " +
                "Set ZAP_ALLOW_UNSIGNED_RELEASE=true for a local unsigned build."
        )
    }
}

val firebaseCoreProject = project(":firebase_core")
val firebaseSdkVersion = firebaseCoreProject.findProperty("FirebaseSDKVersion") as String

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
    implementation("androidx.core:core-ktx:1.19.1")
    implementation(platform("com.google.firebase:firebase-bom:$firebaseSdkVersion"))
    implementation("com.google.firebase:firebase-database")
}
