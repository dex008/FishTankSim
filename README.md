# FishTankSim

An interactive freshwater aquarium simulator: a real-time 3D planted tank with
swimming fish, a small water-chemistry simulation, and a fullscreen idle mode
that works like a screensaver. Built with Three.js, no build step required.

**v0.2 adds a tank library:** keep several tanks, choose from eight fixed sizes
(nano cube through 90 L), switch the active tank from the HUD or My Tanks, and
give every tank its own substrate, filter, CO₂ system, light model with dimmer,
fish roster, aquascape and water chemistry. Background tanks pause; everything
is autosaved locally. **v0.2.1 adds portable backup & restore:** save the whole
library to one JSON file (Android system file picker; browser download/file
input/paste) and restore it after reinstalling the app. **v0.2.3** temporarily
replaces all tank fish with the built balloon molly GLB models (11 variants,
5–7 cm adults, intermittent loose schooling, animated fins/tail). See
[`docs/ROADMAP.md`](docs/ROADMAP.md) for the agreed plan toward editors, a larger
species catalog and deeper simulation.

![Shallow stream tank running in TankSim v0.2](screenshots/tank-stream.png)

![Tank library with multiple saved tanks](screenshots/tank-library.png)

![Scenery gallery](screenshots/scenery-gallery.png)

## Run it

Requirements: Node.js 18+ and a browser. No install or build step, and **no
internet connection is needed** — Three.js 0.160 is vendored in `vendor/`.
(Only the optional photo-to-skin workbench's photo upload is local; everything
runs from disk.)

```bash
npm start
# or: node server.js 8080
```

Then open **http://127.0.0.1:8080/**.

Controls:

- **Drag** to orbit; **scroll**, **pinch**, or the on-screen **− / +** buttons to zoom (close-up allowed; min/max clamped)
- **F** fullscreen
- **S** screensaver mode (UI hides; camera drifts slowly)
- Idle for 60 seconds to enter screensaver mode automatically
- **Tank selector** (top-left) switches the active tank; **My Tanks** opens the
  library (create, view, rename, duplicate, delete)
- Dashboard buttons: **Feed**, **Light**, **Filter**, **Aerator**, **CO₂**, **Liquid fert**
- **Plants** row is clickable: it opens a care popover that names the limiting factor for each unhappy species and what to do (turn CO₂/light on or raise the dimmer, root tabs, liquid fertilizer)
- **Tank setup** panel (bottom-left): per-tank live selectors for **Substrate**, **Filter**, **CO₂ system**, **Light** model and a **Dimmer** slider (0–100%)
- Deep links, e.g. `?substrate=black&filter=canister&co2=diy&light=pendant&dim=70` (choices: `substrate=natural|white|black|soil|gravel`; `filter=hob|hobCanister|canister|filterBox|fishToilet`; `co2=none|diy|pressurized`; `light=nanoClip|slimLed|fullSpectrum|pendant|twinBar`; `dim=0..100`)
- `?dist=3.4&pitch=0.10&yaw=0.55&still=1` gives a fixed close-up camera

## Android app

A ready-to-install debug APK is in [`dist/FishTankSim-0.2.3-debug.apk`](dist/FishTankSim-0.2.3-debug.apk)
(about 10.8 MB):

```bash
adb install -r dist/FishTankSim-0.2.3-debug.apk
# or copy the APK to the phone and open it (allow installing unknown apps)
```

- Minimum Android 8.0 (API 26), target SDK 35, landscape fullscreen, keeps the
  screen on, auto-hides UI into screensaver mode after 60 s (tap to wake).
- The whole web app — `src/`, `vendor/` Three.js, fish skins and galleries — is
  bundled inside the APK and served locally through `WebViewAssetLoader`; no
  web server and no internet site is loaded.
- Native shell source lives in [`android/`](android/README.md). Built with AGP
  8.9.1, Gradle 8.11.1, JDK 17+ and Android SDK 35. Open the folder in Android
  Studio or run `cd android && ./gradlew assembleDebug` (on Windows
  `gradlew.bat assembleDebug`).
- After editing anything in the web app, re-sync the Android assets before
  rebuilding: `node tools/sync-android-assets.mjs`.
- The bundled APK is debug-signed for sideloading/testing; make a signed
  release build before publishing to a store.
- Touch layout: below 840 px wide or 500 px tall the HUD switches to a compact
  phone-landscape layout; the tank selector and **My Tanks** sit under the title,
  tap **Plants** for care advice, drag the tank to orbit, pinch or use the round
  **− / +** buttons to zoom. The library and New Tank form are touch-friendly and
  do not auto-open the keyboard.
- **Tested on a TECNO LJ8k** (Android 16 / API 36, WebView 158.0.8127.92):
  installed, cold-launched, running at ~58–60 FPS after loading; touch tests
  verified the Plant care popover and its **Turn CO₂ ON** action, **− / +** zoom,
  the compact tank/lighting setup, and the **My Tanks** overlay. I created a
  second tank on the phone, force-stopped and relaunched the app, and the library
  still listed both tanks with the new one active. Tank library data is stored
  with WebView DOM storage. (The old `?models=0` skip is gone; all 11 molly GLBs
  are bundled and loaded in parallel.)
- **v0.2.1 backup/restore was tested end-to-end on the phone:** My Tanks →
  **Backup all tanks** → saved `fishtanksim-backup-20261216-1533.json` in Downloads
  through the Android system picker; **`adb uninstall`** cleared the app data;
  installed 0.2.1 fresh; My Tanks → **Restore from file** → picked the JSON from
  Downloads → the restore preview showed 2 tanks → **Replace my tanks** restored
  both tanks with `Normal 40 L` active. The result is saved as
  `screenshots/android-library.png` below.
- One-command device test (after connecting an authorized ADB phone):
  `node tools/test-android-device.mjs` — installs the APK, launches it, waits
  10 s, saves `screenshots/android-device.png` and prints relevant logcat lines.
- Background tanks are paused while you view another tank; the roadmap covers
  later background simulation with offline catch-up.

![FishTankSim running on a TECNO LJ8k in landscape](screenshots/android-device.png)

![My Tanks overlay on the TECNO — two tanks restored after a reinstall](screenshots/android-library.png)

![Backup saved via the Android system file picker on the TECNO](screenshots/android-backup-saved.png)

![New Tank form on the TECNO — fits without forcing the keyboard](screenshots/android-newtank.png)

![Plant care advice on the TECNO after tapping Plants](screenshots/android-care.png)

![Zoomed-in camera using the on-screen + button on the TECNO](screenshots/android-zoom-in.png)

More pages:

- [Fish gallery](http://127.0.0.1:8080/tools/fish-gallery.html) — the three fish
  species large and rotating (`?spin=0` for a still side view)
- [Scenery gallery](http://127.0.0.1:8080/tools/scenery-gallery.html) — every
  stone, wood and plant type side by side
- [Photo → skin workbench](http://127.0.0.1:8080/tools/fish-skin.html) — extra
  tool for making a fish skin from a photo

## Godot port (full feature parity)

[`godot/`](godot/README.md) is a complete **Godot 4.8** port of the TankSim
v0.2.3 simulator, maintained alongside the shipping Three.js/WebView app:
tank library with 8 presets, new/duplicate/rename/delete tank, water chemistry,
feeding and dosing, plant care for all 10 species, all 11 molly GLB variants
with the fin/tail shader, 5 substrates, 5 stones, 5 woods, 5 filters, 3 CO₂
systems, 5 light fixtures with dimmer, caustics/rays/bubbles/dust, screensaver,
autosave and format-compatible backup/restore using the native Android SAF file
picker. Desktop and the TECNO LJ8k both run it at 60 FPS (OpenGL Compatibility
/ GLES 3.2); Android touch UI, SAF backup and restore were exercised on device.
A ready-to-install debug APK is in
[`dist/TankSimGodot-0.2.3-debug.apk`](dist/TankSimGodot-0.2.3-debug.apk)
(34.6 MB, arm64-v8a).
See [`godot/README.md`](godot/README.md) for the feature list, tests, setup
commands and remaining visual/scope differences.

**Next milestone (agreed):** Godot-only development of a molly breeding mode —
dynamic base molly (normal + balloon, age stages, male/female), modular fins,
genetics-driven colour/patterns, livebearer breeding, mutations and strain
locking; new tanks can be stocked from a chosen strain. Design docs:
[plan](godot/docs/molly_breeding_plan.md) ·
[genetics](godot/docs/genetics_spec_v1.md) ·
[base asset](godot/docs/base_asset_spec_v1.md) ·
[prompt pack](godot/docs/nano_banana_prompts_v1.md) ·
[strain catalog](godot/data/molly/strains_catalog.json).

![Full Godot port running on the TECNO LJ8k](screenshots/godot-android.png)

## Tanks, sizes and lighting (v0.2)

### Tank presets (8)

| Preset | Category | W×D×H (cm) | Gross L | Water L | Default light |
|---|---|---|---:|---:|---|
| Nano cube | Nano | 25×25×30 | 18.8 | 17 | Nano clip LED |
| Mini | Mini | 35×25×30 | 26.3 | 24 | Nano clip LED |
| Shallow stream | Shallow stream | 60×30×20 | 36.0 | 32 | Slim LED bar |
| Normal 30 L | Normal | 40×25×30 | 30.0 | 27 | Slim LED bar |
| Normal 40 L | Normal | 45×30×30 | 40.5 | 36 | Full-spectrum planted LED |
| Normal 45 L | Normal | 50×30×30 | 45.0 | 41 | Full-spectrum planted LED |
| Normal 60 L | Normal | 60×30×35 | 63.0 | 57 | Pendant LED |
| Normal 90 L | Normal | 60×40×38 | 91.2 | 82 | Twin-tube LED bar |

Units are decimetres (1 scene unit = 10 cm), so gross volume in litres is
`w × h × d`. Nominal labels (e.g. "60 L") are preserved while the UI shows actual
dimensions and water volume. Every preset also seeds a compatible starter fish
roster, substrate, filter, CO₂ system, light and dimmer. **Free sandbox:** no
prices, currency or unlock requirements yet.

### Tank library

- **My Tanks** (top-left) opens an overlay with a card per tank. Each card has a
  tank-shape thumbnail, editable name, preset/dimensions/water volume, fish count,
  light model/dimmer and **View / Duplicate / Delete** actions (delete needs a
  second confirming tap; the last tank cannot be deleted).
- The HUD **tank selector** switches the active tank instantly. Switching hides
  the previous scene and shows the cached runtime for the new tank.
- **+ New tank** opens a wizard: name, preset, light, substrate, filter and CO₂.
  Changing the preset pre-fills that preset's defaults. The first time a tank is
  viewed, its scene is built; later switches reuse the cached scene.
- Each tank owns its own water chemistry, plant health, fish roster, growth/decay
  timers, layout, substrate, equipment and lighting. **Only the viewed tank is
  simulated** — background tanks are paused and resume exactly where they stopped.
- Autosave: state is written to `localStorage` (browser and Android WebView DOM
  storage) on edits, every ~4 s during simulation, on switching, and when the app
  goes to the background. Reloading restores all tanks and the active one. First
  launch seeds one normal 40 L tank.
- Tank scenes are scaled from the curated 45×30×30 cm design to each preset's
  dimensions; hardscape, plants, equipment, fish spawn bounds, caustics and camera
  fit all follow the actual tank size. Per-style layout templates and a custom-size
  wizard are planned in the editor phase.
- **Backup & restore** inside **My Tanks**: **Backup all tanks** writes one JSON
  file containing every tank (preset, layout seed, fish roster, settings, water
  chemistry and plant health). On Android this opens the system file picker
  (Storage Access Framework; no storage permission needed); in a browser it
  downloads a file. **Restore from file** opens the picker/file input, previews
  the backup, then replaces the current library on confirmation. A paste-text
  fallback lives under “Restore by pasting backup text”. Backups are
  reinstall-safe if you keep the file outside the app (Downloads, Drive, SD card).

  ![Backup preview in My Tanks before confirming a restore](screenshots/backup-preview.png)

- A subtle bug in frame timing was fixed in v0.2: fish now travel at their intended
  slow burst-and-coast pace, with the slower body/tail stroke and fin flutter matched
  to that pace.

### Lighting catalog (5 models)

| Model | Power | Coverage | Relative strength | Intended tanks |
|---|---:|---:|---:|---|
| Nano clip LED | 8 W | 30 cm | 0.85 | Nano / Mini |
| Slim LED bar | 18 W | 45 cm | 0.97 | 30–45 cm |
| Full-spectrum planted LED | 30 W | 55 cm | 1.12 | 40–60 cm |
| Pendant LED | 45 W | 65 cm | 1.25 | 60–90 L |
| Twin-tube LED bar | 55 W | 70 cm | 1.38 | 90 L |

Select a light model and dimmer (0–100%) per tank in **Tank setup**. Each model
has its own 3D fixture (clip arm, slim bar, deep-spectrum housing, suspended
pendant with wires, or twin-tube bar) and emitter strips that visibly dim/turn off.

Effective plant light = model strength × coverage relative to tank width × depth
factor (shallow tanks receive more light per watt) × dimmer. That value drives the
plant simulation and the care popover, so a nano clip LED on a 90 L tank is
genuinely too weak: the care card suggests raising the dimmer, turning the light
on, or upgrading the model. The main **Light: ON/OFF** button still works; the
dimmer and model are edited per tank.

![Nano cube with its clip light](screenshots/tank-nano.png)

![Normal 90 L with the twin-tube LED bar](screenshots/tank-90.png)

See [`docs/ROADMAP.md`](docs/ROADMAP.md) for Phases 0–2 details, decisions and the
next phases (editor, catalog expansion and deep simulation).

## What is in the tank

### Fish — temporary balloon molly roster (v0.2.3)
All fish in every tank now render as **balloon molly** models from
[`assets/fish/molly/`](assets/fish/molly/): 11 built GLBs across Dalmatian,
Calico, Lemonhead and Sakura strains, with round, veil and lyre tails. Fish are
**5–7 cm long** (0.50–0.70 scene units) and are assigned variants in
catalog order, so Normal 40 L shows all 11 and Normal 90 L mixes 18 mollies.
The old procedural tetra / platy / angelfish code and photo skins are no longer
loaded by the app (they remain only for the legacy `tools/fish-gallery.html`).

Existing library records and backups stay compatible: the old hidden fish
counts only size the roster. Mollies loosely shoal intermittently and take short
solo roams (varying shoal mood; separation, alignment, cohesion), with smooth
rate-limited turns, banking and a visible body-to-tail swim wave,
but every fish is drawn with a molly model. Tail, dorsal and anal/pelvic fin regions carry
baked per-vertex `_FIN` weights: the tail swings around its peduncle hinge with
lagging, foreshortening tips, the dorsal sail ripples/flutters, and the anal and
pelvic fins follow more softly. The molly GLBs use 512² RGBA embedded textures,
alpha-tested fin cutouts, clearcoat and the same vertex swim shader. See
[`assets/fish/README.txt`](assets/fish/README.txt) for the catalog and size notes.
A real molly-only roster, genetics and breeding are planned for later phases.

![Demo tank with the temporary molly roster](screenshots/molly-tank.png)

### Stones (5)
Seiryu stone, Dragon stone (Ohko), Lava rock, Manten stone, Ryuoh stone.
Each has displaced geometry, colour/pore/vein texture and a normal map.

### Wood (5)
Driftwood/bogwood, Spider wood, Manzanita wood, Malaysian driftwood, Cholla
wood (pale hollow tube with alpha-tested holes).

### Substrates (5, switchable live)
Natural sand, White sand, Black sand, Aqua soil and River gravel. Textured and
normal-mapped; the sand has visible grains and the soil/gravel are made of
rounded granules and pebbles.

The bed now sits **inside the glass** (flush with the bottom, just inside the
walls) instead of being a slab underneath the tank. Its top is a 120×76
heightfield with sculpted dunes and islands — two back islands under the
hardscape, two front dunes and a centre-front mound — plus valley shading so
the contours read clearly. Rocks, wood, carpet patches and rooted plants are
placed on the local surface height, and the fish floor rises above the tallest
crest. The bed keeps its shape when you switch texture.

![Contoured sand bed inside the tank with dunes and shaded hollows](screenshots/substrate-contours.png)

### Equipment (switchable live in Tank setup)
Filters:

| Filter | Flow | Bio media | Power | Notes |
|---|---|---|---|---|
| Hang-on filter (HOB) | 300 L/h | 55% | 5 W | cheap, medium biological capacity |
| Hang-on canister filter | 420 L/h | 78% | 8 W | clear body with visible media trays on the rim |
| Canister filter | 600 L/h | 100% | 12 W | external canister + glass lily pipes inside |
| Filter box | 350 L/h | 62% | 6 W | internal box with slotted intake |
| Fish toilet | 280 L/h | 45% | 6 W | internal waste-trap filter, high mechanical pickup |

CO₂ systems:

- **None** — CO₂ button disabled, ~3 ppm ambient
- **DIY yeast + piping** — translucent tube to a diffuser, ~15 ppm target
- **Pressurised + diffuser** — green CO₂ piping + ceramic diffuser, ~28 ppm target

![River gravel with the Fish toilet filter and a pressurised CO₂ diffuser](screenshots/tank-fishtoilet-gravel.png)

### Plants (10)
Bucephalandra, Java fern, Egeria densa, Amazon frogbit (floating with roots),
Vallisneria, Anubias, Cryptocoryne wendtii, Rotala rotundifolia, Monte Carlo
carpet and Java moss. Leaves have per-species shapes, vein textures, and many
of them sway independently.

Each plant species also has **light, CO₂ and nutrient requirements** used by the
simulation. Low-tech plants (Bucephalandra, Java fern, Anubias, Java moss,
Cryptocoryne) are content with the light on and ambient CO₂; the high-tech
plants (Rotala, Monte Carlo) want CO₂ injection and feeding. Leaf colours
yellow/brown when a species is unhappy.

Feeding is split by plant type:

- **Root feeders** — Cryptocoryne, Vallisneria, Monte Carlo — draw from the
  substrate plus **root tabs** and nitrate. Aqua soil starts richer than sand.
- **Water-column feeders** — Bucephalandra, Java fern, Anubias, Java moss,
  Egeria, Amazon frogbit, Rotala — rely on **liquid fertilizer** plus nitrate.

Click the **Plants** row in the HUD to open the care popover. It names each
unhappy species, the limiting factors (low light / low CO₂ / low root or
water-column nutrients) and the action to take. The popover has working
**Liquid fertilizer**, **Root tabs**, **Turn CO₂ ON** and **Turn Light ON**
buttons. Hovering Plants also shows the per-species health percentages.

![Plant care popover with per-species status and quick actions](screenshots/care-panel.png)

## Simulation currently implemented

A once-per-second control loop drives the dashboard: temperature, pH, dissolved
oxygen, CO₂, ammonia, nitrite and nitrate.

- **Feeding** raises ammonia/nitrate; the dose is scaled by water volume, so a
  small nano tank gets a sharper spike per feeding than a 90 L tank. The installed
  **filter** converts wastes at a rate set by its biological media capacity; the
  aerator raises oxygen. Low oxygen makes fish rise and gasp.
- **Light** (on/off + model + dimmer) feeds plant growth, sets the visual
  illumination/caustics and drives nitrate consumption. Effective light uses the
  model's strength, coverage relative to tank width, a depth factor and dimmer;
  it is recalculated for the current tank and shown in the care advice when low.
- **CO₂** slowly builds toward the installed system's target (~28 ppm
  pressurised, ~15 ppm DIY), lowers pH, raises plant CO₂ availability and can
  lower oxygen when the aerator is off. Tiny CO₂ bubbles rise from the diffuser
  while it is running.
- **Liquid fertilizer** tops up water-column nutrients (and a little nitrate);
  **Root tabs** boost the substrate/root-feeder nutrient reserve. Both decay
  slowly, so root tabs are a long-lasting feed and liquid fertilizer needs
  re-dosing.
- **Plant health** is tracked per species from 0–100% based on available light,
  CO₂ and its type-appropriate nutrients. It rises/falls slowly and controls
  leaf tinting. Falling health shows as **needs care (n)**; opening the care
  popover explains exactly what to dose or switch.
- The fish state indicator, stripe fading and darting are driven from the water
  values. Fish use slow burst-and-coast travel with the body/tail flex animation
  matched to that pace.
- **Tank library/simulation scope:** one active tank is simulated at a time;
  inactive tanks are paused. Water chemistry, plant health, fertiliser/root-tab
  reserves and feeding timers are stored per tank and persisted locally.

Not built yet: the full editor/free placement, expanded species and equipment
catalog, compatibility warnings, background-tank catch-up simulation, breeding,
selling/economy and custom tank sizes. Those are staged in
[`docs/ROADMAP.md`](docs/ROADMAP.md).

## Project layout

```
index.html              tank page + HUD
src/main.js             shared renderer/camera, runtime manager, library UI, sim, fish
src/tanks.js            tank presets, record schema/normalisation, localStorage library
src/lighting.js         light catalog, effective-light formula, 3D fixtures
src/fishfactory.js      procedural fish anatomy, photo skins, fin shaders
src/aquascape.js        stone, wood and plant builders + layout
src/substrate.js        sand/soil/gravel contoured substrate beds
src/equipment.js        filters, CO2 systems and diffuser bubbles
src/style.css           HUD, library overlay and compact phone styling
docs/ROADMAP.md         agreed multi-tank / editor / catalog / sim plan
vendor/                 local Three.js 0.160 module + needed addons (offline)
assets/skins/           photo-derived fish skins (PNG)
android/                Android WebView wrapper project (see android/README.md)
dist/                   built APK (FishTankSim-0.2.3-debug.apk)
tools/make_skins.py     builds the skins from the reference photos
tools/fetch-refs.mjs    downloads the reference photos
tools/vendor-three.mjs  re-downloads the vendored Three.js files
tools/sync-android-assets.mjs  copies the web app into the Android assets
tools/test-android-device.mjs  installs + launches the APK on a connected phone
tools/make_android_icons.py    generates launcher icons
tools/refs/             reference photos + CREDITS.md
tools/fish-gallery.html
tools/scenery-gallery.html
tools/fish-skin.html    photo-to-skin workbench
server.js               tiny static server (no dependencies)
screenshots/            recent renders
```

Fish models live in `assets/fish/molly/` and are loaded by `MOLLY_CATALOG` in
`src/main.js`; see [`assets/fish/README.txt`](assets/fish/README.txt).

## Credits and licences

Fish skins are adapted from these Wikimedia Commons photos; the derived PNGs in
`assets/skins/` carry the same licences:

- **Neon tetra skin** — photo by Holger Krisp (Holleday), CC BY 3.0,
  [File:Neonsalmler Paracheirodon innesi.jpg](https://commons.wikimedia.org/wiki/File:Neonsalmler_Paracheirodon_innesi.jpg)
- **Platy skin** — photo by Usien, CC BY-SA 4.0,
  [File:Xiphophorus maculatus Platy.JPG](https://commons.wikimedia.org/wiki/File:Xiphophorus_maculatus_Platy.JPG)
  (`platy_skin.png` is a derivative and is distributed under CC BY-SA 4.0)
- **Angelfish skin** — photo by Versions111, CC BY 4.0,
  [File:Pterophyllum scalare 03.jpg](https://commons.wikimedia.org/wiki/File:Pterophyllum_scalare_03.jpg)

See [`tools/refs/CREDITS.md`](tools/refs/CREDITS.md) for full notes. The stones,
wood, plants, geometry and remaining textures are original procedural work.
The balloon molly GLBs were built from Gemini-generated 6-view reference sheets
supplied by the project owner; confirm redistribution rights before publishing.
Three.js 0.160 is MIT licensed and vendored under `vendor/` (its licence is in
`vendor/THREE-LICENSE.txt`).

If you publish or redistribute this project, keep the credits above visible and
respect the CC BY / CC BY-SA terms. No project-wide code licence has been chosen
yet.
