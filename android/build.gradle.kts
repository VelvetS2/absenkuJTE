allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

subprojects {
    val projectOverride = this
    val configureSdk = {
        if (projectOverride.extensions.findByName("android") != null) {
            val android = projectOverride.extensions.getByName("android")
            try {
                android.javaClass.getMethod("setCompileSdk", Int::class.javaPrimitiveType ?: Integer.TYPE).invoke(android, 36)
            } catch (e: Exception) {
                try {
                    android.javaClass.getMethod("compileSdkVersion", Int::class.javaPrimitiveType ?: Integer.TYPE).invoke(android, 36)
                } catch (ex: Exception) {}
            }

            // Automatically resolve missing namespace for older plugins (like isar_flutter_libs)
            try {
                val getNamespace = android.javaClass.getMethod("getNamespace")
                val currentNamespace = getNamespace.invoke(android)
                if (currentNamespace == null) {
                    val manifestFile = projectOverride.file("src/main/AndroidManifest.xml")
                    if (manifestFile.exists()) {
                        val manifestText = manifestFile.readText()
                        val match = Regex("package=\"([^\"]+)\"").find(manifestText)
                        if (match != null) {
                            val packageName = match.groupValues[1]
                            val setNamespace = android.javaClass.getMethod("setNamespace", String::class.java)
                            setNamespace.invoke(android, packageName)
                        }
                    }
                }
            } catch (e: Exception) {
                // Ignore if method is not available
            }
        }
    }
    if (projectOverride.state.executed) {
        configureSdk()
    } else {
        projectOverride.afterEvaluate {
            configureSdk()
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
