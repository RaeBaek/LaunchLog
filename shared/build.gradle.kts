plugins {
    kotlin("multiplatform") version "2.5.0"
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
}
