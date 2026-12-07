# R8/ProGuard keep rules for Therayu (release shrinking)

# Flutter engine + plugins
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }
-dontwarn io.flutter.embedding.**

# WebRTC (flutter_webrtc) — JNI-referenced, must not be stripped
-keep class org.webrtc.** { *; }
-dontwarn org.webrtc.**

# flutter_local_notifications (Gson/reflection)
-keep class com.dexterous.** { *; }
-keep class com.google.gson.** { *; }
-keepattributes *Annotation*, Signature, InnerClasses, EnclosingMethod

# flutter_foreground_task
-keep class com.pravera.** { *; }

# Keep native methods
-keepclasseswithmembernames class * { native <methods>; }

# Keep Parcelable CREATORs and enum values
-keepclassmembers class * implements android.os.Parcelable { public static final ** CREATOR; }
-keepclassmembers enum * { public static **[] values(); public static ** valueOf(java.lang.String); }

