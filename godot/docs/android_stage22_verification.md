# Stage 22 — Android APK rebuild and static verification

Date: 2026-12-22 (Asia/Jakarta)

> Stage-24 hotfix rebuilt the APK afterward (Plants-care touch value, distinct
> lamp beams, open rim). New APK SHA-256:
> `232b11db83799cf8fdf85d6996a0a3a7abdbc5e896ebdc1f5755a0fe2e41f611`.
> The Stage-22 measurements below remain valid for the Stage-22 APK; see
> `stage24_ui_lighting_physics.md` for the installed hotfix checks.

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

## Device test — RUN on 2026-12-22

The phone was initially not attached during export, then became visible via
ADB. First check showed the **old Dec-17 APK** was still installed
(`lastUpdateTime=2026-12-17 14:35:33`). Installed the Stage-22 APK with
`adb install -r` → `Success`; package lastUpdateTime became
`2026-12-22 09:38:45`. Pulled the installed base APK and its SHA-256 matched
the new build exactly (`96baae21…03feb4`).

Device: **TECNO LJ8k** (`LJ8k-OP`, Android 16, Mali-G615 MC2, GL ES 3.2).

- Cold launch `am start -W`: Status ok, TotalTime **1730 ms**.
- Godot log: OpenGL ES 3.2 / Mali-G615 MC2; `molly roster: 13 fish, 1.7–6.4 cm,
  13 variants (13 hybrid)`; no Godot script/shader error lines in the filtered
  `logcat -s godot` capture.
- Screenshot verified landscape TankSim UI + tank with the new icon/package:
  [Android Stage-22 screenshot](../docs/previews/molly_hybrid_tank_android_stage22.png).
- Touch zoom: two taps on the on-screen `−` button visibly zoomed the tank out
  (before/after screenshots). Touch orbit: `adb input swipe` on the tank
  visibly rotated the camera. (ADB input exercises the same touch path; manual
  two-finger pinch and full SAF backup/restore UI flow were not repeated in
  this pass.)
- FPS: `dumpsys gfxinfo` is not meaningful for the Godot native SurfaceView
  (0 HWUI frames). Used `dumpsys SurfaceFlinger --latency` on the BLAST
  SurfaceView layer while TankSim was confirmed foreground. First foreground
  sample was a transient ~44 FPS (127 desired frames / 2856 ms); after warm-up
  the settled sample was **60.0 FPS** — 126 actual frames / 2083.1 ms, median
  actual-present interval **16.66 ms**, max **16.81 ms**. Low-power was 0,
  thermal status normal (~64°C), so the earlier 44 FPS was warm-up/transient,
  not a steady-state regression.

Earlier Dec-17 device evidence (touch UI/SAF backup-restore) still belongs to
the old APK; this pass revalidated install/hash, cold launch, landscape
render, touch zoom/orbit, logcat and settled 60 FPS on the new build. Manual
pinch and SAF flows remain worth a human spot-check.

## Automated regression after icon/config changes

11 suites green: core/world/ui PASS; molly 789/0; molly_hybrid 552/0;
hybrid_tank 56/0; lighting_equipment 34/0; hybrid_swim 46/0;
hybrid_pectoral 39/0; hybrid_fin_flex 30/0; hybrid_triposr_core 21/0.
