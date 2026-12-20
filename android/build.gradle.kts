import java.util.Properties

// Sign3: load the artifact repository credentials from the project-root .env file.
val envProperties = Properties()
val envFile = rootProject.file("../.env")
if (envFile.exists()) {
    envFile.inputStream().use { envProperties.load(it) }
    println(".env file loaded successfully.")
} else {
    println("Error: .env file not found.")
}

allprojects {
    repositories {
        google()
        mavenCentral()

        val sign3RepoUrl = envProperties.getProperty("SIGN3_REPO_URL") ?: ""
        val sign3Username = envProperties.getProperty("SIGN3_USERNAME") ?: ""
        val sign3Password = envProperties.getProperty("SIGN3_PASSWORD") ?: ""
        if (sign3RepoUrl.startsWith("https://") && sign3Username.isNotEmpty() && sign3Password.isNotEmpty()) {
            maven {
                url = uri(sign3RepoUrl)
                credentials {
                    username = sign3Username
                    password = sign3Password
                }
            }
        } else {
            println("Error: Invalid repository URL or missing credentials in .env file.")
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
