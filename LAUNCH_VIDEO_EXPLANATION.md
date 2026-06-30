# App Launch Video Explanation

This file explains why a video plays when the mobile app starts, which files control it, and which Android/Flutter techniques are used.

## Short Answer

The launch video is intentional. On Android, the app starts with a native Android `SplashActivity` before Flutter `MainActivity` opens. `SplashActivity` immediately plays `splash_video.mp4` while Flutter is loading in the background. When the video finishes and Flutter is ready, the app moves to `MainActivity`.

This is done to avoid a black screen or slow-looking startup while Supabase, Firebase, and Flutter initialization are happening.

## Main Files

| File | Purpose |
| --- | --- |
| `android/app/src/main/AndroidManifest.xml` | Makes `SplashActivity` the first Android screen launched from the app icon. |
| `android/app/src/main/kotlin/com/dex/client/dex_client_app/SplashActivity.kt` | Plays the native video and pre-warms Flutter in the background. |
| `android/app/src/main/res/raw/splash_video.mp4` | The actual video file shown on launch. |
| `android/app/src/main/kotlin/com/dex/client/dex_client_app/MainActivity.kt` | Opens the real Flutter app and uses the pre-warmed Flutter engine if available. |
| `android/app/src/main/res/values/styles.xml` | Defines `SplashTheme`, `LaunchTheme`, and fullscreen/black startup styling. |
| `android/app/build.gradle.kts` | Adds AppCompat dependency required by `SplashActivity`. |
| `lib/main.dart` | Flutter entry point. Initializes Supabase and Firebase after the native splash has already started. |
| `lib/screens/splash/splash_screen.dart` | Flutter-side splash/session check screen. It does not play the video. |

## Startup Flow

1. User taps the app icon.
2. Android reads `AndroidManifest.xml`.
3. `SplashActivity` opens first because it has the `MAIN` and `LAUNCHER` intent filter.
4. `SplashActivity` creates a fullscreen native `VideoView`.
5. `VideoView` plays `android/app/src/main/res/raw/splash_video.mp4` with volume muted.
6. At the same time, `SplashActivity` creates a Flutter engine in a background thread.
7. The Flutter engine runs the normal Dart entry point from `lib/main.dart`.
8. `lib/main.dart` initializes Supabase and Firebase, then runs `DexClientApp`.
9. When the video completes, `SplashActivity` opens `MainActivity`.
10. `MainActivity` uses the cached/pre-warmed Flutter engine if it exists.
11. Flutter continues with `lib/screens/splash/splash_screen.dart`, checks session/login state, then routes to login or dashboard.

## Techniques Used

### Native Android Splash Screen

The video is not played by Flutter. It is played by Android native Kotlin code in `SplashActivity.kt`. This makes the video appear immediately before Flutter fully starts.

### Android `VideoView`

`SplashActivity.kt` uses `android.widget.VideoView` to play the MP4 file from the Android `res/raw` folder.

### Raw Android Resource

The video file is stored here:

```text
android/app/src/main/res/raw/splash_video.mp4
```

Android packages this file inside the APK/AAB as a raw resource and the app loads it with:

```kotlin
R.raw.splash_video
```

### Fullscreen Immersive Mode

`SplashActivity.kt` hides the status bar and navigation bar during the video so the splash looks fullscreen.

### Manual Center-Crop Scaling

The code calculates the video size compared to the screen size and resizes the `VideoView` so the video fills the screen, similar to `BoxFit.cover` in Flutter.

### Flutter Engine Pre-Warming

While the video is playing, `SplashActivity.kt` creates a `FlutterEngine` and starts Dart execution early. This is called pre-warming.

Purpose:

- Reduce black screen after the video.
- Let Flutter start loading while the video is visible.
- Make transition from video to app feel faster.

### Flutter Engine Cache

The pre-warmed engine is stored using `FlutterEngineCache` with this ID:

```text
splash_pre_warmed_engine
```

`MainActivity.kt` checks if that cached engine exists. If it exists, the app uses it. If not, Flutter does a normal cold start instead of crashing.

### No Transition Animation

`SplashActivity.kt` starts `MainActivity` with `Intent.FLAG_ACTIVITY_NO_ANIMATION` and calls `overridePendingTransition(0, 0)` so the video-to-Flutter transition is smoother.

### Flutter Session Splash

After Android video splash finishes, Flutter still has a separate splash screen in `lib/screens/splash/splash_screen.dart`. This screen is black and only checks session, biometric login, network, force update, and where to navigate next.

## Why It Was Built This Way

The code comments show the goal clearly:

- Play the video natively and immediately.
- Warm Flutter in the background while the video is running.
- Avoid a black screen after the video.
- Keep `MainActivity` as `FlutterFragmentActivity` because `local_auth` biometric features need it.

## If You Want To Replace The Video

Replace this file with a new MP4 using the same name:

```text
android/app/src/main/res/raw/splash_video.mp4
```

Keep the file small and optimized because it is bundled inside the app and increases APK/AAB size.

## If You Want To Disable The Video

Do not just delete the MP4 file. The Android code references `R.raw.splash_video`, so deleting it without changing code will break the Android build.

Safe approach:

1. Change `AndroidManifest.xml` so `MainActivity` is the launcher activity instead of `SplashActivity`.
2. Remove or stop using `SplashActivity.kt`.
3. Remove the `res/raw/splash_video.mp4` file only after the code no longer references it.
4. Test startup, biometric login, and push notification behavior after the change.

## Important Notes

- This implementation is currently Android native code.
- I did not find an equivalent iOS native video splash implementation.
- The Flutter app itself does not use `video_player` for this launch video.
- The video is muted in code with `mp.setVolume(0f, 0f)`.
- If Flutter is not ready when the video ends, the code restarts the video until Flutter becomes ready.
- If video playback fails, the code opens Flutter directly.
