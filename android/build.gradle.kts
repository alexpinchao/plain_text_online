rootProject.layout.buildDirectory = file("../build")

subprojects {
    project.evaluationDependsOn(":app")

    plugins.withId("com.android.library") {
        val android = extensions.getByName("android")
        try {
            val setNamespace = android.javaClass.getMethod("setNamespace", String::class.java)
            val getNamespace = android.javaClass.getMethod("getNamespace")
            if (getNamespace.invoke(android) == null) {
                val ns = when (project.name) {
                    "isar_flutter_libs" -> "dev.isar.isar_flutter_libs"
                    "path_provider_android" -> "io.flutter.plugins.pathprovider"
                    "shared_preferences_android" -> "io.flutter.plugins.sharedpreferences"
                    "flutter_secure_storage" -> "com.it_nomads.fluttersecurestorage"
                    else -> project.name.replace("-", "_")
                }
                setNamespace.invoke(android, ns)
            }
        } catch (_: Exception) {
        }
    }
}

tasks.register<Delete>("clean") {
    delete(layout.buildDirectory)
}