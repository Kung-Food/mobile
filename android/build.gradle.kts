import java.util.Base64

// Here, so that a plain `flutter run` or `build` embeds Cronet too; cronet_http reads it as a dart-define.
subprojects {
    if (name == "cronet_http") {
        beforeEvaluate {
            val define = Base64.getEncoder().encodeToString("cronetHttpNoPlay=true".toByteArray())
            val given = findProperty("dart-defines") as String?
            extra["dart-defines"] = listOfNotNull(given, define).joinToString(",")
        }
    }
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
