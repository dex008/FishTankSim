# FishTankSim for Android

A tiny native shell that runs the same TankSim web app full-screen in a WebView.
Everything is bundled in the APK: the web app, vendored Three.js, the molly GLB
models/textures, legacy galleries and assets. No web server and no internet
site are needed at runtime.

## Ready-to-install APK

The repo root contains a debug-signed build:

```
../dist/FishTankSim-0.2.3-debug.apk
```

Version 0.2.3 keeps the temporary molly-only roster (11 variants, 5–7 cm) and adds intermittent loose schooling plus animated tail/dorsal/anal fins via baked `_FIN` vertex weights; all web assets including `assets/fish/molly/` are bundled and loaded at boot.
Install it with:

```bash
adb install -r ../dist/FishTankSim-0.2.3-debug.apk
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
  `https://appassets.androidplatform.net/assets/www/index.html`; that makes ES
  modules, import maps, `fetch` and WebGL textures work exactly as in the
  browser. All 11 molly GLBs under `assets/fish/molly/` are bundled and loaded
  at boot (no `?models=0` skip anymore).
- Touch camera controls: one finger drags/orbits, two fingers pinch-zoom, and
  round **− / +** buttons at bottom center zoom in/out with a tap (zoom-in goes
  as close as 0.28× of the fitted camera distance).
- Files under `app/src/main/assets/www/` are generated copies from the main
  web app. After editing the web files, run from the repo root:

  ```bash
  node tools/sync-android-assets.mjs
  ```

  then rebuild the APK.

## Tested on a Tecno phone

A debug build was installed and tested on a **TECNO LJ8k** (Android 16, API 36,
WebView 158.0.8127.92):

- Cold launch, fullscreen landscape; frame rate settled at ~60 FPS after the
  first few loading frames.
- Tapping **Plants CARE** opened the care popover over the tank; it listed
  Rotala / Monte Carlo health and reasons, and tapping **Turn CO₂ ON** inside
  the popover started CO₂ injection and changed the advice to "wait for
  CO₂ to build up".
- Tapping **+** twice zoomed the camera in and tapping **−** twice zoomed back
  out; pinch-zoom uses the same pointer-handling code.
- v0.2: the compact HUD shows the tank selector, My Tanks button, light model and
  dimmer inside Tank setup; the **My Tanks** overlay and **New Tank** form fit the
  phone-landscape layout. The tank library uses WebView local storage, so created
  tanks persist between launches (the desktop browser test covers create / switch /
  rename / duplicate / delete / paused background tank / reload round-trip).
- On the phone version 0.2.0 was installed on top of 0.1.0 and launched for the
  final smoke test (`versionName='0.2.0'`, `versionCode=2`). A second tank was
  then created through the New Tank form on the phone, the app was force-stopped
  and relaunched, and My Tanks still showed both tanks — confirming WebView DOM
  storage persistence on-device.
- v0.2.1 backup/restore is verified on-device through the full reinstall cycle:
  My Tanks → Backup all tanks → save to Downloads via the system picker, uninstall
  the app, install 0.2.1 again, My Tanks → Restore from file → pick the backup →
  confirm, and both tanks are back (names, presets, active tank, light/substrate/
  CO₂ settings and plant health).
- v0.2.2 (temporary molly roster) was installed on the same phone: logcat reported
  `[tanksim] molly models loaded: 11/11` and
  `[tanksim] molly roster: 13 fish, 5.2-6.8 cm, 11 variants`; the zoom-in button
  was tapped six times to verify the closer 0.28× camera limit. Old backup JSONs
  from earlier sessions were deleted from the PC and the phone before this test.
- v0.2.3 (fin/tail animation + intermittent schooling) was installed and verified
  on the phone only: logcat reported `[tanksim] molly models loaded: 11/11 fin
  masks: 11/11` and `[tanksim] molly roster: 13 fish, 5.2-6.8 cm, 11 variants`;
  an 8-second on-device screen recording was inspected frame-by-frame and showed
  lagging tail sweep/foreshortening, dorsal sail flutter and loose regroup/solo
  swimming.

## Backup & restore internals

- `MainActivity.BackupBridge` is exposed to the WebView as `window.TankBackup`.
  - `exportBackup(filename, payload)` stages the JSON in the app cache and opens
    `ACTION_CREATE_DOCUMENT`; on success the chosen URI is written through
    `ContentResolver`.
  - `importBackup()` opens `ACTION_OPEN_DOCUMENT`; the selected file is read
    (max 5 MB) and handed to `window.__tankBackupResult('import','ok',text)`.
  - Results are returned to the page via `window.__tankBackupResult`, with
    `ok`, `cancel` or `error` status. The native side also keeps the last result
    in a pending queue (`pullPendingBackupResult` / `ackBackupResult`) because
    the WebView can be suspended or recreated while the system picker is in
    front. If the immediate callback is lost, the page pulls the queued result
    once it is ready, opens My Tanks if needed, and shows the restore preview
    instead of silently dropping the action.
- The browser fallback uses a Blob download and a hidden `<input type="file">`
  plus a paste-text restore path. Both paths share the same JSON backup format
  (`format: "fishtanksim-backup"`, `backupVersion: 1`), validated by
  `parseBackupText` in `src/tanks.js`.
- Restoring replaces the current library (after preview and a second
  confirmation), rebuilds the active tank runtime, and persists everything.
- No Android storage permissions are required — the system picker grants access
  to just the chosen file.

To repeat the test on any authorized phone (USB debugging on, RSA prompt
accepted):

```bash
node tools/test-android-device.mjs
```

The helper re-installs the APK, launches it, wakes the screen, saves
`screenshots/android-device.png` and prints relevant WebView/logcat lines. If
no authorized device is visible it prints phone USB-debugging instructions
(including Tecno HiOS steps). For wireless debugging, pair with
`adb pair <ip>:<pair-port>` and connect with `adb connect <ip>:<port>` first.

## Notes

- The APK is debug-signed for sideloading/testing. Create a signed release
  variant before publishing.
- A modern Android System WebView (Chromium 89+) is required for import maps;
  this is standard on current Android phones.
- The compact responsive HUD kicks in below 840 px wide or below 500 px tall.
- The app declares the INTERNET permission because Android WebView expects it
  for its network stack, but every asset is served locally and no external
  site is loaded.
- After changing web files, run `node tools/sync-android-assets.mjs` before
  rebuilding so the bundled copy stays in sync; otherwise the APK keeps the
  previous web build.
- The helper writes a full logcat dump to `tools/android-device-logcat.txt`
  (gitignored) for debugging.
