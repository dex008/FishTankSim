# TankSim — full Godot 4.8 port

This folder is a **complete Godot 4.8 port of the TankSim v0.2.3 simulator**.
It is a standalone implementation that runs alongside the shipping Three.js +
Android WebView app (which is unchanged). All simulator features from the web
version are present: tank library, presets, simulation, fish, aquascape,
equipment, lighting, plant care, screensaver, autosave and backup/restore.

## Dokumentasi lengkap (Bahasa Indonesia)

- **PDF final (Stage 63)**:
  - [TankSim — Dokumentasi Pengguna & Referensi (34 halaman)](../dist/TankSim-Dokumentasi-Pengguna-v0.2.3.pdf)
  - [TankSim — Walkthrough & Panduan Bermain (22 halaman)](../dist/TankSim-Walkthrough-v0.2.3.pdf)
- **[Panduan Pengguna TankSim](docs/PANDUAN_PENGGUNA_TANKSIM.md)** — semua fitur
  yang bisa dimainkan: starter 2 pasang, pakan/satiety, waktu, breeding &
  genetika, Breeding Mode, Fish Card, misi, Care XP, grafis/audio, mobile,
  reset roster, dan batasan.
- **[Referensi Teknis TankSim](docs/REFERENSI_TEKNIS_TANKSIM.md)** — arsitektur,
  skema data, model runtime, shader, UI, audio, test suite, dan proses rilis.
- **[Indeks semua dokumen](docs/INDEX_DOKUMENTASI.md)** — katalog dokumen per
  topik dan per stage.

![Full TankSim HUD in Godot](<../screenshots/godot-desktop.png>)

![Plant care popover](<../screenshots/godot-care.png>)

![My Tanks library, new tank form and backup/restore](<../screenshots/godot-library.png>)

![Full Godot port running on the TECNO LJ8k](<../screenshots/godot-android.png>)

## Planned next milestone — Molly breeding mode (v0.3)

The agreed next direction is **Godot-only** development of a molly breeding
simulator: one dynamic molly base kit (normal + balloon body, age stages,
male/female, modular round/veil/lyre/butterfly tails, dorsal sail, longfin
pectoral fins, eye colours), colour/pattern generated from a genetic model,
livebearer breeding, germline vs somatic mutations, and strain locking. Free
breeding sandbox first; new tanks can be stocked from a chosen catalog strain.
The current v0.2.3 full simulator remains unchanged until the breeding work
lands.

- [Molly breeding plan](docs/molly_breeding_plan.md)
- [Genetics spec v1](docs/genetics_spec_v1.md)
- [Base asset spec v1](docs/base_asset_spec_v1.md)
- [Nano Banana reference prompt pack v1](docs/nano_banana_prompts_v1.md)
- [Draft strain catalog (26 canonical families, 145 aliases)](data/molly/strains_catalog.json)

## Feature parity with the Three.js simulator (v0.2.3)

### Tank library and persistence

- **8 presets**: Nano cube, Mini, Shallow stream, Normal 30 L, 40 L, 45 L,
  60 L and 90 L, with the exact dimensions, default fish rosters, lights,
  substrates, filters and CO₂ systems from `src/tanks.js`.
- **My Tanks** overlay: per-tank card with tank-shape thumbnail, editable name,
  preset/dimensions/water volume, fish count, light and dimmer, **View**,
  **Duplicate**, and two-tap **Delete** (the last tank cannot be deleted).
- **+ New tank** wizard: name, preset/size, light, substrate, filter and CO₂
  system; changing the preset fills preset defaults and suggests a unique name
  unless the name was edited.
- Switching tanks caches each built scene and keeps hidden tanks paused; only
  the tank you are viewing is simulated. The HUD tank selector switches the
  active tank.
- **Autosave** to `user://tanksim_library.json` on edits, every 4 s during
  simulation, on switching, on app background/focus loss and on exit. The record
  schema and library/backup JSON are compatible with the Three.js version
  (old record keys `tetra`/`platy`/`angel` still size the hidden fish groups).

### Water chemistry and feeding

The once-per-second loop ports the Three.js formulas: temperature, pH, O₂,
CO₂, NH₃, NO₂ and NO₃.

- **Feed**: 10 food pellets fall through the tank; fish break off to eat them.
  Ammonia and nitrate rise, scaled by water volume (small nano tanks spike
  harder than a 90 L tank); `foodClock` drives the feeding-frenzy state.
- **Filter**: 5 filter models with the original flow/bio/mechanical/power
  figures. Biological conversion of ammonia/nitrite and nitrate production use
  the filter's bio capacity; turning the filter off lets ammonia climb.
- **Aerator**: on/off button; raises O₂ toward 7.8 mg/L, off drops toward
  5.6 mg/L. With CO₂ injection on and the aerator off, O₂ can fall below
  6 mg/L and fish gasp at the surface.
- **CO₂ systems**: none / DIY (target 15 ppm) / pressurised (target 28 ppm);
  CO₂ builds slowly, lowers pH, raises plant CO₂ availability and makes the
  diffuser microbubbles visible. The HUD CO₂ button is disabled with no system.
- **Liquid fertilizer** and **root tabs**: one-shot dosing from the HUD and
  from the Plant care popover, with slow decay; aqua soil and root tabs feed
  root feeders, liquid fertilizer and nitrate feed water-column feeders.
- Fish state label: schooling / feeding frenzy / stressed — darting /
  gasping at surface, with the matching fish behaviour and shader tint.

### Plant care and health

- All **10 plant species** from `PLANT_CARE` are present in the curated
  aquascape with their original light, CO₂ and nutrient requirements and feed
  type (root vs water column).
- Per-species health (0–100%) moves toward the target from available light,
  CO₂ and the appropriate nutrient pool each tick; healthy/unhealthy leaf
  colour is applied through vertex-colour material tinting.
- Clicking **Plants care** opens the care popover. It lists every species
  below 75% with its limiting factors and concrete fixes (raise dimmer / turn
  light on / install or turn on CO₂ / upgrade DIY CO₂ / dose liquid fertilizer /
  push in root tabs), plus working action buttons and live percentages.
- The Plants value shows `growing`, `needs care (n)`, `melting (n)`,
  `thriving` or `stressed`; hovering it shows all 10 species' percentages.

### Fish

- All **11 balloon molly GLBs** from `assets/fish/molly/` are loaded and
  assigned in the original catalog order; records' fish counts determine the
  roster (e.g. standard40 = 13 fish, all 11 variants; standard90 = 18 fish).
- Adults are **5–7 cm** (0.50–0.70 scene units; 1 unit = 1 dm).
- The ported fin/tail shader animates head→tail body wave, hinged caudal swing
  with lagging tips, dorsal quiver and anal/pelvic follow. Fin weights are
  converted from the web app's custom `_FIN` glTF attribute to standard
  `COLOR_0` by `tools/prepare_assets.py`.
- Loose schooling: separation/alignment/cohesion, slow shoal mood, individual
  solo-roam timers, wandering, soft wall/floor/surface avoidance, rate-limited
  banked turns, feeding priority, low-O₂ ascent to the surface and faster
  stressed darting (`uStress` shader tint). Same cruise speeds and tail-beat
  mapping as the web version.
- Food particles, including falling and removal at the substrate, are rendered
  as 3D pellets.

### Aquascape, equipment and lighting

- **5 substrates** (natural sand, white sand, black sand, aqua soil, river
  gravel) switchable live through Tank setup. The contoured heightfield bed
  uses the same dune/island gaussians as the web version; hardscape, plants and
  equipment follow the actual substrate height and tank proportions.
- Curated layout with all **5 stones** (Seiryu, Dragon, Lava, Manten, Ryuoh),
  all **5 woods** (driftwood, spider wood, manzanita, Malaysian driftwood,
  cholla) and all **10 plant species**, with procedural leaf/cluster meshes,
  swaying/bobbing and health tinting. The aquascape is scaled to each preset
  (design space 4.5 × 3 × 3 dm).
- **5 filters** (hang-on, HOB canister, canister, filter box, fish toilet)
  with distinct 3D fixtures/hoses; **3 CO₂ systems** (none, DIY yellow piping,
  pressurised green piping + ceramic diffuser) with CO₂ microbubbles;
  **5 light fixtures** (nano clip, slim bar, full-spectrum bar, suspended
  pendant, twin-tube bar) with emissive strips that dim or turn off.
- Lighting model × dimmer formula drives directional/omni lighting, caustics,
  visible light rays, fixture strips and plant growth exactly as in
  `src/lighting.js`; light tint is per model.
- Animated caustics shader on the substrate, light-ray cones, bounded aerator
  bubble stream (no bubbles leave the tank), suspended dust and CO₂ bubbles.
  All 5 light and filter models and 3 CO₂ systems were built in a headless test
  across all 8 presets.

### Camera, HUD, screensaver and input

- Auto-orbit, drag to orbit (mouse on desktop, touch on Android), pinch zoom,
  mouse wheel zoom, on-screen **−/+** buttons, close-up zoom limits
  (`fitDist × 0.28` to `fitDist × 1.65`), and camera-fit recomputation on
  viewport resize.
- HUD: title + active tank name, tank selector, My Tanks button, status rows
  (temp, pH, O₂, CO₂, NH₃, NO₂, NO₃, Plants, Fish state), Feed / Light /
  Filter / Aerator / CO₂ / Liquid fert / Screensaver buttons, message hint,
  Tank setup panel (substrate, filter, CO₂ system, light, dimmer slider,
  equipment summary with dimensions and water litres), zoom buttons.
- **Screensaver**: idle for 60 s auto-enters; **S** toggles, any click/tap/key
  wakes; camera drifts/bobs and the HUD, care popover and zoom buttons hide;
  a wake hint is shown. **F** toggles desktop fullscreen; **Esc** closes the
  library, care popover or screensaver.
- **My Tanks backup & restore**:
  - **Backup all tanks** creates pretty-printed JSON in the same
    `fishtanksim-backup` v1 format as the web app, opens the native file picker
    (Godot FileDialog with `use_native_dialog`; Android Storage Access
    Framework), and writes to the chosen location.
  - **Restore from file** opens the native picker, parses and previews the
    backup (tank count, names, date, skipped invalid records), then replaces
    the library only after **Replace my tanks with this backup (n)** is
    confirmed. Duplicate ids are fixed; invalid records are skipped.
  - **Restore by pasting backup text** opens a text box fallback for pasted
    JSON, with the same preview/confirmation.
  - Backup files from the Three.js app restore in Godot and vice versa
    (format/schema are shared; `appVersion` remains `0.2.3`).

## Verified (2026-12-17)

| Check | Result |
|---|---|
| Engine | Godot **4.8.stable.official.6b1d9928d**, GL Compatibility |
| Desktop render | Windows, OpenGL 3.3.0 on Intel Arc 140V, 1280×720; **60 FPS** measured with `--print-fps` |
| Headless core tests | **PASS** — presets/volumes, record normalization, clone, sim formulas, feeding/dosing, low-O₂/stress labels, plant factors/care, backup roundtrip/validation, duplicate-id + skipped records, save/load |
| Headless world tests | **PASS** — all 8 presets built with expected fish counts (5–18), 22 plant clusters, 5 filter/CO₂/light groups, food spawning, lighting/substrate/equipment switches |
| Headless UI tests | **PASS** — feed, light/filter/aerator/CO₂ toggles, all setup selectors + dimmer, 30 sim ticks, care panel + dosing buttons, new tank form, duplicate/rename/two-tap delete, tank switch, screensaver, backup/paste preview/confirm restore, persistence |
| Android device | TECNO **LJ8k**, Android 16, **OpenGL ES 3.2**, ARM Mali-G615 MC2 |
| Android APK | Stage-22 debug, **41.7 MB**, arm64-v8a, package `com.dex008.tanksimgodot`, versionName `0.2.3-godot`, SHA-256 `96baae21…03feb4` |
| Android runtime | Stage-22 APK installed/verified on TECNO LJ8k (2026-12-22): cold launch 1730 ms; settled SurfaceFlinger **60.0 FPS** (median 16.66 ms; transient warm-up 44 FPS); 13 fish / 13 hybrid variants logged; Godot log clean |
| Android touch UI | Stage-22: on-screen **−** zoom and drag-orbit responded via ADB touch. Earlier Dec-17 APK flows below (My Tanks, SAF backup/restore) are historical and were not repeated on the new build. |
| Android SAF backup | System picker opened in **Download**; saved `fishtanksim-backup-20261217-1425.json` (2 tanks, 2870 bytes), green status shown; keyboard hidden after returning from the picker |
| Android SAF restore | Picked the same file from Download via picker search; preview showed “Replace my tanks with this backup (2)”; confirm showed “Restored 2 tanks — active: Normal 40 L” and the persisted library retained both tanks |

![Android restore result in the library overlay](<../screenshots/godot-android-library.png>)

The final debug APK is also copied to
[`dist/TankSimGodot-0.2.3-debug.apk`](../dist/TankSimGodot-0.2.3-debug.apk).

Still not automated-tested on device/physical input: two-finger pinch zoom,
desktop mouse drag/wheel, keyboard F fullscreen and S screensaver keys (the
callbacks and zoom math exist and share the tested camera code); pinch/wheel
paths are implemented but not exercised by the test scripts. The companion web
tools (fish gallery, scenery gallery, photo-to-skin workbench) and URL query
deep-links are not part of the Godot port.

### v0.3 B1 — molly base kit

The Godot-only breeding-mode base kit is isolated from the legacy tank gameplay:

- generator: [`tools/blender/build_molly_base.py`](tools/blender/build_molly_base.py)
- base asset: [`assets/molly/molly_base.glb`](assets/molly/molly_base.glb)
- runtime: [`scripts/molly_visual.gd`](scripts/molly_visual.gd) / [`scenes/molly_visual.tscn`](scenes/molly_visual.tscn)
- shaders: [`shaders/molly_visual.gdshader`](shaders/molly_visual.gdshader), [`shaders/molly_eye.gdshader`](shaders/molly_eye.gdshader)
- status, contract, acceptance mapping and known limits: [`docs/b1_status.md`](docs/b1_status.md)
- previews: [main](<../docs/previews/molly_b1_main.png>), [special](<../docs/previews/molly_b1_specials.png>), [TECNO benchmark](<../docs/previews/molly_b1_phone_bench.png>)

At this checkpoint: `test_molly.gd` **789 checks / 0 fails**; legacy
`test_core`, `test_world`, `test_ui` still PASS; 30 fish measured at **60 FPS**
on TECNO LJ8k and ~357 FPS uncapped on desktop at 1280×720. B1 is a blockout
contract for B2+; the hand-authored B1 recipe is not the final genetics output.

### v0.3 B1.5 — hybrid modular molly kit (Phase 2)

The approved hybrid photo-quality body has been integrated as a separate,
modular kit; B1 stays as the legacy/rollback path:

- asset: [`assets/molly/molly_hybrid_base.glb`](assets/molly/molly_hybrid_base.glb)
  plus the neutral detail maps `molly_hybrid_detail_normal.png` /
  `molly_hybrid_detail_balloon.png` and `molly_hybrid_base_meta.json`
- runtime: [`scripts/molly_hybrid_visual.gd`](scripts/molly_hybrid_visual.gd) (`MollyHybridVisual`)
- shader: [`shaders/molly_hybrid.gdshader`](shaders/molly_hybrid.gdshader)
- test / preview / benchmark:
  [`tools/test_molly_hybrid.gd`](tools/test_molly_hybrid.gd),
  [`tools/test_hybrid_tank.gd`](tools/test_hybrid_tank.gd),
  [`tools/molly_hybrid_preview.gd`](tools/molly_hybrid_preview.gd),
  [`tools/molly_hybrid_hero.gd`](tools/molly_hybrid_hero.gd),
  [`tools/molly_hybrid_bench.tscn`](tools/molly_hybrid_bench.tscn)
- status, results and known limits: [`docs/hybrid_phase2_status.md`](docs/hybrid_phase2_status.md)
- colour research: [`docs/molly_coloration_refs.md`](docs/molly_coloration_refs.md)
- previews: [hero 3/4](<../docs/previews/molly_hybrid_hero_3q.png>),
  [hero side](<../docs/previews/molly_hybrid_hero_side.png>),
  [reference-led colour morphs](<../docs/previews/molly_hybrid_colors.png>),
  [main 20](<../docs/previews/molly_hybrid_main.png>),
  [special 12](<../docs/previews/molly_hybrid_specials.png>),
  [Windows tank UI](<../docs/previews/molly_hybrid_tank_windows.png>),
  [Windows tank orbit close-up](<../docs/previews/molly_hybrid_tank_windows_closeup.png>),
  [lamp-type lighting comparison](<../docs/previews/lighting_lamp_compare_windows.png>),
  [Stage-1 articulated swim phases](<../docs/previews/molly_hybrid_swim_stage1.png>),
  [Stage-2 pectoral kinds](<../docs/previews/molly_hybrid_pectoral_variants.png>),
  [Stage-2 pectoral sculling phases](<../docs/previews/molly_hybrid_pectoral_sculling.png>),
  [Stage-3 tail cutout alpha before/after](<../docs/previews/molly_hybrid_tail_alpha_stage3.png>),
  [Stage-4 pectoral hidden-flank detail](<../docs/previews/molly_hybrid_pectoral_inpaint_stage4.png>),
  [Stage-4 lifted butterfly pectoral](<../docs/previews/molly_hybrid_pectoral_lift_stage4.png>),
  [Stage-5 root-seam material-color diagnostic](<../docs/previews/molly_hybrid_root_seam_material_debug_stage5.png>),
  [Stage-6 per-fin-type swim flex](<../docs/previews/molly_hybrid_fin_flex_stage6.png>),
  [Stage-7 black cut-gap fix before/after](<../docs/previews/molly_hybrid_cut_gap_fix_stage8.png>),
  [Stage-8 belly vertical seam before/after](<../docs/previews/molly_hybrid_belly_vertical_cut_stage9.png>),
  [Stage-9 dorsal-ridge highlight before/after](<../docs/previews/molly_hybrid_dorsal_ridge_stage10.png>),
  [Stage-10 TripoSR safety core with/without comparison](<../docs/previews/molly_hybrid_triposr_core_stage10.png>),
  [Stage-10 live tank close-up](<../docs/previews/molly_hybrid_tank_closeup_stage10.png>),
  [Stage-10 live tank idle view](<../docs/previews/molly_hybrid_tank_idle_stage10.png>),
  [Stage-11 dorsal-ridge split-normal crease before/after](<../docs/previews/molly_hybrid_ridge_crease_stage11.png>),
  [Stage-12 alpha edge smoothing before/after](<../docs/previews/molly_hybrid_alpha_edges_stage12.png>),
  [Stage-13 AgX tank highlight rolloff before/after](<../docs/previews/molly_hybrid_tank_tonemap_stage13.png>),
  [Stage-14 tuned hybrid swim flexibility before/after](<../docs/previews/molly_hybrid_swim_tune_stage14.png>),
  [Stage-15 root-anchored fin phase before/after](<../docs/previews/molly_hybrid_swim_phase_anchor_stage15.png>),
  [Stage-16 pectoral scull phase anchored + tuned before/after](<../docs/previews/molly_hybrid_pectoral_scull_phase_stage16.png>),
  [Stage-17 secondary fin flutter before/after](<../docs/previews/molly_hybrid_swim_secondary_stage17.png>),
  [Stage-17 animated swim loop GIF](<../docs/previews/molly_hybrid_swim_loop_stage17.gif>),
  [Stage-18 per-ray membrane ripple before/after](<../docs/previews/molly_hybrid_swim_ripple_stage18.png>),
  [Stage-18 animated swim loop GIF](<../docs/previews/molly_hybrid_swim_loop_stage18.gif>),
  [live TankSim swim capture GIF](<../docs/previews/molly_hybrid_tank_swim_live.gif>),
  [Stage-19 stress — tail](<../docs/previews/molly_hybrid_stress_tail_stage19.png>),
  [dorsal](<../docs/previews/molly_hybrid_stress_dorsal_stage19.png>),
  [pectoral+combo](<../docs/previews/molly_hybrid_stress_pectoral_stage19.png>),
  [age/sex](<../docs/previews/molly_hybrid_stress_age_sex_stage19.png>),
  [Stage-21 five-lamp highlight audit](<../docs/previews/molly_hybrid_lamp_audit_stage21.png>)

At this checkpoint: `test_molly_hybrid.gd` **552 checks / 0 fails**, max active
**30,717** triangles after the Stage-10 safety core (budget 31k); the unchanged B1 test is **789 / 0**, core/world/ui PASS. New `test_hybrid_triposr_core.gd` 21/0; total **11 suites green**.
30 hybrid fish: **~253 FPS** uncapped at 1280×720 on Intel Arc 140V after the
blue-electric/calico correction (394 after the first colour pass; 512.6 at
initial Phase 2), worst frame 15.44 ms, desktop only; phone not re-measured yet.
The hybrid already supports photo detail,
normal/balloon kit switching, modular tail/dorsal/anal/pelvic/pectoral/eye
nodes and the full B1 colour/pattern recipe set. **Not yet done in this pass:**
true blend-shape morphs, phone benchmark, texture synthesis behind the lifting
pectoral cutout, and tail/dorsal seam/alpha cleanup.

**Colour pass:** the first hybrid previews were visually reviewed and the
coloration was reworked against real balloon molly references (Molly Jaya
breeder photos + an independent Tropical Fish & Aquariums overview). The shader
now has a brighter pearl/lavender silver ramp, saturated gold/orange/red
xanthophores, platinum-based blue-electric with cyan sheen + fine brown-black
flecks, pigment-tinted scale glints and irregular dalmatian/tiger spots; calico
now gets many black dots. Preview lighting is no longer blue-washed. The
tank-builder still rates the overall coloration as too synthetic; calico patch
layout and marble remain refinement targets. See
[`docs/molly_coloration_refs.md`](docs/molly_coloration_refs.md) and the
[colour morph sheet](<../docs/previews/molly_hybrid_colors.png>).

**Tank integration (2026-12-18):** temporary **all-hybrid roster**—legacy fish
are removed from the tanks for now. Default 40 L: 13 fish = **13 hybrid + 0
legacy**: 6 adults (platinum blue-eye F .64, blue-electric M .60, sunkist F
.62, dalmatian veil+sail F .60, gold F .60, sakura blue-eye F .58), 2
subadults (calico F .43, silver lyre+sail F .44), 3 juveniles (dalmatian F .27,
gold F .30, sakura F .29) and 2 fry (silver .165, gold .18). Hybrids share the
existing school/feed/care movement and receive its swim phase via
`MollyHybridVisual.set_swim_loop()`. `TANKSIM_HYBRID=partial` restores the
earlier 6-hybrid + 7-legacy A/B mix; `TANKSIM_HYBRID=0` restores all-legacy.
`test_hybrid_tank.gd` 56/0; full tests remain green. Windows Desktop export
preset and local build are in `godot/build/windows/`; the rebuilt exe ran the
default 40 L all-hybrid tank (captures above).

**Lighting & equipment feedback pass (2026-12-18, after tank review):**
- Lamp type now visibly changes the tank: each model has its own colour
  temperature, `render_gain`, top-glow height/energy, fill, caustic power and
  ray colour. Nano clip is cool/dim, slim neutral, full-spectrum warm, pendant
  warmer/brighter and twin-tube bright/cool; key energy spans 1.01 to 2.10 at
  80%. Scene ambient was neutralised so it no longer washes all lamps alike.
  See [the lamp comparison](<../docs/previews/lighting_lamp_compare_windows.png>).
- Equipment now has visible water-parameter effects: baseline fish waste gives
  filter bio capacity something to process; filter flow drives O2 gas exchange;
  pH follows actual dissolved CO2; lamp intensity drives photosynthetic O2.
  Default 30 s: canister NH3 0.026 vs HOB 0.049 ppm, O2 8.39 vs 8.02 mg/L;
  weak-bio fish toilet leaves NO2 0.028 ppm. Details and limitations:
  [`docs/lighting_equipment_pass.md`](docs/lighting_equipment_pass.md).
- New `tools/test_lighting_equipment.gd` **34/0**; `test_core` updated for the
  intentional O2 formula change and PASS; all other tests remain green.

**Fin/tail swim pass — Stage 1 (2026-12-18):** `MollyHybridVisual` now gives
tail/dorsal/anal/pelvic each their own shader material and root-local anchor
(`uFinRole`, `uFinRoot`). The swim shader has a progressive body spine wave,
tail-tip lag/flex, small dorsal/anal/pelvic secondary motion that is zero at
each fin root, and bend-aware normals. `set_swim_loop` reaches body + all fin
roles. New `tools/molly_hybrid_swim.gd` renders 3 recipes × 6 phases top-down;
[preview sheet](<../docs/previews/molly_hybrid_swim_stage1.png>).
`tools/test_hybrid_swim.gd` **46/0**; full regression green; 30-fish benchmark
370 FPS.

**Fin/tail pass — Stage 2 pectoral modularization (2026-12-18):**
`MollyHybridVisual` extracts cached L/R pectoral sheets from body flank faces
inside a traced fan cutout, over an inpainted body detail atlas. Recipe
`fins.pectoral` supports normal / longfin / butterfly (+ `pectoral_scale`);
role 5 sculls/lifts the free edge with side phase. New cutout assets
`molly_hybrid_pectoral_normal.png` / `_balloon.png`; detail atlases now
inpainted. New `tools/test_hybrid_pectoral.gd` **39/0**; `test_molly_hybrid`
552/0 with 28k triangle budget (actual 27,994); 30-fish benchmark
**359.17 FPS**. Details, previews and open limits:
[`docs/hybrid_fin_swim_pass.md`](docs/hybrid_fin_swim_pass.md).
Still open: the tail/dorsal root photo seam and true fin-type stiffness/bones.

**Fin/tail pass — Stage 3 cleanup (partial, 2026-12-18):** kit rebuild now
removes body-side faces duplicated into fin root skirts (single surface at
each root; max visible **27,994** so the 28k budget is restored). Tail detail
atlases for both kits got elliptical open/close + Gaussian antialias inside the
tail ROI — [before/after preview](<../docs/previews/molly_hybrid_tail_alpha_stage3.png>).
The bright crescent at the normal tail root was **not** fixed by duplicate
removal or shader highlight flattening; it is a photographic/normal highlight
and remains open for a root-normal blend/retouch pass. Full details:
[`docs/hybrid_fin_swim_pass.md`](docs/hybrid_fin_swim_pass.md).

**Fin/tail pass — Stage 4 pectoral hidden-flank detail (2026-12-18):**
replaced the Telea smear behind each pectoral cutout with a band-limited scale
transfer: Telea low frequency + Gaussian high-pass (sigma 6) from a clean upper
flank donor band shifted down 112 px (normal) / 113 px (balloon), blended with
a feathered mask. RGB-only; Stage-3 tail alpha preserved; cutouts unchanged.
Previews: [atlas before/after](<../docs/previews/molly_hybrid_pectoral_inpaint_stage4.png>),
[lifted butterfly pectoral over scales](<../docs/previews/molly_hybrid_pectoral_lift_stage4.png>).
Three more tail-root seam experiments (matte root cap, detail flattening,
albedo darkening) showed no reduction of the bright crescent and were reverted.
Full suite remains green after the atlas change; details in
[`docs/hybrid_fin_swim_pass.md`](docs/hybrid_fin_swim_pass.md).

**Fin/tail pass — Stage 5 root-seam material diagnosis (seam still open):**
a temporary material-color debug tint proved the bright crescent sits on the
**body material** at the tail/dorsal roots, not the fins. Re-tested an anchored
matte cap on body+fin with the real anchors: p95 brightness in the normal tail
ROI only moved 0.907→0.885 and the line stayed visible; a full matte cap also
failed. All code was reverted except the corrected `uFinRole` comment (role 5
pectoral). Likely a baked root highlight or normal discontinuity; needs a
texture-space root-strip retouch or explicit normal blending. Details in
[`docs/hybrid_fin_swim_pass.md`](docs/hybrid_fin_swim_pass.md).

**Fin/tail pass — Stage 6 per-fin-type swimming flex (2026-12-19):**
`uFinFlex` gives each fin kind its own secondary-motion amplitude and phase
lag: tail round .80 / lyre 1.04 / veil 1.20 / butterfly 1.32; dorsal short .74
/ sail 1.12 / veil 1.30; pectoral normal .90 / longfin 1.06 / butterfly 1.18;
anal .92 / pelvic .84. Static poses stay identical; the shared spine wave is
unchanged. New `tools/molly_hybrid_fin_flex.gd` + review preview;
`tools/test_hybrid_fin_flex.gd` **30/0**; full regression green; 30-fish
benchmark **329.49 FPS** (worst 4.95 ms). The recipe shape/motion mapping is
ready for the future B2 genotype→recipe compiler — see
[`docs/molly_breeding_plan.md`](docs/molly_breeding_plan.md). Two further
root-seam attempts (cross-boundary normal averaging, strong albedo darkening)
also failed and were reverted; the root crescent remains open. Details in
[`docs/hybrid_fin_swim_pass.md`](docs/hybrid_fin_swim_pass.md).

**Fin/tail pass — Stage 7 black cut-gap fix (2026-12-19):** the empty gaps at
fin cuts came from `tail_variants()`/`dorsal_variants()` scaling the whole
mesh (including the overlap skirt + root ring) about the anchor, moving it off
the body's fixed cut boundary. Variants now blend their enlargement in with a
root weight (skirt/base locked; original tip enlargement preserved). The
Stage-3 alpha cleanup's erased opaque body pixels around the tail root (1,492
normal / 2,142 balloon) are restored, while the antialiased tail edge cleanup
is kept. Body underlap beneath fin roots is restored: max visible triangles
**28,217**, budget 29k. Full regression green (10 suites); 30-fish benchmark
**278.13 FPS** (worst 13.67 ms). Static + animated close-ups show the
tail/dorsal junction hole gone; the old root highlight crescent remains a
separate documented limitation. See
[`docs/hybrid_fin_swim_pass.md`](docs/hybrid_fin_swim_pass.md) for the full
before/after.

**Fin/tail pass — Stage 8 belly/body vertical seam fix (2026-12-19):** a
second cut was still visible as a dashed blue vertical line along the belly
midline (bottom/front views). Disabling alpha scissor removed it, proving it
was a body-texture alpha seam, not missing geometry. Body-only UV-triangle
coverage was rasterised into atlas space (with 2px dilation) and every
non-opaque pixel inside it got alpha=255 plus RGB inpaint. Normal 11,073 px /
balloon 7,701 px filled. Fin alpha, tail-edge cleanup, meshes, shaders and
triangle counts are unchanged. Bottom/front close-ups now show continuous
belly skin. Preview linked above; details in
[`docs/hybrid_fin_swim_pass.md`](docs/hybrid_fin_swim_pass.md).

**Stage-8 residual anal/pelvic root alpha:** after the body fill, a few blue
punctures remained along the belly line. Material-isolation tests traced them
to the anal/pelvic fin materials at their root band. The shader now sets
`ALPHA = max(texel.a, 1.0 - smoothstep(0.035, 0.090, abs(v_fish_pos.y - uFinRoot.y)))`
for roles 3/4. Bottom/front close-ups now report zero enclosed background
pixels along the belly line; the body-atlas fill counts are unchanged.

**Stage 9 dorsal-ridge highlight feathering:** the white centre-back line in
the in-game screenshot was body dorsal-ridge detail/glint plus specular.
A narrow body-only shader ridge strip caps bright detail at 0.58, suppresses
glint, scales albedo ×0.80, blends roughness 0.48→0.86 / specular 0.34→0.06,
metallic −50% / clearcoat −80%. Silver top-view centre/adjacent luminance
ratio 1.109→0.995; black-fish white midline removed. All 10 suites green;
preview linked above.

**Stage 10 — TripoSR watertight safety core:** the provided `fish_cut.obj`
(16,596 v / 33,188 tri, closed manifold, 0 boundary edges) was decimated to
2,500 tris / 1,252 v and fitted as a hidden inside-the-body volume for both
kits (`assets/molly/molly_hybrid_triposr_core.glb`). The core has no alpha
cutout, follows the active kit, recipe pigment and spine wave, and uses a
neutral desaturated/darkened skin so residual seam pixels show opaque
recipe-coloured skin instead of background. It adds **2,500 active triangles**:
max visible **30,717**, budget **31,000**. `test_hybrid_triposr_core.gd` 21/0;
all 11 suites green. This is a gap backstop, not a replacement of our outer
body shape; full TripoSR body retopology/UV transfer remains the next Body-v2
step.

**Stage 11 — dorsal-ridge split-normal crease + stronger feathering:** close-up
dark-backed xanthic fish still showed a 2–3 px yellow stripe down the back.
A/B (hidden fins/core) traced it to the body photo ridge plus split normals on
the dorsal midline. Body NORMAL is now blended toward `(0,1,0)` by 0.95 across
`.002→.020` in x (top strip `y .020→.060`); the fragment ridge mask is widened
to `.003→.018`, detail cap **0.40**, glint ×0.05, albedo ×**0.62** with the
existing PBR feathering. Bright stripe gone on the reproduced dark-orange top
view; all 11 suites green. Preview linked above.

**Stage 12 — close-up alpha edge smoothing + defringe:** the hard 0.36 scissor
is replaced with `depth_prepass_alpha`, mip-LOD1 soft alpha
(`smoothstep(0.18,0.64,soft_alpha)`) and a partial-alpha detail defringe.
Fin/tail edges blend through intermediate tones instead of staircase pixels;
all 11 suites green. MSAA kept at 2×; 30-fish benchmark 126 FPS single run
(desktop measurement is noisy). Preview linked above.

**Stage 13 — tank highlight rolloff (AgX):** `main.gd` tank environment now
uses `TONE_MAPPER_AGX` at exposure 1.35 (was ACES 1.0). Same fullSpectrum
frame: mean luminance 80.2→79.4, chroma 29.5→29.2, pure-white pixels
0.85%→0.17%, luminance >245 1.96%→0.70%. Tail/dorsal root white crescent is
still open: body/fin shader masks failed or left dark collars/spots and were
reverted; it needs atlas retouch / Body-v2 geometry. Pectoral fin pigment
re-checked on gold/sunkist/golden panda and is consistent. Preview linked above.

**Stage 14 — tuned hybrid swim flexibility:** kept the photographic hybrid
and strengthened its shader swim wave instead of switching to procedural body
v3. Base lateral **0.043→0.060**, tail **0.034→0.043**, dorsal 0.015→0.018,
anal 0.012→0.014, pelvic 0.009→0.011; envelope widened to
`1-smoothstep(-0.46,0.22,z)`; bend-aware slope follows base amplitude. Fin
roots remain anchored. Four-phase top/3-quarter checks show wider tail stroke
and earlier rear-body bend without detached roots. All 11 suites green;
static recipes unchanged. Preview linked above.

**Stage 15 — root-anchored fin secondary phase:** after Stage 14 boosted the
wave, secondary tail/dorsal/anal/pelvic motion was phase-locked to the body
wave at its fin root (`root_phase = uSwimPhase - uFinRoot.z*6.0`) and given
longer tip lag; amplitudes stay at Stage-14 values and root displacement is
still zero. Four-phase top/close 3/4 checks show smoother trailing and seated
roots. All 11 suites green; preview linked above.

**Stage 16 — pectoral scull phase anchored + tuned:** pectoral scull now uses
`root_phase = uSwimPhase - uFinRoot.z*6` with opposing side offset (`side*0.55`)
and flex-scaled tip lag 1.25; lift 0.030/0.010→0.034/0.011 per fin kind;
trail/beat 0.014/0.015→0.016/0.016. Zero-root lift/rest offset kept. Four-phase
close 3/4 check shows wider coherent scull with roots seated. All 11 suites
green; preview linked above.

**Stage 17 — secondary fin flutter boosted:** increased free-edge flutter on
tail membrane, dorsal, anal and pelvic (all zero at roots, `t²`): tail
vertical 0.006→0.009 + fold 0.005; dorsal lateral 0.018→0.025, z 0.005→0.008
and vertical 0.004; anal 0.014→0.020, z 0.003→0.005 and vertical 0.005; pelvic
0.011→0.016 + z 0.004. Pectoral/body stages unchanged. Four-phase closeups
show livelier fin tips seated at roots; all 11 suites green, GIF preview above.

**Stage 18 — per-ray fin membrane ripple:** added small travelling ripple
across each membrane's width (x-phase terms) on tail/dorsal/anal/pelvic and
pectoral, all amplitude-gated with `t²` root falloff. Free edges now undulate
independently instead of moving as one rigid sheet; no root separation or
tearing in four-phase closeups/GIF. All 11 suites green.
Live verification in the rebuilt Windows tank: 14 captured frames animated in
`molly_hybrid_tank_swim_live.gif` (1280×720 debug window, HUD zoomed); with the
live game stopped, 30-fish benchmark at 1280×720 averaged 92.25 FPS, worst
frame 23.21 ms (single desktop run, noisy against earlier 126–214 runs).

**Stage 19 — max-amplitude stress pass:** 17 configurations × 2 opposite peak
phases at tank max `swim_amp≈1.033` (3/4 ortho 1.28): round/lyre/veil/
butterfly tails, short/sail/veil dorsals, normal/longfin/butterfly pectorals,
combined long fins, normal & balloon males with gonopodium, subadult veil+
sail, juvenile calico, fry and gravid balloon. No new root detachment, tears
or body penetration attributable to Stage-14–18 tuning; old photo root
highlights remain. No code change; links above.

**Stage 21 — lamp highlight audit:** captured nanoClip/slimLed/fullSpectrum/
pendant/twinBar in the production build. twinBar pure-white pixels 3.685% and
lum>245 7.136% were excessive; `scripts/data.gd` render gains adjusted
twinBar 1.36→1.18 and nanoClip 0.58→0.50 (keeps twinBar >2× nanoClip energy
test). twinBar after: 2.461% / 5.145%, mean lum 64.9→62.8; nanoClip 49.5→47.3.
Other lamps unchanged; all 11 suites green. Residual hot highlights are mostly
direct lamp/substrate, less blown. Preview linked above; Stage 20 atlas retouch
remains deferred.

### Local setup notes

- Engine binaries: `C:\Users\eddys\Godot\Godot_v4.8-stable_win64.exe` and
  `Godot_v4.8-stable_win64_console.exe`.
- Export templates: `%APPDATA%\Godot\export_templates\4.8.stable`.
- Android SDK `C:\Android\Sdk` with **Build-Tools 36.1.0** installed for Godot
  4.8; Java SDK `C:\jdk17\jdk-17.0.20.1+1`; debug keystore in
  `%APPDATA%\Godot\keystores\debug.keystore`.
- Godot Editor Settings `export/android/android_sdk_path` was changed from a
  missing path to `C:/Android/Sdk` (original backed up as
  `editor_settings-4.8.tres.bak-tanksim`).
- `rendering/textures/vram_compression/import_etc2_astc=true` is enabled in
  `project.godot` (required for Android export).
- `.godot/`, `build/`, `*.log` and `*.err` are ignored by `godot/.gitignore`.

## Run, test and export

PowerShell on Windows; adapt paths for other machines. Requirements: Godot 4.8
with matching export templates, Android SDK + Build-Tools 36.1.0 + JDK 17+ for
Android export.

```powershell
# Optional: regenerate Godot GLBs/textures from assets/fish/molly
python godot\tools\prepare_assets.py

$godot = 'C:\Users\eddys\Godot\Godot_v4.8-stable_win64.exe'
# Desktop run
& $godot --headless --import --path godot
& $godot --path godot

# Headless test suites
& $godot --headless --path godot --script res://tools/test_core.gd
& $godot --headless --path godot --script res://tools/test_world.gd
& $godot --headless --path godot --script res://tools/test_ui.gd

# Android debug APK
& $godot --headless --path godot --export-debug "Android" `
    "$PWD\godot\build\android\TankSimGodotPrototype-debug.apk"
adb install -r dist\TankSimGodot-0.2.3-debug.apk

# Optional desktop screenshot with debug hooks (temporary library)
$env:GODOT_LIBRARY_PATH = 'user://tank_debug.json'
$env:GODOT_CAPTURE = "$PWD\godot\preview.png"
$env:GODOT_CAPTURE_AFTER = '3.0'
$env:GODOT_UI_STATE = 'library'   # '', care, library, newtank, screen
& $godot --path godot --rendering-driver opengl3 --resolution 1280x720
```

Debug env hooks used for screenshots/tests: `GODOT_LIBRARY_PATH`,
`GODOT_CAPTURE`, `GODOT_CAPTURE_AFTER`, `GODOT_UI_STATE`,
`GODOT_WARMUP_TICKS`, `GODOT_DEBUG_PRESET`. They are inert unless set.

## Remaining differences from the Three.js version

These are visual/scope differences, not missing simulator logic:

- **Art is procedurally simplified.** The web version generates canvas
  textures/normal maps and bespoke geometry for stones, wood, leaf venation,
  substrate grain, equipment, pipes and fixtures. The Godot port keeps every
  catalog/model/type and the same layout, colours and roles, but uses lighter
  procedural meshes/materials (for example smooth multi-lobe rocks, cylinder
  wood branches, ribbon/strip leaves, simple equipment boxes/tubes and flat
  vertex-coloured substrate rather than normal-mapped textures). The fin/tail
  shader is a direct port.
- **Sway/bob** is applied per plant cluster (and frogbit float bob) rather than
  to every individual leaf as in the web builders.
- **Companion tools not ported:** the separate Fish gallery, Scenery gallery
  and photo-to-skin workbench HTML tools and URL-parameter deep links
  (`?substrate=...`, etc.) stay in the web app.
- **Android release:** only a debug APK has been built/tested. Release AAB/Play
  signing, custom launcher/adaptive icons, iOS/Web/Linux exports are not built
  or verified. Debug APK is 34.6 MB (prebuilt Godot template) versus ~10.8 MB
  for the WebView wrapper.
- **Not automated on physical input:** pinch zoom, desktop mouse wheel/drag,
  keyboard shortcuts F/S. All are wired to the same camera/state methods that
  the tests and Android touch tests exercise.

## Files

- `main.gd` — app controller, full HUD, tank setup, plant care, library, new
  tank form, backup/restore dialogs, screensaver, camera/input and debug hooks.
- `main.tscn` — minimal scene root that loads `main.gd`.
- `scripts/data.gd` — all catalog/preset/layout data (`TSData`).
- `scripts/model.gd` — record schema, normalization, library persistence,
  backup parsing, water chemistry and plant-care formulas (`TSModel`).
- `scripts/world.gd` — per-tank 3D runtime: shell, substrate heightfield,
  aquascape, plants, equipment, fixtures, effects, fish and food (`TSWorld`).
- `shaders/molly_fish.gdshader`, `shaders/caustics.gdshader`.
- `assets/fish/*.glb`, `assets/textures/*.png` — Godot copies of the 11 molly
  GLBs and textures (generated by `tools/prepare_assets.py`).
- `tools/test_core.gd`, `tools/test_world.gd`, `tools/test_ui.gd` — headless
  regression/parity tests.
- `export_presets.cfg` — Android preset (`com.dex008.tanksimgodot`, arm64-v8a,
  versionCode 2, versionName `0.2.3-godot`).
- Stage 22 Android rebuild (2026-12-22): `dist/TankSimGodot-0.2.3-debug.apk`
  refreshed (41.7 MB, SHA-256 `96baae21…03feb4`, apksigner v2/v3 OK);
  `godot/icon.png` added and wired to project + Android preset. Device
  follow-up 2026-12-22: old Dec-17 APK was still installed; installed the new
  APK via ADB (`install -r` Success), pulled installed-APK SHA-256 matched,
  cold launch 1730 ms, landscape screenshot verified, touch zoom/orbit
  responded, Godot log clean (13 hybrid fish), settled SurfaceFlinger
  **60.0 FPS** (median 16.66 ms; transient warm-up sample 44 FPS). Manual
  pinch and SAF flows were not repeated. Details:
  [android_stage22_verification.md](docs/android_stage22_verification.md).
- Stage 23 release package (2026-12-22): rebuilt Windows export and packaged
  `dist/TankSimGodot-0.2.3-windows-x64.zip` (47.65 MB, SHA-256 `f5339e60…ddf1c930`)
  plus `dist/SHA256SUMS.txt`; smoke capture under fullSpectrum passed with
  13 hybrid fish and no script/shader errors. See
  [release_stage23.md](docs/release_stage23.md) for contents and remaining
  device-validation/known limits.
- Stage 24 hotfix (2026-12-22): Plants care value (`needs care`) is now a
  Button and opens PLANT CARE on phone; each lamp has its own beam
  width/height/cone count/alpha; solid opaque tank lid replaced by four-rail
  open-top rim so lamps no longer appear to shine through a cover. Tests
  11 suites green (lighting 37/0). See
  [stage24_ui_lighting_physics.md](docs/stage24_ui_lighting_physics.md).
- Stage 25 (2026-12-22): added four default aquascape tanks—**Iwagumi 60 cm,
  Jungle 60 L, Dutch 60 L, River biotope 45 L**—with per-tank `aquascape`
  style records, faceted Iwagumi stones, full rectangular Monte Carlo lawns
  and red/orange/green Dutch rotala bush groups. Preview:
  [molly_aquascape_presets_stage25.png](<../docs/previews/molly_aquascape_presets_stage25.png>).
  Details/future editor hook: [aquascape_presets_stage25.md](docs/aquascape_presets_stage25.md).
- Stage 26 (2026-12-22): fish now steer around and are hard-projected out of
  all rock ellipsoids (multi-pass for overlapping Iwagumi stones), and tall
  plant clumps bend away from nearby fish in addition to ambient sway.
  New `test_aquascape_interactions.gd` 8/0; all 12 suites green. Details:
  [aquascape_interactions_stage26.md](docs/aquascape_interactions_stage26.md).
- Stage 27 (2026-12-22): replaced rigid clump rotation with
  `shaders/plant_sway.gdshader` — root-fixed, `h^1.8` progressive bending,
  per-leaf flutter, softer spring gust (18/4.2) with overshoot. Interaction
  suite now 11/0; all 12 suites green. Details:
  [plant_flex_stage27.md](docs/plant_flex_stage27.md).
- Stage 28 (2026-12-22): light cones now follow emitter type—nanoClip one
  narrow cone, pendant one broad cone, slimLed/fullSpectrum/twinBar **no
  discrete cones** (linear multi-LED bars use even diffuse wash/glow/caustics).
  Preview: `docs/previews/molly_lamp_cone_shapes_stage28.png`; details:
  [light_emitters_stage28.md](docs/light_emitters_stage28.md).
- Stage 29 (2026-12-22): mixed pinch of **flakes, pellets, bloodworms and an
  algae wafer** with different shapes/sink behavior; fish now claim, lunge,
  bite, chew and visibly shrink food until consumed (previously food just sank
  through the floor). New `test_feeding_behavior.gd` 12/0; all 13 suites
  green. Details: [feeding_stage29.md](docs/feeding_stage29.md).
- Stage 30 (2026-12-22): food catalog expanded to **8**: flakes, pellets,
  algae wafer, bloodworms, chopped earthworm, mosquito larvae, daphnia and
  brine shrimp. TANK SETUP now has a **Food** selector: Mixed variety (all 8
  in each pinch) or 10 pieces of one selected food. New shapes/motions;
  feeding suite 13/0, UI selector checks pass. Details:
  [feeding_variety_stage30.md](docs/feeding_variety_stage30.md).
- Stage 31 (2026-12-22): per-tank **individuals**; **Add fish** capacity-check
  dialog (warn >85%, OVERSTOCKED >100%, still allows override); overstock adds
  NH3/NO3 and drains health → deaths; **Time 1×/8×/32×**; automatic livebearer
  gestation (3 sim days), fry growth fry→juvenile→subadult→adult, lifespan
  death; substrate/hardscape/plants/light/filter now drive pH, NH3, NO3, CO2,
  O2. New lifecycle suite 15/0; all 14 suites green. Details:
  [lifecycle_capacity_stage31.md](docs/lifecycle_capacity_stage31.md).
- Stage 32 (2026-12-22): **Water %** selector 10/25/50/75 + Change water
  (dilutes NH3/NO2/NO3/fert, restores O2/CO2/pH/temp); **Rehome fish** and
  **Remove fish**; visible **CARE Lv / XP bar** + diet colour/growth %;
  food-specific nutrition boosts colour and adult size; time button explains
  1×=6h/s (1 day per 4s), 8×=2d/s, 32×=8d/s. Lifecycle suite 21/0; all 14
  suites green. Details:
  [water_care_gamify_stage32.md](docs/water_care_gamify_stage32.md).
- Stage 33 (2026-12-22): Rehome/Remove now open a scrollable **fish chooser**
  listing every living fish with sex/stage/age/length/health/generation; tap
  the exact fish. Target-id removal implemented; lifecycle 22/0, UI chooser
  test passes. Details: [fish_chooser_stage33.md](docs/fish_chooser_stage33.md).
- Stage 34 (2026-12-22): time selector now **1m=1d (default) / 1s=1h / 1s=6h /
  1s=1d / 1s=8d**; per-fish **satiety** declines 0.20/day, feeding refills it,
  starvation below 25% drains health and kills in ~8–9 unfed days. Lifecycle
  suite 25/0. Details: [slow_time_starvation_stage34.md](docs/slow_time_starvation_stage34.md).
- Stage 35 (2026-12-22): floating HUD panels—drag title bars, −/+ collapse;
  default setup docks beside stats instead of overlapping; fish chooser shows
  actual hybrid-molly thumbnails; title-bar **Graphics** settings
  (Performance/Balanced/High 3D scale+MSAA+shadows, effects toggle, saved).
  UI tests extended; all 14 suites green. Details:
  [floating_ui_graphics_stage35.md](docs/floating_ui_graphics_stage35.md).
- Stage 36 (2026-12-22): fix broken graphics settings (3D scale always 100%,
  safe shadows/effects/MSAA presets, Android caps MSAA 2×); larger 44×34
  collapse buttons force panel resize so they always reopen; 12 action icons
  in a compact 4-column toolbar; larger Android theme text/scale. UI suite
  extended; all 14 suites green. Details:
  [mobile_ui_graphics_fix_stage36.md](docs/mobile_ui_graphics_fix_stage36.md).
- Stage 37 (2026-12-22): fixed TANK SETUP staying hidden after collapse—its
  `setup_body` wrongly included the header, so hiding the body hid the ▸
  expand button too. Header is now outside the collapsible body; UI test
  clicks the real header button and verifies full size restores. Details:
  [setup_panel_reopen_fix_stage37.md](docs/setup_panel_reopen_fix_stage37.md).
- Stage 38 (2026-12-22): TIME button is now visibly labelled `TIME / 1m=1d`
  (updates with selected ratio) instead of a clock-only icon. Details:
  [time_button_visibility_stage38.md](docs/time_button_visibility_stage38.md).
- Stage 39 (2026-12-22): wrapped stats panel header + body in one root VBox;
  WATER & FISH title bar now sits at the top, drag moves whole panel, ▾
  collapses body while keeping expand button visible. Details:
  [stats_panel_header_fix_stage39.md](docs/stats_panel_header_fix_stage39.md).
- Stage 40 (2026-12-22): Add fish now opens a selection panel—13 fish types
  with thumbnails, age slider 0–60 days (stage/length/bioload change), live
  capacity preview and overstock warning. Lifecycle 26/0. Details:
  [add_fish_type_age_stage40.md](docs/add_fish_type_age_stage40.md).
- Stage 41 (2026-12-22): removed 1s=1d and 1s=8d time speeds; max is now
  **1 real second = 6 simulated hours**. Ratios: 1m=1d (default), 1s=30m,
  1s=60m, 1s=6h. Details: [time_cap_stage41.md](docs/time_cap_stage41.md).
- Stage 42 (2026-12-22): procedural audio manager with looping tank ambience
  + UI/feed/water/level-up/fry/hunger SFX, Sound ON/OFF + volume in Settings
  (saved); visible filter-outlet flow particles per filter type, stop when
  filter OFF. Details: [sound_filterflow_stage42.md](docs/sound_filterflow_stage42.md).
- Stage 43 (2026-12-22): fixed Add fish panel growing to 5300px from autowrap
  label min heights; constrained side labels + scroll wrapper, panel now fits
  viewport, header/Close visible and Close verified by UI test. Details:
  [add_fish_close_fix_stage43.md](docs/add_fish_close_fix_stage43.md).
- Stage 44 (2026-12-22): Monte Carlo carpet leaves now sample substrate height
  per leaf and embed ~1.2 cm; other ground-rooted plants pushed 1.8 cm into
  substrate, so plants no longer float above the sand. Details:
  [plants_rooted_fix_stage44.md](docs/plants_rooted_fix_stage44.md).
- Stage 45 (2026-12-22): **FIRST AQUARIUM** mission panel with 5 guided tasks
  (feed, water change, add fish, plant health >80%, first fry), progress
  checkmarks, +15 Care XP each, +50 completion bonus, persisted per tank.
  Details: [onboarding_missions_stage45.md](docs/onboarding_missions_stage45.md).
- Stage 46 (2026-12-22): completed guide shows NEXT THINGS TO DO + × Close
  guide (saved; Missions button reopens). FRY WATCH names gravid females with
  due days/sire (or ready male/female pairs); chooser rows mark GRAVID.
  Details: [missions_complete_frywatch_stage46.md](docs/missions_complete_frywatch_stage46.md).
- Stage 48 (2026-12-22): Care XP now gives visible **LEVEL UP!** overlay with
  new title (Novice→Tender→Aquascaper→Breeder→Master Aquarist), care title in
  stats badge, live **TANK GRADE** from water/plants/fish health. Details:
  [care_rewards_celebration_stage48.md](docs/care_rewards_celebration_stage48.md).
- Stage 49 (2026-12-22): **Fish Card**—tap a fish in the tank to inspect its
  thumbnail, health/satiety/generation/parents/breeding mood; rename fish;
  billboard mood bubbles above fish (STARVING/hungry/sick/GRAVID/crowded).
  Details: [fish_card_mood_stage49.md](docs/fish_card_mood_stage49.md).
- Stage 50 (2026-12-22): Fish Card made compact (328×308), content-fitted,
  manually wrapped to avoid autowrap min-height blow-up. Details:
  [fish_card_compact_stage50.md](docs/fish_card_compact_stage50.md).
- Stage 51 (2026-12-22): Android fonts scaled 1.55× recursively (incl. explicit
  overrides), wider mobile panels/layout; fixed fish body holes by replacing
  invalid `textureLod(...,1).a` on non-mipmapped atlas with base texture alpha.
  Details: [android_fonts_body_fix_stage51.md](docs/android_fonts_body_fix_stage51.md).
- Stage 52 (2026-12-22): new/default tanks start with **2 pairs of adult
  mollies (4 fish: 2M + 2F)** instead of 13 mixed fish; Add fish 13 types
  unchanged. Details: [starter_two_pairs_stage52.md](docs/starter_two_pairs_stage52.md).
- Stage 53 (2026-12-22): **Breeder Mode v1**—Breed panel with male/female
  image lists, forecast, explicit pair saved to model, breeding log, strain
  collection count, Pedigree button in Fish Card. Lifecycle 28/0. Details:
  [breeder_mode_v1_stage53.md](docs/breeder_mode_v1_stage53.md).
- Stage 54 (2026-12-22): **Genetics v1** two-allele inheritance (one from each
  parent, carrier alleles can reappear), Fish Card genome display, possible
  fry types in forecast, persistent **Strain Collection Book** (13 entries),
  and one-time migration/reset of old tanks to 2 pairs + My Tanks Reset fish.
  Details: [genetics_collection_stage54.md](docs/genetics_collection_stage54.md).
- Stage 55 (2026-12-22): **Aquascape Editor v1**—title-bar Editor opens a
  palette of 5 stones, 4 woods and 10 plants; tap tank to place, drag to move,
  rotate/scale/delete/clear, saved per tank as `customLayout`; custom layout
  rebuilds world (rocks+colliders, wood, swaying plants) and falls back to
  preset when empty. Details: [aquascape_editor_stage55.md](docs/aquascape_editor_stage55.md).
- Stage 56 (2026-12-22): **Genetics v2**—five diploid loci (colour, pattern,
  tail, dorsal, body) + quantitative size QTL, dominance resolver to visual
  template, exact percentage cross forecast (1024 states), full Fish Card
  loci display and automatic upgrade of v1 genomes. Lifecycle 31/0. Details:
  [genetics_v2_stage56.md](docs/genetics_v2_stage56.md).
- Stage 57 (2026-12-22): **Daily Care**—Daily button panel with 3 rotating
  daily missions, claimable coins, all-mission bonus, care streak, and Care
  Shop (water polish, health tonic, colour/growth feed). Lifecycle 34/0.
  Details: [daily_economy_stage57.md](docs/daily_economy_stage57.md).
- Stage 58 (2026-12-22): **Fish Health**—ich/fin rot/dropsy risk from stress,
  overstock, hunger and bad water; Fish Card condition + Treat (15 coins,
  2–3 day treatment), health log, 3D mood bubbles ICH/FIN ROT/DROPSY/treating.
  Lifecycle 36/0. Details: [fish_health_stage58.md](docs/fish_health_stage58.md).
- Stage 59 (2026-12-22): **Photo Mode**—Photo button hides HUD, pauses
  simulation, camera presets Front/Side/Top/Close, auto orbit, and Take photo
  saves a HUD-free PNG to `user://photos/`. Details:
  [photo_mode_stage59.md](docs/photo_mode_stage59.md).
- Stage 60 (2026-12-22): **Tank Journal & Achievements**—Journal button opens
  event log + 14 achievements with one-time coin rewards; journal records
  feeding, water changes, births/deaths, breeding, treatment, daily claims,
  shop purchases and photos. Lifecycle 38/0. Details:
  [journal_achievements_stage60.md](docs/journal_achievements_stage60.md).
- Stage 61 (2026-12-22): **Cozy Breeder Orders**—a persistent Goal Card shows
  the next customer order; Orders panel has genetics-matched requests (colour,
  pattern, tail, dorsal, body, sex, adult, health) across 2–4 reputation-gated
  slots. Deliver matching fish via filtered chooser for coins + REP; reputation
  unlocks slots and 15–35% Care Shop/medicine discounts. Lifecycle 43/0.
  Details: [cozy_breeder_orders_stage61.md](docs/cozy_breeder_orders_stage61.md).
- Stage 62 (2026-12-22): **Tank Economy**—Add fish is now a paid Fish Shop
  (price per type + age, M/F selection, coins required); new Ornament Shop
  sells 5 procedural 3D ornaments that appear in the Aquascape Editor; fully
  completed orders now also grant a customer-gift ornament (or +35 coins if
  already owned). Lifecycle 48/0. Details:
  [tank_economy_stage62.md](docs/tank_economy_stage62.md).
- Stage 63 (2026-12-23): **Focus Mode + Guided Path**—default HUD now only
  shows tank selector + Tools, Goal Card, a left Coach Card, and a bottom dock
  (Feed/Water/Orders/Shop/Tools); all dense panels live in a Tools drawer and
  can be shown/hidden. Guided Path teaches 11 steps in order (feed → water →
  Fish Card → Daily → Orders → Fish Shop → Decor → Editor → Breed → Photo →
  Journal), awarding coins per step. Full mode toggles everything back.
  Lifecycle 52/0. Details:
  [focus_mode_guide_stage63.md](docs/focus_mode_guide_stage63.md).
