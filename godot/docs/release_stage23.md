# TankSim Godot Prototype — Stage 23 release package (0.2.3)

Date: 2026-12-22 (Asia/Jakarta). Source commit: the Stage-23 packaging commit
(on top of `e7d73a1`).

**Superseded 2026-12-22 by Stage-24 hotfix** (Plants-care value touch target,
distinct per-lamp beam profiles, solid lid → open rim). The rebuilt artifacts
in `dist/` now have these hashes: Windows ZIP
`b4b091ccfef52fcb5d729cd70f32602d16ff9fd1806900f8f00f45216039af2a`
(47,655,672 bytes), APK
`232b11db83799cf8fdf85d6996a0a3a7abdbc5e896ebdc1f5755a0fe2e41f611`
(41,706,410 bytes). See `stage24_ui_lighting_physics.md`.

## Deliverables

| File | Size (bytes) | SHA-256 |
|---|---:|---|
| `dist/TankSimGodot-0.2.3-windows-x64.zip` | 47,653,286 | `f5339e60038db12872703edc63ba1f6005bb1fbac143a427c48e1c04ddf1c930` |
| `dist/TankSimGodot-0.2.3-debug.apk` | 41,702,314 | `96baae2194adfd3b9bd782d7d5014965337edb9b0be042cf7b10f7875a03feb4` |

`dist/SHA256SUMS.txt` contains both checksums. The Windows ZIP contains:

- `TankSimGodot-0.2.3-windows-x64/TankSimGodotPrototype.exe` (98,569,728 bytes)
- `TankSimGodot-0.2.3-windows-x64/TankSimGodotPrototype.pck` (14,194,140 bytes)
- `TankSimGodot-0.2.3-windows-x64/TankSimGodotPrototype.console.exe` (193,225 bytes)

ZIP integrity checked with Python `zipfile.testzip()` → no bad member.

## Windows build verification

- Re-exported debug from the latest source (including Stage-21 lamp gains and
  Stage-22 icon/config): export exit 0, `[DONE] savepack`.
- Smoke run of exported `TankSimGodotPrototype.console.exe` with
  `GODOT_CAPTURE` under `fullSpectrum` completed exit 0:
  `molly roster: 13 fish, 1.7–6.4 cm, 13 variants (13 hybrid)` and capture
  saved 1280×720, no script/shader errors in smoke log.
- Screenshot refreshed: `docs/previews/molly_hybrid_tank_windows.png`.

## Android deliverable

Fresh arm64-v8a debug APK (Stage 22): `apksigner` v2+v3 verify OK,
`aapt2 dump badging` exit 0, package `com.dex008.tanksimgodot`,
versionName `0.2.3-godot`. Added project icon (`godot/icon.png`) removed the
Godot “No project icon specified” export error. Full static details are in
`android_stage22_verification.md`.

**Android physical-device follow-up (2026-12-22):** after the initial package
was built, the TECNO LJ8k became available via ADB. Installed the new APK
(hash verified), cold launch 1730 ms, touch zoom/orbit verified, Godot log
clean, settled SurfaceFlinger rate **60.0 FPS** (median 16.66 ms). Manual
pinch and SAF UI flows were not repeated. See `android_stage22_verification.md`.

## Included production highlights

- Hybrid photographic molly bodies and fin variants; procedural Body v3 is
  scratch-only and not shipped.
- Stage 12–13: alpha-edge smoothing/defringe and AgX tank highlight rolloff.
- Stage 14–18: tuned shader swim: stronger body S-wave, root-phase anchored
  tail/dorsal/anal/pelvic motion, pectoral scull tuning, stronger secondary
  flutter and per-ray membrane ripple. Static recipes remain static.
- Stage 19: 17-config × 2-phase max-amplitude stress pass; no new root
  detachment/tearing/penetration found.
- Stage 21: lamp audit; `twinBar.render_gain 1.36→1.18` and
  `nanoClip.render_gain 0.58→0.50` reduce overexposure while preserving lamp
  ordering tests.
- Stage 22: fresh Android APK + app icon.

## Regression

11 suites green after Stage-21/22 changes: core/world/ui PASS; molly 789/0;
molly_hybrid 552/0; hybrid_tank 56/0; lighting_equipment 34/0; hybrid_swim
46/0; hybrid_pectoral 39/0; hybrid_fin_flex 30/0; hybrid_triposr_core 21/0.

## Known limits still open

- Bright crescent at tail/dorsal roots and thin dorsal ridge highlight on the
  hybrid photo atlas at extreme close-up; Stage-20 atlas retouch deferred.
- Shader-driven deformation, no bone chain/collision/per-ray stiffness.
- Windows benchmark noisy (single solo Stage-18 run 92.25 FPS, worst 23.21 ms
  at 1280×720, 30 fish); not a hardware-normalised measurement.
- Android physical-device validation pending for this new APK.
- This is still a **debug** prototype package; no signed release AAB/Play
  Store build was produced.
