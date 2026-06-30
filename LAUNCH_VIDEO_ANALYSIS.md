# Launch Video Analysis

This document explains why a video appears when the app launches on mobile, where it is configured, and how the code works.

## What Happens

When the Android app starts, it does not open Flutter directly first. It opens a native Android screen called `SplashActivity`.

`SplashActivity` plays a video before showing the real Flutter app.

The video file is:

```text
android/app/src/main/res/raw/splash_video.mp4
```

After the video finishes, the app opens Flutter `MainActivity`.

## Why The Video Plays

The video is used as a custom native splash screen.

Main purpose:

- Show branding immediately when the user opens the app.
- Hide Flutter startup loading time.
- Avoid a black screen while Flutter, Supabase, and Firebase initialize.
- Make the app startup feel smoother.

## Main Code Files

| File | What It Does |
| --- | --- |
| `android/app/src/main/AndroidManifest.xml` | Chooses which screen opens first when the app launches. |
| `android/app/src/main/kotlin/com/dex/client/dex_client_app/SplashActivity.kt` | Native Android activity that plays the launch video. |
| `android/app/src/main/res/raw/splash_video.mp4` | The video shown during app startup. |
| `android/app/src/main/kotlin/com/dex/client/dex_client_app/MainActivity.kt` | The real Flutter activity shown after the video. |
| `android/app/src/main/res/values/styles.xml` | Defines splash theme, fullscreen mode, and background style. |
| `lib/main.dart` | Flutter entry point. Initializes Supabase and Firebase. |
| `lib/screens/splash/splash_screen.dart` | Flutter splash/session screen after native video finishes. |

## Detailed Flow

1. User opens the app.
2. Android checks `AndroidManifest.xml`.
3. `SplashActivity` is launched first because it has the launcher intent filter.
4. `SplashActivity` creates a fullscreen `VideoView`.
5. `VideoView` loads `R.raw.splash_video`.
6. The video starts immediately and is muted.
7. At the same time, Flutter is started in the background using a pre-warmed engine.
8. Flutter runs `lib/main.dart`.
9. `main.dart` initializes Supabase and Firebase.
10. When the video finishes, `SplashActivity` opens `MainActivity`.
11. `MainActivity` uses the cached Flutter engine if it is ready.
12. Flutter shows `SplashScreen`, checks session/login state, then navigates to login or dashboard.

## Android Manifest Analysis

File:

```text
android/app/src/main/AndroidManifest.xml
```

This part makes `SplashActivity` the first screen:

```xml
<activity
    android:name="com.dex.client.dex_client_app.SplashActivity"
    android:exported="true"
    android:theme="@style/SplashTheme"
    android:screenOrientation="portrait"
    android:configChanges="orientation|keyboardHidden|screenSize">
    <intent-filter>
        <action android:name="android.intent.action.MAIN"/>
        <category android:name="android.intent.category.LAUNCHER"/>
    </intent-filter>
</activity>
```

Meaning:

- `MAIN` means this is an app entry point.
- `LAUNCHER` means this screen opens when the user taps the app icon.
- Because this is on `SplashActivity`, the video screen opens before Flutter.

## SplashActivity Analysis

File:

```text
android/app/src/main/kotlin/com/dex/client/dex_client_app/SplashActivity.kt
```

This file is responsible for the launch video.

Important tools/classes used:

- `AppCompatActivity`
- `VideoView`
- `MediaPlayer`
- `FlutterEngine`
- `FlutterEngineCache`
- `DartExecutor`

Important behavior:

- Makes the screen fullscreen.
- Creates a native Android `VideoView`.
- Loads `splash_video.mp4` from Android raw resources.
- Mutes the video.
- Scales the video to cover the screen.
- Starts Flutter in the background.
- Waits until both video and Flutter startup are ready.
- Opens `MainActivity` without transition animation.

## Video Loading

The video is loaded with this resource reference:

```kotlin
R.raw.splash_video
```

That points to:

```text
android/app/src/main/res/raw/splash_video.mp4
```

Android automatically creates `R.raw.splash_video` during build because the file is inside `res/raw`.

## Flutter Pre-Warming

`SplashActivity` creates Flutter before `MainActivity` opens.

This technique is called Flutter engine pre-warming.

Why it is used:

- Flutter startup can take time.
- Supabase and Firebase initialization can take time.
- The video gives the user something visual while Flutter prepares.
- When the video finishes, Flutter is already closer to ready.

The cached engine ID is:

```text
splash_pre_warmed_engine
```

## MainActivity Analysis

File:

```text
android/app/src/main/kotlin/com/dex/client/dex_client_app/MainActivity.kt
```

`MainActivity` is the real Flutter app container.

It checks if the pre-warmed Flutter engine exists:

```kotlin
FlutterEngineCache.getInstance().contains(SplashActivity.ENGINE_ID)
```

If it exists, `MainActivity` uses it.

If it does not exist, Flutter starts normally.

Important note:

`MainActivity` extends `FlutterFragmentActivity`, not plain `FlutterActivity`, because biometric login through `local_auth` needs fragment activity support.

## Flutter main.dart Analysis

File:

```text
lib/main.dart
```

Flutter starts here after the engine runs.

This file initializes:

- Flutter bindings.
- Portrait orientation lock.
- Supabase.
- Firebase Core.
- Firebase Messaging background handler.
- Riverpod `ProviderScope`.
- Main app widget `DexClientApp`.

Important point:

`main.dart` does not play the launch video. The video is already playing in native Android before Flutter UI appears.

## Flutter SplashScreen Analysis

File:

```text
lib/screens/splash/splash_screen.dart
```

This is not the video splash.

This screen appears after native Android splash finishes and Flutter UI is running.

It checks:

- Is there a current session?
- Is the user a valid client?
- Is biometric authentication enabled?
- Is biometric authentication successful?
- Is force update required?
- Is network available if session check fails?

Then it routes user to:

- Login screen.
- Dashboard screen.
- Error dialog.
- Biometric retry/logout dialog.

## Techniques Used

| Technique | Used For |
| --- | --- |
| Native Android activity | Show video before Flutter starts. |
| Android `VideoView` | Play MP4 launch video. |
| Android raw resource | Bundle video inside app package. |
| `MediaPlayer` listener | Detect video prepared/completed/error states. |
| Fullscreen immersive flags | Hide status/navigation bars during splash. |
| Manual center-crop sizing | Make video fill all screen sizes. |
| Flutter engine pre-warming | Start Flutter while video is playing. |
| `FlutterEngineCache` | Reuse the pre-started Flutter engine in `MainActivity`. |
| No activity animation | Make transition from video to app smoother. |
| Flutter Riverpod `ProviderScope` | Start app state management after Flutter opens. |

## Is This Good Or Bad?

This approach can be good for branding and hiding startup time.

Benefits:

- Fast visual feedback when app opens.
- Smooth startup experience.
- Less chance of user seeing a black screen.
- Flutter initialization happens while video is visible.

Risks:

- Video increases APK/AAB size.
- Android-only behavior unless iOS has separate implementation.
- If the video is too long, startup feels slow.
- If Flutter initialization is slow, video may replay.
- Native splash code is more complex than normal Flutter splash.

## Important Notes

- The video is Android native, not Flutter video player.
- The video has no sound because code sets volume to zero.
- If video playback fails, the app opens Flutter directly.
- If Flutter is not ready when the video ends, the video restarts.
- The current code does not show an iOS video splash implementation.

## How To Change The Video

Replace this file:

```text
android/app/src/main/res/raw/splash_video.mp4
```

Use the same file name unless you also change the Kotlin code.

Recommendation:

- Keep it short.
- Keep it compressed.
- Avoid large file size.
- Test on slow Android devices.

## How To Remove The Video Safely

Do not delete `splash_video.mp4` directly while Kotlin still references it.

Safe steps:

1. Move the `MAIN` and `LAUNCHER` intent filter from `SplashActivity` to `MainActivity` in `AndroidManifest.xml`.
2. Remove or stop using `SplashActivity.kt`.
3. Remove `R.raw.splash_video` references from Kotlin code.
4. Delete `android/app/src/main/res/raw/splash_video.mp4`.
5. Test app launch, login, biometric authentication, and Firebase notifications.

## Simple Summary

Your app plays a video at launch because Android opens `SplashActivity` first. That activity plays `splash_video.mp4` using native Android `VideoView`. While the video is playing, Flutter starts in the background. When the video finishes, Android opens `MainActivity`, and the Flutter app continues normally.
