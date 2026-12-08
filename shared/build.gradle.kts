plugins {
    kotlin("multiplatform") version "2.5.0"
    kotlin("plugin.serialization") version "2.5.0"
}

// Kotlin/Native can mismatch Unicode-normalized paths when selecting KLIBs to export.
providers.environmentVariable("DERIVED_FILE_DIR").orNull?.let { derivedFileDir ->
    layout.buildDirectory.fileValue(File(derivedFileDir, "kmp-shared"))
}

kotlin {
    listOf(iosArm64(), iosSimulatorArm64()).forEach { target ->
        target.binaries.framework {
            baseName = "Shared"
            isStatic = true
        }
    }

    sourceSets {
        val ktorVersion = "3.6.2"

        commonMain.dependencies {
            implementation("io.ktor:ktor-client-core:$ktorVersion")
            implementation("org.jetbrains.kotlinx:kotlinx-serialization-json:1.11.0")
        }

        commonTest.dependencies {
            implementation(kotlin("test"))
            implementation("io.ktor:ktor-client-mock:$ktorVersion")
            implementation("org.jetbrains.kotlinx:kotlinx-coroutines-test:1.11.0")
        }

        iosMain.dependencies {
            implementation("io.ktor:ktor-client-darwin:$ktorVersion")
        }
    }
}
