# FishTankSim roadmap

Last updated: 2026-12-16. This is the working plan agreed for turning the single-tank
prototype into a multi-tank aquarium simulator. Scope for this iteration is **v0.2:
tank library + presets + lighting** (Phases 0–2). Later phases are deliberately not
built yet.

## Agreed decisions

1. **Tank sizes:** start with the eight fixed presets below; a free-form custom tank
   size creator comes later.
2. **Background tanks:** pause all tanks except the one currently being viewed. Later,
   simulate background tanks (including offline time catch-up) when returning to them.
3. **Editing:** setup-mode editing (catalog selection + generated layouts) first;
   free 3D placement/drag/rotate comes later.
4. **Scope:** Phases 0–2 for this release; editor, catalog expansion and deep
   simulation follow in later releases.
5. **Economy:** free sandbox for now. Later, breeding and selling fish can become the
   money source for buying tanks and equipment.
6. **Godot-only next phase (2026-12-17):** the web/Three.js app is frozen as a
   reference. Future development — starting with the molly breeding simulator —
   happens in `godot/` only. See [`godot/docs/molly_breeding_plan.md`](../godot/docs/molly_breeding_plan.md).

## Next milestone — v0.3 Molly breeding mode (Godot)

- Dynamic base molly with normal + balloon/short body, fry → juvenile →
  subadult → adult stages, male/female (gonopodium, gravid spot), modular tail
  (round/veil/lyre/butterfly), dorsal sail/short/veil and pectoral longfin/
  butterfly fins; procedural colour/pattern shader driven by genotype + seed.
- Polygenic threshold model for short-body/balloon (normal-looking carriers
  can throw short-body/balloon; balloon × balloon gives more balloon), pigment
  and fin loci, QTL, age/sex/condition expression, germline vs somatic mutations
  and environmental colour change.
- Livebearer breeding loop (pregnancy, fry, growth, bioload, fry survival),
  individual fish records, free DNA/genotype view, pedigree/inbreeding, and
  strain locking/registration. New tanks can be stocked from a chosen strain.
- Design docs: [`genetics_spec_v1.md`](../godot/docs/genetics_spec_v1.md),
  [`base_asset_spec_v1.md`](../godot/docs/base_asset_spec_v1.md),
  [`nano_banana_prompts_v1.md`](../godot/docs/nano_banana_prompts_v1.md),
  [`strains_catalog.json`](../godot/data/molly/strains_catalog.json).

## Tank presets (scene units = decimetres; W×D×H in cm)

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

Each preset also seeds a starter fish roster, substrate, filter, CO₂ system, light
model and dimmer level. In the temporary v0.2.2 roster, every fish is rendered
with one of the 11 built balloon molly GLBs (5–7 cm); the old hidden counts
still scale with tank size, and all mollies loosely school together. Compatibility
rules and a real molly catalog come with the catalog phase.

## Patch 0.2.3 — Fin/tail animation + intermittent schooling (done)

- Baked normalized per-vertex `_FIN` weights (tail, dorsal, anal/pelvic) from
  each variant's side cutout + body polygon into all 11 game GLBs, and added a
  `_FIN` attribute to the swim shader.
- Tail now swings around a peduncle hinge with lagging tips and foreshortening;
  dorsal sail ripples/flutters, anal/pelvic follow softly; body wave fixed to
  travel head→tail; tail beat raised to ~1.2–1.9 Hz with accumulated phase.
- Mollies no longer school constantly: slow shoal mood + periodic short solo
  roams (4–9 s) before rejoining; boids steering remains smooth with banking.
- Studied a real slow-motion Poecilia velifera video (Wikimedia Commons,
  CC BY-SA 4.0, Romik69) plus free molly clip references.
- Phone-only test on TECNO LJ8k: logcat `molly models loaded: 11/11 fin masks:
  11/11`, `molly roster: 13 fish, 5.2-6.8 cm, 11 variants`; screen recording
  and zoom-in tap test passed. No headless Chrome used.

## Patch 0.2.2 — Molly fish assets (temporary, done)

- All fish in TankSim now use the 11 balloon molly GLB models built from the
  project's Gemini reference sheets (Dalmatian, Calico, Lemonhead, Sakura;
  round / veil / lyre tails).
- Each fish picks a variant in catalog order and gets a length of 5–7 cm
  (0.50–0.70 scene units). Swimming uses a loose-molly shoal model: separation,
  alignment, cohesion with a varying shoal mood, intermittent short solo roams,
  rate-limited smooth heading changes and banking (no dart/burst); the vertex
  shader uses a stronger body-to-tail wave with accumulated, smoothly varying
  tail-beat phase. Zoom-in now allows 0.28× of the fitted camera distance for
  close-ups.
- GLB embedded textures resized to 512² RGBA for mobile; alpha cutout material
  (`alphaMode: MASK`), double-sided, clearcoat and the existing swim shader.
- Existing libraries and backups stay compatible; all fish render as mollies.
  Backup files from earlier test sessions were deleted from the PC and phone.
- Web/Android smoke test: 11/11 models loaded, all fish sizes within 5–7 cm,
  all 11 variants appear in the 40 L and 90 L tanks.

## Patch 0.2.1 — Backup & restore (done)

- Portable whole-library backup: one JSON file containing every tank's preset,
  layout seed, fish roster, equipment/lighting settings, substrate, water
  chemistry and plant health. Not scene geometry or images — those are rebuilt
  from the catalog/presets, so backups stay small (~4 KB for 3 tanks).
- Android: system Storage Access Framework dialogs via a WebView JavaScript
  bridge (`window.TankBackup`), no storage permissions. Save to Downloads/Drive/SD
  card or any document provider, then open the same file after reinstalling.
- Web: Blob download, hidden file input and a paste-text restore fallback.
- Restore shows a preview (tank count/names/export date) and requires a second
  confirmation; it replaces the current library and rebuilds the active tank.
- Backup format is versioned (`fishtanksim-backup`, backupVersion 1); records pass
  through the same normalisation as the live library, with unrecognised presets
  skipped and duplicate tank ids regenerated.
- Device test: save to Downloads via the Android picker, uninstall the app,
  reinstall, restore the file and confirm both tanks return.

## Phase 0 — Foundation (done in v0.2)

- Per-tank runtime: each tank owns its scene content, fish, plants, substrate,
  equipment, lighting, water chemistry and layout.
- Tank records and storage under a versioned schema (`src/tanks.js`), local-only
  persistence via `localStorage` (works in browser and Android WebView).
- The single 40 L demo becomes the default record in a library.
- Runtime cache: each visited tank is built once per session; switching shows/hides
  the cached scene and simulation runs only for the active tank.
- Corrected frame-timing bug so fish now travel at their intended speed while the
  slower body/tail stroke stays matched to it.
- Care/lighting advice, touch zoom and equipment controls retained.

## Phase 1 — Tank library + presets (done in v0.2)

- `My Tanks` overlay: cards show tank name (editable), preset, dimensions, water
  volume, fish count, light model and active state.
- Create tank wizard: name, preset, light, substrate, filter, CO₂; preset defaults
  pre-fill the form. Tank-specific dimensions drive the glass, substrate, hardscape,
  equipment, fish spawning and camera framing.
- View/switch via the HUD tank selector or a card's View button. Switching persists
  the current tank and closes care popovers.
- Duplicate and two-step delete; the last remaining tank cannot be deleted.
- Tank list and active tank survive reloads; a fresh start seeds one 40 L tank.
- All eight presets available; auto-layout scales the curated aquascape to the
  tank's proportions. Aquascape/plant/fish placement responds to tank size.
- Paused background tanks verified: water chemistry and plant health of inactive
  tanks do not change until viewed again.

## Phase 2 — Lighting (done in v0.2)

Five fixture models, each with a physical 3D fixture sized for the tank and a
lighting contribution:

| Model | Power | Coverage | Relative strength | Intended tanks |
|---|---:|---:|---:|---|
| Nano clip LED | 8 W | 30 cm | 0.85 | Nano / Mini |
| Slim LED bar | 18 W | 45 cm | 0.97 | 30–45 cm |
| Full-spectrum planted LED | 30 W | 55 cm | 1.12 | 40–60 cm |
| Pendant LED | 45 W | 65 cm | 1.25 | 60–90 L |
| Twin-tube LED bar | 55 W | 70 cm | 1.38 | 90 L |

- Effective light = model strength × coverage relative to tank width × depth factor
  (shallow tanks receive more light) × dimmer (0–100%). This now feeds the plant
  simulation and care popover (advice can say turn light on, raise dimmer, or upgrade
  the model).
- Tank setup panel has a Light selector and Dimmer slider per tank; each tank keeps
  its own light model, dimmer and on/off state. The global Light button remains.
- Fixture visuals differ by model: clip arm, low-profile bar, deeper full-spectrum
  housing, suspended pendant with wires, or twin-tube bar. Off/dim states visibly
  darken the emitters.
- Camera framing, shared key/glow lights and caustics adapt to tank size and light
  output.

## Phase 3 — Setup editor (next)

- Edit-mode overlay for the active tank with tabs: Tank, Substrate, Lighting,
  Filtration/CO₂/Aeration, Hardscape, Plants, Fish.
- Generated layouts from style templates (e.g. forest, island, river, Dutch) with
  density and regenerate controls; per-item swap/add/remove from the catalog.
- Later Editor B: free 3D placement with drag/rotate/scale handles, snapping,
  collision/clearance checks, undo/redo and touch-friendly controls.
- Custom tank size creator (preset but editable dimensions) fits naturally here.

## Phase 4 — Species + equipment catalog

- Expand fish, shrimp/snails, plants, stones, wood, substrate, filters, CO₂ systems,
  lights and other equipment.
- Species care sheet: minimum tank volume/length, school size, swim layer,
  temperature/pH, bioload, diet, compatibility, plant care needs.
- Tank setup warnings (e.g. "Angelfish: 90 L minimum", "Neon tetra prefer 6+").
- Reuse procedural builders; object data drives simulation parameters.

## Phase 5 — Deep simulation

- Volume- and stocking-driven waste, filtration load, dissolved oxygen and CO₂.
- Spatial light, shading, flow, plant competition and growth/melting.
- Water changes, maintenance, equipment ageing, temperature/heater options.
- Background tanks continue simulating, with offline catch-up on return.
- Breeding, selling and an economy for buying new tanks/equipment (replacing the
  current free sandbox) once the simulation can support it.

## Phase 6 — Android/polish

- Engine-portability spike completed as a full Godot 4.8 port in
  [`godot/`](../godot/README.md): tank library/presets, water chemistry,
  feeding/dosing, plant care, all 11 molly GLBs + fin/tail shader, all
  substrates/stones/woods/plants, filters/CO₂/lighting, screensaver, autosave
  and Android SAF backup/restore. Desktop and a TECNO LJ8k debug APK both run
  at 60 FPS; headless core/world/UI tests pass. The shipping app remains
  Three.js/WebView; visual art is procedurally simplified in the Godot port.
- Performance and memory budgets for phones; touch editor handles; release signing.
- Keep the APK self-contained and offline (Three.js is vendored; no CDN needed).

## Current engineering notes

- Units: 1 scene unit = 1 dm (0.1 m); gross litres = w × h × d in scene units.
- Tank-local coordinates are centred on the glass, so floor = −h/2, top = +h/2.
- `src/main.js` holds the shared renderer/camera/lights plus runtime manager, library
  UI, plant care, fish behavior and loop.
- `src/tanks.js`: presets, record normalization, library load/save.
- `src/lighting.js`: light catalog, effective-light formula, 3D fixtures.
- `src/substrate.js`, `src/aquascape.js`, `src/equipment.js`, `src/fishfactory.js`
  are the procedural asset builders reused by each runtime.
- Layout reuse: the curated aquascape/equipment is built in a 45×30×30 cm design
  space and scaled to each tank's dimensions, with hardscape/plants snapped to the
  local substrate height. A dedicated per-style layout generator is planned for the
  editor phase.
