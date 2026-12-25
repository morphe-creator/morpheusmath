# ML Kit Text Recognition — optional language modules referenced by the plugin
# but not bundled unless explicitly added. Suppress R8 missing-class errors.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
-dontwarn com.google.mlkit.vision.text.devanagari.**

-keep class com.google.mlkit.** { *; }
# GMS (step 1, 2026-10-31): was "-keep class com.google.android.gms.** { *; }".
# Now only the public (non-internal) GMS packages are kept. com.google.android.gms.internal.**
# (AdMob / ML Kit / Firebase Auth obfuscated zz* classes) is left to R8 + the SDKs' own consumer rules
# (play-services-basement/ads/auth-base etc. already keep SafeParcelable, DynamiteApi, ClientApi...).
# Revert: restore proguard-rules.pro.bak_20261031a.
-keep class com.google.android.gms.actions.** { *; }
# Ads SDK publishes precise consumer rules (ClientApi, mediation adapters,
# WorkManagerUtil, MobileAds, NativeAd, etc.). The previous package-wide retain
# prevented normal R8 shrinking/optimization/obfuscation of 659 mapped classes.
# Keep all known startup/storage/Flutter guards below; release smoke is required.
-keep class com.google.android.gms.ads_identifier.** { *; }
-keep class com.google.android.gms.appset.** { *; }
-keep class com.google.android.gms.auth.** { *; }
-keep class com.google.android.gms.base.** { *; }
-keep class com.google.android.gms.cloudmessaging.** { *; }
-keep class com.google.android.gms.common.** { *; }
-keep class com.google.android.gms.dynamic.** { *; }
-keep class com.google.android.gms.dynamite.** { *; }
-keep class com.google.android.gms.fido.** { *; }
-keep class com.google.android.gms.location.** { *; }
-keep class com.google.android.gms.measurement.** { *; }
-keep class com.google.android.gms.measurement_base.** { *; }
-keep class com.google.android.gms.security.** { *; }
-keep class com.google.android.gms.signin.** { *; }
-keep class com.google.android.gms.stats.** { *; }
# Tasks SDK already includes the same keep rule in its own consumer configuration.

# WorkManager/Room: keep so R8 does not strip WorkDatabase_Impl (startup crash).
-keep class androidx.work.** { *; }
-keep class androidx.room.** { *; }
-keep class * extends androidx.room.RoomDatabase { *; }
-keep class androidx.work.impl.WorkDatabase_Impl { *; }
-keep class androidx.startup.** { *; }
-dontwarn androidx.work.**

# Flutter plugins (Pigeon/Kotlin coroutine bridges): R8 stripped SharedPreferencesApiRegistrar.getAll in 0.1.4+24 -> stuck on splash.
-keep class io.flutter.plugins.** { *; }
-keep class io.flutter.plugins.sharedpreferences.** { *; }
-keep class dev.flutter.pigeon.** { *; }
-keep class io.flutter.embedding.** { *; }
# Embedding code mentions Play Core split install classes. This app does not ship them.
-dontwarn com.google.android.play.core.**
-keepclassmembers class kotlin.coroutines.Continuation { *; }
-keepattributes Signature,*Annotation*,InnerClasses,EnclosingMethod

# shared_preferences_android 2.5+ uses Jetpack DataStore + coroutines.
-keep class androidx.datastore.** { *; }
-keep class kotlinx.coroutines.** { *; }
-dontwarn kotlinx.coroutines.**
-keep class com.google.firebase.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.app.** { *; }
-keep class io.flutter.util.** { *; }
-keep class com.google.android.play.core.** { *; }
