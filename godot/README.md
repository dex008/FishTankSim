# TankSim — Godot 4.8 prototype (experimental)

This folder is a standalone **Godot 4.8** engine-portability trial for TankSim.
It is not the shipping app: TankSim v0.2.3 still ships as the Three.js/WebGL +
Android WebView app described in the root README. The prototype answers "how
easily can TankSim move to Godot and export to several platforms?" without
touching the shipping app.

![Godot prototype running on desktop](../screenshots/godot-desktop.png)

![Godot prototype running on the TECNO LJ8k](../screenshots/godot-android.png)

## What the prototype contains

- **One tank scene** (45 × 30 × 30 cm, 40 L-style proportions; 1 scene unit =
  1 dm): glass box, dark silicone frame and hood, glowing LED strip, sand bed,
  three rocks, four ribbon-plant clusters, moss balls, bubble stream, directional
  + omni lighting and a dark teal environment. The bubble stream is bounded to
  the water column (particles die out before reaching the tank rim).
- **All 11 balloon molly variants** from `assets/fish/molly/` — one fish of each
  variant, 5.1–6.9 cm adults, loaded as imported GLB scenes.
- **Fin/tail shader** (`shaders/molly_fish.gdshader`), ported from the web
  shader: head→tail body wave, tail hinge swing with lagging tips, flared dorsal
  quiver, softer anal/pelvic follow, alpha-scissor cutout, clearcoat. The web
  app's custom `_FIN` attribute becomes standard `COLOR_0` (R = tail, G = dorsal,
  B = anal/pelvic); `COLOR` is read in the Godot vertex shader.
- **Loose schooling behavior:** separation, alignment, cohesion, shoal mood,
  intermittent solo roaming timers, wandering, soft wall/floor/surface steering,
  rate-limited heading turns, banking, and a per-fish tail-beat throttle.
  (There is no tank simulation yet, so the web app's food / low-O2 / stress
  reactions and burst-and-coast are not ported.)
- **Camera and input:** auto-orbit, drag to orbit (mouse on desktop, touch on
  Android), mouse-wheel / two-finger pinch to zoom, close-up range down to
  `fitDist × 0.28` and out to `fitDist × 1.65`.
- **HUD:** title, count/size subtitle, controls hint and FPS label.
- **Reproducible asset conversion:** `tools/prepare_assets.py` (standard
  library only) copies `_FIN` → `COLOR_0`, extracts the embedded base-colour PNG
  into `assets/textures/`, and strips embedded PBR data (the custom shader
  replaces it).
- **Android export preset** in `export_presets.cfg`: arm64-v8a debug APK,
  package `com.dex008.tanksimgodot`.

The whole 3D scene is built at runtime by `main.gd`; `main.tscn` only holds the
root node with that script. There is no editor-built scene yet.

## Verified locally (2026-12-17)

| Check | Result |
|---|---|
| Engine | Godot **4.8.stable.official.6b1d9928d** |
| Windows desktop | OpenGL 3.3.0 — Compatibility, Intel Arc 140V; **60 FPS** (1280×720) |
| Fish loaded (desktop) | **11/11**, 11 variants, 5.05–6.93 cm; no script or shader errors |
| Headless smoke test | Passes: loads the scene and all 11 fish, then prints `smoke OK` |
| Android device | TECNO **LJ8k** (Android 16), **OpenGL ES 3.2**, ARM Mali-G615 MC2 |
| Android APK | Debug, **34.5 MB**, arm64-v8a, prebuilt template, debug-signed; installs and launches |
| Android runtime | **59–61 FPS**; Godot log shows 11/11 fish loaded; no Godot errors in logcat |
| Android touch orbit | Verified with an `adb shell input swipe`: before/after screenshots show a new camera side and the tank remains visible |
| Bubble stream | Confined inside the tank on both desktop and TECNO screenshots; no particles rise past the rim/hood |

![Before touch orbit](../screenshots/godot-android.png)

Not automated-tested on device: two-finger pinch zoom (implemented) and desktop
wheel/mouse-orbit input paths (implemented, same camera math as the verified
touch orbit).

### Local Godot setup notes

- Engine binaries: `C:\Users\eddys\Godot\Godot_v4.8-stable_win64.exe` and
  `Godot_v4.8-stable_win64_console.exe`.
- Export templates: `%APPDATA%\Godot\export_templates\4.8.stable` (installed from
  `Godot_v4.8-stable_export_templates.tpz`, verified archive).
- Android SDK: `C:\Android\Sdk`; **Build-Tools 36.1.0** was installed with
  `sdkmanager` (Godot 4.8 requires it; 34/35/36.0 were already present).
- Godot Editor Settings: `export/android/android_sdk_path` was pointed at
  `C:/Android/Sdk` (the previous path did not exist). The original file is kept
  at `%APPDATA%\Godot\editor_settings-4.8.tres.bak-tanksim`. Java SDK was
  already set to `C:\jdk17\jdk-17.0.20.1+1` and the debug keystore to Godot's
  own `keystores/debug.keystore` (alias `androiddebugkey`, password `android`).
- `rendering/textures/vram_compression/import_etc2_astc=true` is enabled in
  `project.godot`; Android export refuses to run without it.
- `.godot/`, `build/` and `*.log` are ignored by `godot/.gitignore`.

## Run, test and export

Commands below are PowerShell on Windows; adapt paths for other machines. A
fresh machine needs Godot 4.8, the matching export templates, an Android SDK
with Build-Tools 36.1.0 (plus platform tools) and JDK 17+.

```powershell
# Once after changing assets/fish/molly; needs only Python 3:
python godot\tools\prepare_assets.py

# Import assets, then run the project (desktop window):
$godot = 'C:\Users\eddys\Godot\Godot_v4.8-stable_win64.exe'
& $godot --headless --import --path godot
& $godot --path godot

# Headless logic smoke test (quits by itself):
$env:GODOT_SMOKE = '1'
& $godot --headless --path godot --quit-after 120
Remove-Item Env:\GODOT_SMOKE

# Desktop screenshot after 3 seconds, then quit:
$env:GODOT_CAPTURE = "$PWD\godot\preview.png"
$env:GODOT_CAPTURE_AFTER = '3.0'
& $godot --path godot --rendering-driver opengl3 --resolution 1280x720
Remove-Item Env:\GODOT_CAPTURE, Env:\GODOT_CAPTURE_AFTER

# Android debug APK (requires templates + SDK path in Editor Settings):
& $godot --headless --path godot --export-debug "Android" `
    "$PWD\godot\build\android\TankSimGodotPrototype-debug.apk"
adb install -r godot\build\android\TankSimGodotPrototype-debug.apk
```

The debug APK is signed with the debug keystore configured in Godot. Before
publishing, make a signed release build (and an AAB for Play) with your own
release keystore. Export presets for desktop, Web, iOS or Linux are **not**
configured/tested in this prototype yet, although the 4.8 export templates are
installed locally.

## What is still missing for a full port

- One hard-coded tank only: no tank library, presets/selectors, save/load,
  backup/restore or Android Storage Access Framework bridge.
- Simplified scenery: no procedural aquascape/equipment library, light-model
  catalog, dimmer simulation, fish gallery or photo-skin tool.
- No water chemistry (O₂/CO₂/ammonia/temperature), feeding, stress, plant
  health/growth, filter/aerator/CO₂/light controls, maintenance, breeding or
  economy; fish behavior currently has no food/low-O₂/stress responses.
- No audio, menu/pause/editor UI, or UI theme beyond four HUD labels.
- Fin deformation covers the current 11 models' baked weights. Godot ignores
  custom glTF attributes other than standard channels; if future fish need more
  detail, author vertex colours/UV channels or real armature bones in Blender.
  (The Blender working sources are in the local, untracked `_molly_tmp/`.)
- Android was tested as a debug APK on one device. Release/AAB signing, iOS,
  Web and desktop exports, launcher icons, adaptive icon/splash and UI safe-area
  handling are still to be done. The debug APK is 34.5 MB vs the shipping
  WebView debug APK's ~10.8 MB; a release build will differ.

## Porting takeaway

Godot 4.8 is viable for this project: the same 11 GLBs and the fin/tail shader
run at ~60 FPS on the TECNO phone and on desktop, touch orbit works, and one
command produces a working Android APK. The remaining porting effort is mostly
the non-fish app: tank/library state, save/backup, aquascape, equipment,
simulation and UI. Keeping the current WebView app shipping while building a
Godot port incrementally is the low-risk path.
