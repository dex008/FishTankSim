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
| `godot/assets/molly/molly_hybrid_triposr_core.glb` | Stage-10 hidden watertight safety core from TripoSR: 2,500 tris per kit; fills residual seams. |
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
- [Windows desktop tank run — closer orbit view](../docs/previews/molly_hybrid_tank_windows_closeup.png)
- [Stage-1 articulated swim phases — top-down, 3 recipes × 6 phases](../docs/previews/molly_hybrid_swim_stage1.png)
- [Stage-2 modular pectoral kinds — normal / longfin / butterfly](../docs/previews/molly_hybrid_pectoral_variants.png)
- [Stage-2 pectoral sculling phases — top-down](../docs/previews/molly_hybrid_pectoral_sculling.png)
- [Stage-3 tail cutout alpha before/after — 3/4 zoom](../docs/previews/molly_hybrid_tail_alpha_stage3.png)
- [Stage-4 pectoral hidden-flank detail — Telea blur vs scale transfer](../docs/previews/molly_hybrid_pectoral_inpaint_stage4.png)
- [Stage-4 lifted butterfly pectoral over scale-transferred flank](../docs/previews/molly_hybrid_pectoral_lift_stage4.png)
- [Stage-5 root-seam material-color diagnostic — body red, fins green](../docs/previews/molly_hybrid_root_seam_material_debug_stage5.png)
- [Stage-6 per-fin-type swim flex — tail and dorsal phase sheets](../docs/previews/molly_hybrid_fin_flex_stage6.png)
- [Stage-7 black cut-gap fix — animated before/after zoom](../docs/previews/molly_hybrid_cut_gap_fix_stage8.png)
- [Stage-8 belly vertical seam before/after — bottom view](../docs/previews/molly_hybrid_belly_vertical_cut_stage9.png)
- [Stage-9 dorsal-ridge bright highlight before/after — top view](../docs/previews/molly_hybrid_dorsal_ridge_stage10.png)
- [Stage-10 TripoSR safety core — with/without core comparison](../docs/previews/molly_hybrid_triposr_core_stage10.png)
- [Stage-10 live tank close-up](../docs/previews/molly_hybrid_tank_closeup_stage10.png)
- [Stage-10 live tank idle view](../docs/previews/molly_hybrid_tank_idle_stage10.png)
- [Stage-11 dorsal-ridge split-normal crease + stronger feathering before/after](../docs/previews/molly_hybrid_ridge_crease_stage11.png)
- [Stage-12 alpha edge smoothing before/after](../docs/previews/molly_hybrid_alpha_edges_stage12.png)
- [Stage-13 AgX tank highlight rolloff before/after](../docs/previews/molly_hybrid_tank_tonemap_stage13.png)
- [Stage-14 tuned hybrid swim flexibility before/after](../docs/previews/molly_hybrid_swim_tune_stage14.png)
- [Stage-15 root-anchored fin phase before/after](../docs/previews/molly_hybrid_swim_phase_anchor_stage15.png)
- [Stage-16 pectoral scull phase anchored + tuned before/after](../docs/previews/molly_hybrid_pectoral_scull_phase_stage16.png)
- [Stage-17 secondary fin flutter before/after](../docs/previews/molly_hybrid_swim_secondary_stage17.png) + [animated swim loop](../docs/previews/molly_hybrid_swim_loop_stage17.gif)
- [Stage-18 per-ray membrane ripple before/after](../docs/previews/molly_hybrid_swim_ripple_stage18.png) + [animated loop](../docs/previews/molly_hybrid_swim_loop_stage18.gif)
- [Stage-18 live TankSim swim capture GIF](../docs/previews/molly_hybrid_tank_swim_live.gif)
- [Stage-19 stress: tail variants](../docs/previews/molly_hybrid_stress_tail_stage19.png) / [dorsal](../docs/previews/molly_hybrid_stress_dorsal_stage19.png) / [pectoral+combo](../docs/previews/molly_hybrid_stress_pectoral_stage19.png) / [age & sex](../docs/previews/molly_hybrid_stress_age_sex_stage19.png)
- [Stage-21 five-lamp highlight audit after tuning](../docs/previews/molly_hybrid_lamp_audit_stage21.png)
- [Stage-22 Android APK rebuild & static verification](android_stage22_verification.md)
- [Stage-23 release package notes](release_stage23.md)
- [Stage-24 Plants care touch target, distinct lamp beams, open-top rim](stage24_ui_lighting_physics.md)
- [Stage-25 default aquascape tanks: Iwagumi / Jungle / Dutch / River biotope](aquascape_presets_stage25.md)
- [Stage-26 fish–rock collision + fish-triggered plant sway](aquascape_interactions_stage26.md)
- [Stage-27 softer per-vertex plant sway shader + fish gust spring](plant_flex_stage27.md)
- [Stage-28 emitter-specific light: LED bars diffuse/no cones, nanoClip & pendant one cone](light_emitters_stage28.md)
- [Stage-29 mixed food (flake/pellet/wafer/bloodworm) + real bite/chew feeding](feeding_stage29.md)
- [Stage-30 eight food varieties + Food selector (mixed or single type)](feeding_variety_stage30.md)
- [Stage-31 individuals, Add fish capacity warning, overstock death, time/breeding/growth, habitat chemistry](lifecycle_capacity_stage31.md)
- [Stage-32 water change, rehome/remove fish, Care XP badge, food colour/growth nutrition, time conversions](water_care_gamify_stage32.md)
- [Stage-33 fish chooser list for exact rehome/remove target](fish_chooser_stage33.md)
- [Stage-34 longer time ratios (default 1 real minute = 1 sim day) + satiety/starvation](slow_time_starvation_stage34.md)
- [Stage-35 movable/collapsible HUD panels, fish-image chooser, graphics settings](floating_ui_graphics_stage35.md)
- [Stage-36 mobile-friendly icon toolbar, safe graphics presets, reopenable collapsed panels](mobile_ui_graphics_fix_stage36.md)
- [Stage-37 fix TANK SETUP collapse hiding its own header/expand button](setup_panel_reopen_fix_stage37.md)
- [Stage-38 visible TIME ratio button label](time_button_visibility_stage38.md)
- [Stage-39 fix WATER & FISH header at top, stats panel movable/collapsible properly](stats_panel_header_fix_stage39.md)
- [Stage-40 Add fish panel: choose 13 fish types with thumbnails + age 0–60 days + capacity preview](add_fish_type_age_stage40.md)
- [Stage-41 cap time speed: 1m=1d / 1s=30m / 1s=60m / 1s=6h max](time_cap_stage41.md)
- [Stage-42 sound manager (ambient + SFX + volume settings) and visible filter outlet flow](sound_filterflow_stage42.md)
- [Stage-43 fix Add fish panel header/Close off-screen; fit in viewport with scroll list](add_fish_close_fix_stage43.md)
- [Stage-44 root plants into substrate: per-leaf carpet conform + rooted bases](plants_rooted_fix_stage44.md)
- [Stage-45 FIRST AQUARIUM guided onboarding missions](onboarding_missions_stage45.md)
- [Stage-46 completed guide next goals + Close guide + FRY WATCH who will give fry](missions_complete_frywatch_stage46.md)
- [Stage-48 Care XP rewards: LEVEL UP overlay, care titles, live TANK GRADE](care_rewards_celebration_stage48.md)
- [Stage-49 Fish Card (tap fish), rename/naming, 3D mood bubbles](fish_card_mood_stage49.md)
- [Stage-50 compact Fish Card sized to content (328×308)](fish_card_compact_stage50.md)
- [Stage-51 Android 1.55× font scaling + hybrid fish body alpha LOD fix](android_fonts_body_fix_stage51.md)
- [Stage-52 default starter tank: 2 pairs of adult mollies (4 fish)](starter_two_pairs_stage52.md)
- [Stage-53 Breeder Mode v1: pair selection, forecast, breeding log, strain collection, pedigree](breeder_mode_v1_stage53.md)
- [Stage-54 Genetics v1 (two-allele inheritance), Strain Collection Book, starter roster migration/reset](genetics_collection_stage54.md)
- [Stage-55 Aquascape Editor v1: custom batu/kayu/tanaman per tank](aquascape_editor_stage55.md)
- [Stage-56 Genetics v2: 5 loci + size QTL, phenotype resolver, percentage forecast](genetics_v2_stage56.md)
- [Stage-57 Daily Care: daily missions, streak, coins, Care Shop](daily_economy_stage57.md)
- [Stage-58 Fish Health & Treatments: ich/fin rot/dropsy, Treat 15 coins, health log](fish_health_stage58.md)
- [Stage-59 Photo Mode: hide HUD, pause simulation, camera presets, auto orbit, PNG snapshot](photo_mode_stage59.md)
- [Stage-60 Tank Journal & Achievements: automatic event log, 14 achievements with coin rewards](journal_achievements_stage60.md)
- [Stage-61 Cozy Breeder Orders: Goal Card, customer orders, genetics matching, reputation unlocks](cozy_breeder_orders_stage61.md)
- [Stage-62 Tank Economy: Fish Shop (paid fish), Ornament Shop, order gift ornaments](tank_economy_stage62.md)
- [Stage-63 Focus Mode, Tools drawer & Guided Path: progressive disclosure, 11-step coach with coin rewards](focus_mode_guide_stage63.md)

## Dokumentasi lengkap
- [Panduan Pengguna TankSim (Bahasa Indonesia)](PANDUAN_PENGGUNA_TANKSIM.md)
- [Referensi Teknis TankSim](REFERENSI_TEKNIS_TANKSIM.md)
- [Indeks seluruh dokumentasi](INDEX_DOKUMENTASI.md)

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
  ridges). Maximum visible triangles in any test recipe: **28,217** (after the
  Stage-7 cut-gap fix restored the body underlap beneath fin roots).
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
  maximum visible triangles 28,217 (post-Stage-7 cut-gap fix).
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

**Temporary all-hybrid roster (latest decision):** legacy tank fish are hidden
from the tanks for now. `TSWorld` defaults to `_hybrid_plan(N)` returning **N
hybrid slots for N saved fish**—the default 40 L tank is now **13 hybrid + 0
legacy**. The saved fish total and library schema are unchanged; existing
tanks get the all-hybrid cohort on the next world build. `TANKSIM_HYBRID=partial`
restores the previous 46% hybrid / 54% legacy A/B roster (6 hybrid + 7 legacy
on the 40 L tank); `TANKSIM_HYBRID=0` (also `off`/`legacy`) restores the
original all-legacy roster. Unset/default means all-hybrid.

Default 40 L tank (13 fish, all `MollyHybridVisual`):

| Stage | Count | Members — kit, world length (~cm) |
|---|---|---|
| adult | 6 | platinum blue-eye F — balloon .64 (6.4); blue-electric M — balloon .60 (6.0, gonopodium); sunkist F — balloon .62 (6.2); dalmatian veil+sail F — balloon .60 (6.0); gold F — normal .60 (6.0); sakura blue-eye F — balloon .58 (5.8) |
| subadult | 2 | calico F — balloon .43 (4.3); silver lyre+sail F — normal .44 (4.4) |
| juvenile | 3 | dalmatian F — balloon .27 (2.7); gold F — normal .30 (3.0); sakura F — balloon .29 (2.9) |
| fry | 2 | silver fry — normal .165 (1.7); gold fry — normal .18 (1.8) |

Hybrids are `MollyHybridVisual` nodes inside `TSWorld.fish_list`; they use the
same spawn points, school/separation/feeding/care logic and `_face_heading`
orientation as before. The world hands its existing swim phase, throttle
amplitude and stress state to the hybrid shader through
`MollyHybridVisual.set_swim_loop()`. The legacy material path remains only for
the `=partial` / `=0` rollback modes; it is not used by default.

- Integration test: `tools/test_hybrid_tank.gd` — **56 checks / 0 fails**
  (13 total, 13 hybrid, 0 legacy; 6 adult + 2 subadult + 3 juvenile + 2 fry,
  sizes .165–.64, swim amplitude/phase driven, partial/legacy mode checks).
- Full regression after the all-hybrid switch: `test_core`, `test_world`,
  `test_ui` PASS; `test_molly` 789/0; `test_molly_hybrid` 552/0.
- Added Windows Desktop export preset in `godot/export_presets.cfg`.
  Local debug build (gitignored): `godot/build/windows/TankSimGodotPrototype.exe`
  + `.pck` + console wrapper.
- Rebuilt and ran the exported `.exe` with OpenGL Compatibility on the Intel
  Arc 140V: log reported `molly roster: 13 fish, 1.7-6.4 cm, 13 variants
  (13 hybrid)` and the in-game captures above were saved from the exported
  all-hybrid build in the default 40 L tank.

### Fin/tail swim pass — Stage 1 + Stage 2 pectoral fins (2026-12-18)

`MollyHybridVisual` now assigns one shader material per fin role (tail, dorsal,
anal, pelvic) and passes each role's root-local anchor (`uFinRole`, `uFinRoot`).
The hybrid vertex shader uses a progressive spine wave, tail-tip lag/flex,
root-anchored secondary motion for dorsal/anal/pelvic (zero at each root) and
bend-aware normals. `set_swim_loop` reaches the body and all fin roles. Static
previews with `swim_amp=0` are unchanged. New swim review tool + test:
`molly_hybrid_swim.gd`, `test_hybrid_swim.gd` (46/0); 30-fish benchmark 370 FPS.

**Stage 2 pectoral modularization:** `MollyHybridVisual` now extracts left/right
pectoral sheets from body flank faces inside a traced fin cutout, cached once
per kit, over an inpainted body detail atlas. Recipe `fins.pectoral` supports
normal / longfin / butterfly (vertex stretch about the root, plus
`pectoral_scale`); `uFinRole=5` sculls the free edge with side phase. Static
pose remains the original photo fan. New assets:
`molly_hybrid_pectoral_normal.png`, `_balloon.png`; `molly_hybrid_detail_*`
are now inpainted. New `test_hybrid_pectoral.gd`: 39/0. `test_molly_hybrid`
triangle budget restored to 28k (actual 27,994 after Stage-3 body-duplicate
cleanup); 30-fish benchmark 359.17 FPS.
Details, previews and open limits (soft inpaint behind lifting fin, stretched
variants instead of new sculpts, seam/alpha cleanup still open) are in
[`hybrid_fin_swim_pass.md`](hybrid_fin_swim_pass.md).

**Stage 3 fin-root / alpha cleanup (partial):** kit rebuild removes body faces
that were duplicated into fin root skirts (single surface at roots; max visible
triangles 27,994, back under 28k). Tail detail-atlas alpha is opened/closed and
Gaussian-antialiased inside the tail ROI for both kits; before/after preview
above shows the cleaner normal-tail edge. The bright crescent at the normal
tail root was **not** fixed by duplicate removal or shader highlight
flattening; it is a photographic/normal base highlight and remains open.
Details: [`hybrid_fin_swim_pass.md`](hybrid_fin_swim_pass.md).

**Stage 4 pectoral hidden-flank detail:** the Telea smear behind each pectoral
cutout was replaced by a band-limited scale transfer — Telea low frequency plus
the high-pass of a clean donor band from the same atlas (upper flank, shifted
down 112/113 px) over the feathered mask. RGB-only; the Stage-3 tail alpha is
preserved. The new previews above show the atlas before/after and a lifted
butterfly pectoral exposing the scale-transferred flank. More root-seam
experiments (matte root-cap, detail flattening, albedo darkening) were tried
and reverted; the bright tail-root crescent remains open. Full suite remains
green; details in [`hybrid_fin_swim_pass.md`](hybrid_fin_swim_pass.md).

**Stage 5 root-seam diagnosis (seam still open):** a temporary material-color
debug tint showed the bright crescent sits on the **body material** at the
tail/dorsal roots, not the fin. Re-tested an anchored matte root cap on the
body+fin with the real `uFinRoot`/dorsal anchors: ROI p95 brightness moved only
0.907→0.885 and the line stayed visible; a full matte cap (roughness 1,
specular/metallic/clearcoat 0) did not clear it. All such code was reverted;
only the `uFinRole` comment (now including role 5) remains. It is not ordinary
material gloss — likely a baked body-root highlight or normal discontinuity,
needing a texture-space root-strip retouch or explicit normal blending.
Details and the debug preview are in [`hybrid_fin_swim_pass.md`](hybrid_fin_swim_pass.md).

**Stage 6 per-fin-type swimming flex:** `uFinFlex` now gives each fin kind its
own secondary-motion amplitude and phase lag — tail round .80 / lyre 1.04 /
veil 1.20 / butterfly 1.32; dorsal short .74 / sail 1.12 / veil 1.30;
pectoral normal .90 / longfin 1.06 / butterfly 1.18; anal .92 / pelvic .84.
Static poses are unchanged; the shared spine wave is preserved. New
`tools/test_hybrid_fin_flex.gd` **30/0**; full regression green; 30-fish
benchmark 329.49 FPS (worst 4.95 ms). New review sheets are linked above.
The full mapping and breeding-asset compatibility note are in
[`hybrid_fin_swim_pass.md`](hybrid_fin_swim_pass.md) and
[`molly_breeding_plan.md`](molly_breeding_plan.md). Two follow-up invasive
root-seam attempts (cross-boundary normal averaging and strong albedo
darkening) also failed and were reverted; seam remains open.

**Stage 7 black cut-gap fix (2026-12-19):** the empty gaps at fin cuts were
caused by `tail_variants()`/`dorsal_variants()` scaling the overlap skirt and
root ring about the anchor, moving them off the body's fixed cut boundary.
Variants now use a smooth root weight (skirt/base locked, original enlargement
kept toward the free edge). The Stage-3 alpha cleanup had also erased opaque
body pixels around the tail root (normal 1,492 / balloon 2,142); body/dorsal/
anal/pelvic alpha is restored from the pre-cleanup copy while tail alpha stays
cleaned. Body underlap beneath fin roots is restored too: max visible
triangles **28,217**, budget 29k. Full regression green (all 10 suites; new
flex 30/0); 30-fish benchmark 278.13 FPS (worst 13.67 ms). Static + animated
close-ups show the junction hole gone. Details/preview:
[`hybrid_fin_swim_pass.md`](hybrid_fin_swim_pass.md).

**Stage 8 belly/body vertical seam fix:** after Stage 7, a dashed blue gap
still ran vertically along the belly midline (bottom/front view); disabling
alpha scissor removed it. Body-only UV-triangle coverage was rasterised (with
a 2px dilation) and every non-opaque pixel inside it was made alpha=255 and
RGB-inpainted. Normal 11,073 px / balloon 7,701 px filled; tail alpha cleanup,
fin alpha, meshes, shaders and triangle counts untouched. Bottom/front
close-ups show continuous belly skin. Preview linked above; details in
[`hybrid_fin_swim_pass.md`](hybrid_fin_swim_pass.md). Full regression green
(10 suites; max visible triangles 28,217).

**Stage-8 residual anal/pelvic root alpha:** a few punctures survived the body
atlas fill. Isolation tests traced them to the anal/pelvic fin materials at
their root band, not the body. The shader now makes that feathered band opaque
for `uFinRole` 3/4:
`max(texel.a, 1.0 - smoothstep(0.035, 0.090, abs(v_fish_pos.y - uFinRoot.y)))`.
Bottom and front close-ups now have zero enclosed background pixels along the
belly line. Body-atlas counts unchanged; shader-only follow-up.

**Stage 9 dorsal-ridge highlight feathering:** the white centre-back line in
the in-game screenshot was body dorsal-ridge detail/glint plus specular (hiding
the dorsal fin did not remove it; matte removed it on black fish). A narrow
body-only shader ridge strip now caps bright detail at 0.58, suppresses glint,
multiplies albedo by 0.80, and blends roughness 0.48→0.86 / specular 0.34→0.06,
metallic −50% / clearcoat −80%. Silver top-view centre/adjacent luminance ratio
**1.109 → 0.995**; black-fish white midline removed. All 10 suites green.
Preview linked above; details in [`hybrid_fin_swim_pass.md`](hybrid_fin_swim_pass.md).

**Stage 10 TripoSR watertight safety core:** the provided `fish_cut.obj` is a
closed single-component manifold (16,596 v / 33,188 tri; 0 boundary edges) but
has no UVs/material/rig and has fused blobby fins. It was decimated to 2,500
triangles / 1,252 vertices and fitted just inside each hybrid kit as
`molly_hybrid_triposr_core.glb` (Normal_Core, Balloon_Core). It follows the
active kit, recipe pigment, and spine wave; no alpha cutout; mode 2.0 with
neutral desaturated/darkened core skin. This gives every recipe an opaque
watertight backstop for residual seam/transparent pixels while keeping the
current modular fins, PBR photo skin, and breeding recipes. +2,500 active
triangles makes the measured max **30,717** (budget 31k). New test
`test_hybrid_triposr_core.gd` 21/0; all 11 suites green. Full body-shape
replacement (retopology + UV transfer) remains a separate next step.

**Stage 11 dorsal-ridge split-normal crease + stronger feathering:** the
Stage-9 cap left a bright yellow 2–3 px stripe at close zoom on dark-backed
xanthic fish. A/B hiding fins/core proved the source is the body: baked photo
ridge plus split normals on the dorsal midline. The vertex shader now blends
body NORMAL toward `(0,1,0)` by 0.95 across a narrow top strip
(`abs(x) .002→.020`, `y .020→.060`); the fragment ridge mask is slightly wider
(`.003→.018`) with detail cap **0.40**, detail glint ×0.05, albedo ×**0.62**
(plus the existing PBR feathering). Bright yellow stripe is gone from the
reproduced dark-orange top view (see preview); all 11 suites green.

**Stage 12 alpha edge smoothing + defringe:** render mode uses
`depth_prepass_alpha` with a mip-LOD1 soft alpha remap
`smoothstep(0.18,0.64,soft_alpha)`, and partial-alpha edge pixels pull detail
65% toward neutral midtone. This replaces hard 0.36 scissor staircase edges and
white cutout fringe. MSAA stays 2× (4× test reverted). All 11 suites green;
30-fish desktop benchmark single run 126 FPS / worst 26.8 ms.

**Stage 13 tank highlight rolloff:** tank environment switched from ACES
(exposure 1.0) to **AgX at exposure 1.35** in `main.gd`. Same fullSpectrum
frame: mean luminance 80.2→79.4, chroma 29.5→29.2, pure-white pixels 0.85%→
0.17%, luminance >245 1.96%→0.70%. Tail/dorsal root white crescent remains
open: body/fin shader-space matte/albedo/detail masks had no effect or created
dark collars/spots, so all were reverted; it needs an atlas retouch or Body-v2
mesh change. Pectoral fin colour re-checked and found consistent with recipe.
Preview linked above.

**Stage 14 tuned hybrid swim flexibility:** kept the photo hybrid body rather
than replacing it with the procedural v3 scratch body. Increased shader wave
amplitude **0.043→0.060**, tail fan flex **0.034→0.043**, dorsal 0.015→0.018,
anal 0.012→0.014, pelvic 0.009→0.011; widened the spine envelope to
`1-smoothstep(-0.46,0.22,z)`. Bend-aware slope updated to match. Fin roots
stay anchored (`t²` secondary motion). Compared at amp 1.0, four phases:
Normal/Balloon tail stroke wider and rear-body bend earlier; 3/4 closeup photos
show roots attached. Static previews unchanged; all 11 suites green. The
procedural v3 experiments remain scratch only. Preview linked above.

**Stage 15 root-anchored fin secondary phase:** tail/dorsal/anal/pelvic
secondary swing now starts at `root_phase = uSwimPhase - uFinRoot.z*6.0`
(body wave phase at the fin anchor) with longer trailing lag; amplitudes stay
at Stage-14 values, root displacement remains zero. Four-phase top/close 3/4
renders confirm seated roots and smoother fin trailing. All 11 suites green.

**Stage 16 pectoral scull:** pectoral scull now follows the body wave under
the shoulder (`root_phase + side*0.55 + t*1.25*flex`), lift **0.030/0.010 →
0.034/0.011 per fin kind**, trail/beat 0.014/0.015→0.016/0.016. Opposing left/
right phase and zero-root lift preserved. Close 3/4 four-phase check shows a
wider coherent scull arc with seated roots. All 11 suites green.

**Stage 17 secondary fin flutter:** boosted free-edge flutter on tail/dorsal/
anal/pelvic (roots still zero, `t²`): tail vertical flap 0.006→0.009 + fold
0.005; dorsal lateral 0.018→0.025, z 0.005→0.008 + vertical 0.004; anal
0.014→0.020, z 0.003→0.005 + vertical 0.005; pelvic 0.011→0.016 + z 0.004.
Four-phase closeups show livelier dorsal/pelvic/anal tips with roots seated.
All 11 suites green.

**Stage 18 per-ray membrane ripple:** small travelling ripples across fin
width (`x` phase terms) added to tail/dorsal/anal/pelvic/pectoral, all
`t²`-weighted and amplitude-gated. Free edges undulate individually instead of
moving as one rigid sheet; roots stay fixed. All 11 suites green.

**Stage 19 max-amplitude stress pass:** 17 configurations × 2 opposite peak
phases at tank max `swim_amp≈1.033`, 3/4 ortho 1.28: all tail kinds
(round/lyre/veil/butterfly), dorsal short/sail/veil, pectoral
normal/longfin/butterfly, combined veil+sail+butterfly, normal/balloon males
with gonopodium, subadult veil+sail, juvenile calico, silver fry, gravid
balloon. No new root detachment/tear/body penetration from Stage-14–18 tuning;
old photo root highlights remain a known close-up limit. No code change.

**Stage 21 lamp highlight audit:** all five lamp profiles captured in the
production build. twinBar was heavily clipped (pure-white pixels 3.685%,
lum>245 7.136% of region); reduced `render_gain` twinBar 1.36→1.18 and
nanoClip 0.58→0.50 to keep the existing lamp-ordering test. twinBar clipping
after: 2.461% / 5.145%, mean lum 64.9→62.8; nanoClip mean 49.5→47.3. Other
profiles unchanged. Full 11-suite regression green. Residual twinBar highlights
are mostly direct lamp/substrate, less blown; Stage 20 atlas retouch deferred.
Stage-20 scratch retouch experiment (Balloon root rectangles, bright pixels →
local median) was rejected: bright root rims remained while dorsal scale
contrast/silver sparkle dropped; production atlas restored/verified, no asset
change. A/B linked in `hybrid_fin_swim_pass.md`.

**Stage 22 Android APK rebuild:** exported fresh debug APK from Stage-21
source; 41,702,314 bytes, arm64-v8a, package `com.dex008.tanksimgodot`,
versionName 0.2.3-godot, minSdk24/targetSdk36; apksigner v2+v3 verify and
aapt2 badging exit 0. Added missing `godot/icon.png` and wired it into
project + Android preset (removed Godot's “No project icon” export error).
Copied APK to `dist/TankSimGodot-0.2.3-debug.apk`. **Device follow-up
2026-12-22:** TECNO LJ8k became available via ADB; old Dec-17 APK was still
installed, so installed the new APK (`install -r` Success), pulled installed
APK hash matched, cold launch 1730 ms, landscape UI screenshot verified,
touch zoom/orbit responded, Godot log clean (13 hybrid fish), and settled
SurfaceFlinger rate **60.0 FPS** (median 16.66 ms; initial foreground warm-up
sample transient 44 FPS). Manual pinch and SAF flows not repeated. Full
11-suite regression green. See `android_stage22_verification.md`.

## Known limitations (read before calling Phase 2 finished)

- **Pectoral fins are modular now (Stage 2), but not yet sculpt-perfect.** The
  moving sheet is extracted from body-flank faces inside the traced fin cutout
  over an inpainted + scale-transfer body atlas (Stage 4); when it lifts, the
  flank behind now shows donor-flank scales instead of a soft Telea blur, though
  the donor is a shifted copy and its lower mask edge can still show on extreme
  lifts. Longfin/butterfly are vertex-stretched versions of the same photo fan,
  not distinct sculpts.
- **No true hybrid blend shapes.** Normal/balloon are two approved body shapes
  selected at `balloon >= 0.5` (no continuous morph). Male/gravid and age
  variation are approximated by proportion/root scaling. `body_balloon`,
  `body_male`, `body_gravid` and `age_*` morph targets exist only on the legacy
  B1 body.
- **Fin variants are photo-deformation derivatives**, not fresh sculpts. Root
  joins show a faint bright crescent in some 3/4 views (especially the normal
  tail root); Stage 3 removed duplicate body faces under the fin skirts and
  smoothed the tail cutout alpha (normal/balloon), so the ragged edge is much
  cleaner, but the root highlight seam remains open and needs normal blending
  or root-strip retouching. Source fin masks are alpha cutouts, so extreme
  close-ups are not perfect.
- **Generator provenance is scratch.** The deterministic kit builder and region
  label preparation are `_molly_tmp/hybrid/build_hybrid_kit.py` and
  `make_hybrid_regions.py`, using the approved NB-01/NB-03 .blend prototypes and
  the enhanced reference textures. Those source files are not committed yet;
  the GLB/detail maps in `godot/assets/molly` are the committed source of truth
  for the game/runtime. Package the generator inputs before claiming clean-clone
  reproduction.
- The hybrid runtime is a new class/file. `molly_visual.gd` and
  `scenes/molly_visual.tscn` still point at the B1 blockout for the rollback
  path; the live tank fish spawned by `TSWorld` now use `MollyHybridVisual`
  by default (temporarily all-hybrid), with legacy B1 available via
  `TANKSIM_HYBRID=0`.
- B2 genetics, care, gameplay and UI are untouched. The B1 recipe is still the
  temporary phenotype contract; genetics must compile into it later.
