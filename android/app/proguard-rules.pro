# Flutter
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Firebase
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }

# Supabase / OkHttp / Gson
-dontwarn okhttp3.**
-keep class okhttp3.** { *; }
-keep class com.google.gson.** { *; }

# local_auth (Biometric)
-keep class androidx.biometric.** { *; }

# Keep Flutter plugin registrant
-keep class com.dex.android.GeneratedPluginRegistrant { *; }

# Play Core SplitInstall (R8 missing classes fix)
-keep class com.google.android.play.core.splitcompat.** { *; }
-keep class com.google.android.play.core.splitinstall.** { *; }
-keep class com.google.android.play.core.tasks.** { *; }
