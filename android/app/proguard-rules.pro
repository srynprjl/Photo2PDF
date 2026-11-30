# R8 strips what nothing refers to, which is what makes the release APK
# smaller. The Flutter engine and the embedding are reached from native code
# and from the generated plugin registrant, so their names have to survive.

-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-keep class com.sysnefo.photo2pdf.** { *; }

# The embedding carries the code for Play's deferred components, which this app
# does not use and does not depend on. R8 treats the absent classes as an error
# in full mode; this tells it they are expected to be missing.
-dontwarn com.google.android.play.core.**

# Kotlin metadata and the annotations the plugins read at runtime.
-keepattributes *Annotation*, Signature, InnerClasses, EnclosingMethod
