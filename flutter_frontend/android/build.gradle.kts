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
/* Removed forced evaluation of the :app project to avoid premature configuration that can trigger Android NDK checks
   (which caused the error about missing source.properties). If you need to make tasks depend on :app, add task
   dependencies at execution time within the relevant project or specific tasks instead of forcing project evaluation. */

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
