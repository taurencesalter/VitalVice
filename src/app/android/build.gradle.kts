plugins {
    id("com.android.application") version "8.7.2" apply false
    id("org.jetbrains.kotlin.android") version "2.1.20" apply false
    id("com.google.gms.google-services") version "4.4.5" apply false
    id("com.google.firebase.crashlytics-gradle") version "3.1.3" apply false
}

allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://storage.googleapis.com/download.flutter.io") }
    }
}

val unifiedBuildDir = rootProject.layout.buildDirectory.dir("../../../../../build").get()
rootProject.layout.buildDirectory.set(unifiedBuildDir)

subprojects {
    project.layout.buildDirectory.set(unifiedBuildDir.dir(project.name))
}

tasks.register("clean", Delete::class) {
    delete(rootProject.layout.buildDirectory)
}
