# B1.5 Hybrid Phase 2 — modular molly kit

Status: **Phase 2 first integration pass implemented and self-verified; awaiting visual review before B2**.
Last updated: 2026-12-18.

The approved Phase 1 hybrid prototypes (NB-01 normal + NB-03 balloon, photo body
detail + rounded dorsal ridge) have been turned into a modular Godot asset kit.
The old B1 kit stays in the repo as the legacy/rollback path; no gameplay or B2
genetics changes were made.

## Deliverables

| File | Purpose |
|---|---|
| `godot/assets/molly/molly_hybrid_base.glb` | Hybrid kit: two photo-body kits (Normal, Balloon), 13 mesh nodes per kit, modular fins/eyes. |
| `godot/assets/molly/molly_hybrid_detail_normal.png`, `molly_hybrid_detail_balloon.png` | Neutral grayscale photo-detail maps (1024², alpha cutout) sampled by the hybrid shader. |
| `godot/assets/molly/molly_hybrid_base_meta.json` | Kit roots, prefixes, eye anchor/radius and fin anchors for the hybrid kit. |
| `godot/scripts/molly_hybrid_visual.gd` | New `MollyHybridVisual` runtime: kit switching, fin swaps, scaling, recipe pigment, eyes, swim. |
| `godot/shaders/molly_hybrid.gdshader` | B1 recipe pigment/pattern system layered over the photo detail; alpha cutout; continuous swim wave. |
| `godot/shaders/molly_eye.gdshader` | Reused modular eye shader (dark / ruby / amber / blue-diamond, etc.). |
| `godot/tools/test_molly_hybrid.gd` | Headless verification for the hybrid kit + runtime. |
| `godot/tools/molly_hybrid_preview.gd` | Main/special 20 + 12 recipe contact sheets. |
| `godot/tools/molly_hybrid_hero.gd` | 2×2 larger quality sheet, side or 3/4 view. |
| `godot/tools/molly_hybrid_bench.gd` + `.tscn` | 30-fish hybrid benchmark scene. |

Previews:

- [Hero 3/4 — photo detail, modular fins, recipe pigment](../docs/previews/molly_hybrid_hero_3q.png)
- [Hero side](../docs/previews/molly_hybrid_hero_side.png)
- [Reference-led colour morph sheet — platinum, gold, sunkist, dalmatian, calico, blue electric](../docs/previews/molly_hybrid_colors.png)
- [Main 20 recipes](../docs/previews/molly_hybrid_main.png)
- [Special 12 recipes](../docs/previews/molly_hybrid_specials.png)
- [Windows desktop tank run — UI view](../docs/previews/molly_hybrid_tank_windows.png)
- [Windows desktop tank run — closer orbit view](../docs/previews/molly_hybrid_tank_windows_screen.png)

### Reference-led colour pass (after the first Phase 2 commit)

After visual review the muted/grey-blue coloration was reworked against real
balloon molly references: see [`molly_coloration_refs.md`](molly_coloration_refs.md)
for the sources (Molly Jaya breeder gallery, Tropical Fish & Aquariums) and the
morph-by-morph observations.

- Silver/platinum now uses a nonlinear wild-slate → pearl-platinum ramp with a
  cool lavender pearl tint and brighter belly; gold/sunkist use a saturated
  yellow → gold/orange → red xanthophore ramp.
- **Blue-electric correction:** it is now platinum-based with a prominent cyan
  electric sheen + sparse fine brown-black flecks (per tank-builder domain
  correction), not a full cobalt/blue body.
- Scale glints are pigment-tinted (cool pearl on silver, warm gold on xanthic,
  cyan on blue, muted on melanic), with a faint blue/teal sheen for black fish.
- Dalmatian/tiger marks are now irregular warped spots of varied radii plus a
  fine speckle layer, and zebra bars are wider, more ragged. Calico-type
  patchy xantho+piebald fish get a denser black-dot layer (calico has many
  black dots).
- Preview lighting was neutral-warm instead of blue-washed, so colour recipes
  read closer to their intended hues.
- New colour sheet tool: `tools/molly_hybrid_colors.gd`; refreshed previews
  above. Calico's patch layout and marble's second hue remain simpler than the
  photos, and the tank-builder still finds the overall look too synthetic;
  those remain future refinement targets (see reference notes).

## What changed from B1

- **Body**: the approved Phase 1 photo-skinned balloon and normal bodies are
  used instead of the B1 loft. The approved raised dorsal ridge is part of each
  body mesh. The two bodies are separate kit variants, not B1 blend shapes.
- **Modular fins**: tail (round / veil / lyre / butterfly), dorsal (short / sail
  / veil), anal female / male gonopodium and pelvic are separate nodes with
  root pivots. Base round/short fins are the approved photo fins; other tail and
  dorsal variants are deformed variants of those photo fins. Fin roots have a
  5 px overlap into the body, and custom split normals are copied where
  available.
- **Body/fin split**: mesh faces from the approved full-fish prototypes were
  classified by UV against traced body polygons and connected fin regions
  (tail/dorsal/anal/pelvic). Body polygons retain the dorsal ridge.
- **Eyes**: two modular sphere nodes (new `molly_eye.gdshader` materials) overlay
  the painted photo eyes; iris palette remains recipe-driven.
- **Colour/pattern**: photo detail is a *neutral grayscale detail map*; albedo,
  silver/slate, blue iridescence, xanthophores, melanin spots/bars/streaks,
  piebald, head hue/boost, mosaic and stress are applied by the hybrid shader.
  Patterns are computed in fish-local coordinates, so they continue over modular
  fins. No per-fish external textures are created.
- **Scale**: the same B1 recipe contract and 20 + 12 recipes are accepted.
  `length_cm` uses `length_cm / 6.0`; stage fallback scales are unchanged.
  `body.balloon >= 0.5` selects the balloon kit, otherwise normal. Male/gravid
  are subtle kit proportion changes; ages use stage scaling. There are no B1
  blend-shape targets on the hybrid body.

## Asset facts

- GLB: ~8.43 MB, 26 mesh nodes total (13 per kit), 2 embedded detail textures.
- Per kit: Body, 4 tail modules, 3 dorsal modules, FinAnalFemale,
  FinAnalMaleGonopodium, FinPelvic, EyeL, EyeR.
- Active body triangles: Normal 19,731; Balloon 18,159 (including their dorsal
  ridges). Maximum visible triangles in any test recipe: **27,121**.
- Node naming: `KitNormal/Normal_Body`, `Normal_FinTailRound`, …; kit lookup in
  `MollyHybridVisual` uses the B1 suffix names (`Body`, `FinTailRound`, …).
- Textures are 1024²; the detail map is neutral so the same kit serves all
  colours. The original photographic colour is not stored in the neutral map.

## Verification

```powershell
godot --headless --path godot --script res://tools/test_molly_hybrid.gd
godot --headless --path godot --script res://tools/test_molly.gd
godot --headless --path godot --script res://tools/test_core.gd
godot --headless --path godot --script res://tools/test_world.gd
godot --headless --path godot --script res://tools/test_ui.gd

# previews / hero (OpenGL renderer, non-headless)
$env:MOLLY_PREVIEW_SET='main'; $env:MOLLY_PREVIEW_PATH=(Join-Path $PWD 'docs/previews/molly_hybrid_main.png')
godot --path godot --rendering-driver opengl3 --resolution 1920x1080 --script res://tools/molly_hybrid_preview.gd
# specials: MOLLY_PREVIEW_SET='specials', path molly_hybrid_specials.png
$env:MOLLY_HERO_VIEW='threequarter'; $env:MOLLY_HERO_PATH=(Join-Path $PWD 'docs/previews/molly_hybrid_hero_3q.png')
godot --path godot --rendering-driver opengl3 --resolution 1920x1200 --script res://tools/molly_hybrid_hero.gd
# hero side: MOLLY_HERO_VIEW='side', path molly_hybrid_hero_side.png

# desktop benchmark, 30 fish, 1280x720 uncapped
godot --path godot --rendering-driver opengl3 --resolution 1280x720 res://tools/molly_hybrid_bench.tscn
```

Results at this checkpoint:

- `test_molly_hybrid.gd`: **552 checks, 0 failures**; all 32 recipes pass;
  maximum visible triangles 27,121.
- `test_molly.gd`: **789 checks, 0 failures** (legacy B1 kit unaffected).
- `test_core.gd`, `test_world.gd`, `test_ui.gd`: all **PASS**.
- OpenGL Compatibility previews rendered without shader errors; images above
  were regenerated from the integrated hybrid kit.
- Desktop hybrid benchmark (Intel Arc 140V, 30 fish, 1280×720, uncapped):
  **avg_fps 252.93** after the blue-electric/calico correction, frames 1,266 /
  5.005 s, worst frame **15.44 ms** (64.8 FPS). Earlier runs: 394.14 FPS
  (reference-led colour pass) and 512.60 FPS (initial Phase 2). No phone
  benchmark was run for this hybrid pass.

## Tank integration and Windows desktop run (2026-12-18)

`TSWorld` now installs a **partial hybrid molly roster in the existing tanks**;
no library schema changed and each tank's fish total stays equal to its saved
fish counts. For a tank with N fish, `_hybrid_plan(N)` selects up to 6 hybrid
slots (46% of N, at least 1 leaving at least one legacy fish); the remaining
slots spawn the original legacy fish. Empty/single-fish tanks stay legacy.
`TANKSIM_HYBRID=0` disables the hybrid roster for A/B/perf runs.

Default 40 L tank (13 fish): **7 legacy + 6 hybrid**. The six hybrid slots are:

| Slot | Stage | Kit / length (world units) | Recipe |
|---|---|---|---|
| platinum adult F | adult | Balloon, 0.64 (~6.4 cm) | platinum blue-eye |
| dalmatian juvenile | juvenile | Balloon, 0.27 (~2.7 cm) | dalmatian |
| silver fry | fry | Normal, 0.165 (~1.7 cm) | silver/pearl, maturity 0 |
| calico subadult | subadult | Balloon, 0.43 (~4.3 cm) | calico |
| blue-electric adult M | adult | Balloon, 0.60 (~6.0 cm) | blue-electric, male/gonopodium |
| gold juvenile | juvenile | Normal, 0.30 (~3.0 cm) | gold, maturity 0.55 |

Hybrids are `MollyHybridVisual` nodes inside `TSWorld.fish_list`; they use the
same spawn points, school/separation/feeding/care logic and `_face_heading`
orientation as legacy fish. The world hands its existing swim phase, throttle
amplitude and stress state to the hybrid shader through
`MollyHybridVisual.set_swim_loop()`. Legacy fish keep their original material
path. Existing tanks therefore get the new cohort automatically on the next
world build.

- New integration test: `tools/test_hybrid_tank.gd` — **31 checks / 0 fails**
  (13 fish total, 6 hybrid, 7 legacy, stages fry+juvenile+subadult+adult,
  sizes .165–.64, swim amplitude/phase driven, `TANKSIM_HYBRID=0` rollback).
- Full regression after integration: `test_core`, `test_world`, `test_ui` PASS;
  `test_molly` 789/0; `test_molly_hybrid` 552/0.
- Added Windows Desktop export preset in `godot/export_presets.cfg`.
  Local debug build (gitignored): `godot/build/windows/TankSimGodotPrototype.exe`
  + `.pck` + console wrapper.
- Ran the exported `.exe` with OpenGL Compatibility on the Intel Arc 140V:
  log reported `molly roster: 13 fish, 1.7-6.9 cm, 13 variants (6 hybrid)` and
  the in-game captures above were saved from the exported build. The desktop
  process was launched from the 40 L default tank with hybrid preview on.

## Known limitations (read before calling Phase 2 finished)

- **Pectoral fins are not modular yet.** The photo pectoral remains painted on
  the body texture. `molly_hybrid_visual.gd` accepts the B1 recipe's `pectoral`
  key but the hybrid runtime does not swap it; recipes such as “butterfly +
  longfin” and “longfin/butterfly pectoral” therefore still show the painted
  normal pectoral in the hybrid contact sheets. Use the legacy B1 path if a
  pectoral swap is required today. A proper fix needs the painted fin extracted
  and the body texture inpainted behind it; that is the next modular pass.
- **No true hybrid blend shapes.** Normal/balloon are two approved body shapes
  selected at `balloon >= 0.5` (no continuous morph). Male/gravid and age
  variation are approximated by proportion/root scaling. `body_balloon`,
  `body_male`, `body_gravid` and `age_*` morph targets exist only on the legacy
  B1 body.
- **Fin variants are photo-deformation derivatives**, not fresh sculpts. Root
  joins show a faint bright seam in some 3/4 views (especially the normal tail
  root); the normal tail edge still has a few ragged source-cutout pixels.
  Source fin masks are alpha cutouts, so extreme close-ups are not perfect.
- **Generator provenance is scratch.** The deterministic kit builder and region
  label preparation are `_molly_tmp/hybrid/build_hybrid_kit.py` and
  `make_hybrid_regions.py`, using the approved NB-01/NB-03 .blend prototypes and
  the enhanced reference textures. Those source files are not committed yet;
  the GLB/detail maps in `godot/assets/molly` are the committed source of truth
  for the game/runtime. Package the generator inputs before claiming clean-clone
  reproduction.
- The hybrid runtime is a new class/file. `molly_visual.gd` and
  `scenes/molly_visual.tscn` still point at the B1 blockout; no existing game
  scene was rewired to `MollyHybridVisual` in this pass.
- B2 genetics, care, gameplay and UI are untouched. The B1 recipe is still the
  temporary phenotype contract; genetics must compile into it later.
