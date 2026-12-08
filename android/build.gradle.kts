allprojects {
    repositories {
                                                                           
        val mirrorsFirst = System.getenv("FOGGY_MIRRORS_FIRST") == "1"
        if (mirrorsFirst) {
            maven { url = uri("https://maven.myket.ir") }
            maven { url = uri("https://en-mirror.ir") }
        }
        google()
        mavenCentral()
        if (!mirrorsFirst) {
            maven { url = uri("https://maven.myket.ir") }
            maven { url = uri("https://en-mirror.ir") }
        }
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