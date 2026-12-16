# FishTankSim for Android

A tiny native shell that runs the same TankSim web app full-screen in a WebView.
Everything is bundled in the APK: the web app, vendored Three.js, fish skins and
the galleries. No web server and no internet site are needed at runtime.

## Ready-to-install APK

The repo root contains a debug-signed build:

```
../dist/FishTankSim-0.1.0-debug.apk
```

Install it with:

```bash
adb install -r ../dist/FishTankSim-0.1.0-debug.apk
```

or copy it to the phone and open it (allow installing unknown apps). It is
landscape-only, API 26+ (Android 8.0+), target SDK 35.

## Rebuild from source

Requirements: JDK 17 or newer, Android SDK with platform 35 and build-tools
35, and network access the first time Gradle downloads the Android Gradle
Plugin (or an Android Studio installation).

From this folder:

```bash
# Windows
gradlew.bat assembleDebug

# macOS / Linux
./gradlew assembleDebug
```

APK output: `app/build/outputs/apk/debug/app-debug.apk`.

Open the `android/` folder in Android Studio as an alternative. Create
`local.properties` with `sdk.dir=...` if your SDK is not auto-detected.

## How it works

- `MainActivity.java` creates a full-screen WebView, hides the system bars,
  keeps the screen on and intercepts requests through `WebViewAssetLoader`.
- The web app is loaded from the local origin
  `https://appassets.androidplatform.net/assets/www/index.html`; that makes
  ES modules, import maps, `fetch` and WebGL textures work exactly as in the
  browser.
- Files under `app/src/main/assets/www/` are generated copies from the main
  web app. After editing the web files, run from the repo root:

  ```bash
  node tools/sync-android-assets.mjs
  ```

  then rebuild the APK.

## Notes

- The APK is debug-signed for sideloading/testing. Create a signed release
  variant before publishing.
- A modern Android System WebView (Chromium 89+) is required for import maps;
  this is standard on current Android phones.
- The compact responsive HUD kicks in below 840 px wide or below 500 px tall.
- The app declares the INTERNET permission because Android WebView expects it
  for its network stack, but every asset is served locally and no external
  site is loaded.
