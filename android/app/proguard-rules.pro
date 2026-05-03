# Flutter-specific ProGuard/R8 rules
# Keeps all Flutter framework classes needed at runtime

# Flutter
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }

# Dart FFI
-keep class dart.ffi.** { *; }

# Isar (local database)
-keep class dev.isar.** { *; }
-keep class com.example.plain_text_online.** { *; }

# Kotlin serialization (if used)
-keepattributes *Annotation*, InnerClasses
-dontnote kotlinx.serialization.AnnotationsKt
-keepclassmembers class kotlinx.serialization.json.** { *** Companion; }
-keepclasseswithmembers class kotlinx.serialization.json.** { kotlinx.serialization.KSerializer serializer(...); }
-keep,includedescriptorclasses class com.example.plain_text_online.**$$serializer { *; }
-keepclassmembers class com.example.plain_text_online.** { *** Companion; }
-keepclasseswithmembers class com.example.plain_text_online.** { kotlinx.serialization.KSerializer serializer(...); }

# General Android rules
-keepattributes Signature
-keepattributes *Annotation*
-keep class * extends com.google.protobuf.** { *; }

# Keep encryption-related classes (pointycastle, flutter_secure_storage)
-keep class org.bouncycastle.** { *; }
-keep class com.it_nomads.fluttersecurestorage.** { *; }
-dontwarn org.bouncycastle.**