# Stage 22 — Android APK rebuild and static verification

Date: 2026-12-22 (Asia/Jakarta)

## Built artifact

- Source tree: production HEAD `2ef76b2` (Stage 21 lamp audit) plus the Stage-22
  icon setting described below.
- Command:
  `Godot_v4.8-stable_win64_console.exe --headless --path godot --export-debug "Android" godot/build/android/TankSimGodotPrototype-debug.apk`
- Export exit: **0**; `[DONE] export`.
- APK: `godot/build/android/TankSimGodotPrototype-debug.apk` (gitignored), copied
  to `dist/TankSimGodot-0.2.3-debug.apk` (tracked deliverable).
- Size: **41,702,314 bytes**.
- SHA-256: `96baae2194adfd3b9bd782d7d5014965337edb9b0be042cf7b10f7875a03feb4`.

## Package verification

`apksigner verify --verbose --print-certs` exit **0**:

- Verifies; APK Signature Scheme **v2** and **v3** true; v1 false.
- 1 signer; debug certificate CN=Godot, RSA 2048.
- Certificate SHA-256:
  `047090b70b1ca0e693e00056e69a24f7f83787053550b9f2a7081bbb615056f3`.

`aapt2 dump badging` exit **0**:

- package `com.dex008.tanksimgodot`, versionCode `2`,
  versionName `0.2.3-godot`.
- label `TankSim Godot`; minSdk **24**, targetSdk **36**.
- native-code **arm64-v8a** only.
- ZIP contents include `lib/arm64-v8a/libgodot_android.so`,
  `lib/arm64-v8a/libc++_shared.so`, `assets/project.binary`, compiled `.gdc`
  scripts including `data.gdc`/`world.gdc`/`molly_hybrid_visual.gdc`,
  `molly_hybrid.gdshader`, molly atlases and imported scenes.

## App icon fix

The first export succeeded but Godot printed:

`ERROR: No project icon specified. Please specify one in the Project Settings`
plus `aapt2` warning about missing `mipmap-anydpi-v26/themed_icon.xml`.

Stage 22 added a generated 512×512 RGBA fish/tank icon at `godot/icon.png`,
set `application/config/icon="res://icon.png"` in `project.godot`, and set
`application/icon="res://icon.png"` in the Android export preset. Re-exported
APK (above hash/size) has no export `No project icon` error. `aapt2` still
prints a non-fatal warning about the Godot template's `themed_icon` resource;
package badging reports normal icons and signature verification passes.

## Device test status — NOT run

`adb devices -l` listed **no attached devices**. No Android emulator is
installed (`emulator.exe -list-avds` unavailable / no emulator binary). So
physical-phone verification of the new APK is still **pending**:

- install/launch on TECNO LJ8k or another ARM64 Android phone;
- confirm Stage 14–18 swim motion renders correctly under GL ES 3.2 / Mali;
- touch orbit/pinch, UI panels, SAF backup/restore;
- FPS measurement and logcat error count.

Earlier device evidence in README (60 FPS, touch/SAF) belongs to the
2026-12-17 APK and must not be treated as validation of this new build.

## Automated regression after icon/config changes

11 suites green: core/world/ui PASS; molly 789/0; molly_hybrid 552/0;
hybrid_tank 56/0; lighting_equipment 34/0; hybrid_swim 46/0;
hybrid_pectoral 39/0; hybrid_fin_flex 30/0; hybrid_triposr_core 21/0.
