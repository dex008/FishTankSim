# B1 status — molly base kit (v0.3)

Status: **implemented and self-verified; awaiting visual review before B2**.
Last updated: 2026-12-18.

> Legacy note: B1 was the blockout base kit. The approved photo-quality hybrid
> kit and its restricted Phase 2 integration are documented in
> [`hybrid_phase2_status.md`](hybrid_phase2_status.md). B1 remains the fallback
> path (and the only path with full pectoral swaps and blend-shape morphs so far).

This is the Godot-only B1 base kit for the molly breeding mode. It does not
change the legacy tank/gameplay code, and the B1 runtime recipe is not the
final genetics phenotype compiler.

## Deliverables

| File | Purpose |
|---|---|
| `godot/tools/blender/build_molly_base.py` | Deterministic Blender generator for the body, shape keys, modular fins, eyes, masks and anchor metadata. |
| `godot/assets/molly/molly_base.glb` | Exported base kit: 20 MeshInstance3D nodes, 6 morph targets, 6,884 triangles, no textures. |
| `godot/assets/molly/molly_base_meta.json` | Fish-space anchor deltas for each blend shape, consumed by `MollyVisual`. |
| `godot/scripts/molly_visual.gd` | Runtime wrapper: shape keys, fin swapping, anchors, per-fish shader materials, stage/length scaling, eyes and swim. |
| `godot/scenes/molly_visual.tscn` | Empty Node3D scene with the `MollyVisual` script attached. |
| `godot/shaders/molly_visual.gdshader` | Procedural silver/melanin/xanthophore/blue/piebald pigment, fin masks, scale/gill/mouth hints, optional mosaic, swim vertex animation. |
| `godot/shaders/molly_eye.gdshader` | Procedural dark/ruby/amber/blue-diamond eye. |
| `godot/tools/molly_cases.gd` | 20 main + 12 special B1 test recipes. |
| `godot/tools/test_molly.gd` | Headless verification. |
| `godot/tools/molly_preview.gd` | Renders the main/special contact sheets. |
| `godot/tools/molly_bench.gd` + `.tscn` | 30-fish performance benchmark scene. |

Screenshots:

- [Main 20-recipe preview](../../docs/previews/molly_b1_main.png)
- [Special 12-recipe preview](../../docs/previews/molly_b1_specials.png)
- [TECNO 30-fish benchmark screenshot](../../docs/previews/molly_b1_phone_bench.png)

## Asset facts

- 1.0 unit = adult round-tail female nose-to-tail-tip, ~6.0 cm.
- Axes: Godot head `+Z`, up `+Y`, side `X`. Blender authoring: head `-Y`, up `+Z`.
- The `Body` has blend shapes: `body_balloon`, `body_male`, `body_gravid`,
  `age_fry`, `age_juvenile`, `age_subadult`.
- Named fin/eye nodes: `FinTailRound/Lyre/Veil/Butterfly`,
  `FinDorsalShort/Sail/Veil`, `FinAnalFemale`,
  `FinAnalMaleGonopodium`, `FinPelvicL/R`, `FinPectoralNormalL/R`,
  `FinPectoralLongfinL/R`, `FinPectoralButterflyL/R`, `EyeL/R`.
- `COLOR_0` masks: body `R=belly`, `G=head`, `B=back`; fins `R=root→tip`,
  `G=ray mask`, `B=tip/fan`. `A` is reserved.
- No custom glTF attributes, no per-fish textures.
- Fins/eyes have their own node pivots; `MollyVisual` blends anchor deltas from
  `molly_base_meta.json` with the active body shape values so fins stay attached
  when the body shape changes.

### Scaling

- Preview/test fallback: stage root scales `fry 0.34`, `juvenile 0.52`,
  `subadult 0.76`, `adult 1.0`.
- Final-game path: pass `length_cm` in the recipe. Root scale becomes
  `length_cm / 6.0`, regardless of stage (the age shape keys still change
  proportions). The 6.0 cm adult base therefore renders 7.2 cm balloon at 1.20
  scale and the same balloon shape at 4.8 cm stunted at 0.80 scale.
- Eye nodes use a small stage-dependent relative scale
  (`fry 1.42`, `juvenile 1.30`, `subadult 1.22`, `adult 1.16`).

### B1 recipe (temporary test contract)

`MollyVisual.apply_recipe(dict)` expects the B1 fields built by
`tools/molly_cases.gd`:

- `stage`: `fry|juvenile|subadult|adult`
- `sex`: `F|M`
- `seed`
- `body`: `{balloon, gravid}` (0..1)
- `fins`: `{tail, dorsal, pectoral, gonopodium, sneaky, tail_scale, dorsal_scale, pectoral_scale}`
- `eye`: `{iris: dark|ruby|amber|blue_diamond}`
- `color`: `{silver, melanin, cover, pattern, piebald, xantho, xantho_patchy,
  xantho_hue, blue, head_boost, head_hue, maturity, saturation, gravid_spot, stress}`
- `mosaic`: `{strength, seed}` (cosmetic overlay)
- `length_cm` (optional)
- `swim_amp`

B2 will replace this hand-authored recipe with the genetics phenotype compiler.
The base-kit contract (node names, masks, shape keys, scaling) stays.

## Verification

Commands (from repo root; Godot 4.8 console build and Godot 4.8 standard build):

```powershell
# Headless B1 contract test
godot --headless --path godot --script res://tools/test_molly.gd

# Existing suites (no gameplay changes were made)
godot --headless --path godot --script res://tools/test_core.gd
godot --headless --path godot --script res://tools/test_world.gd
godot --headless --path godot --script res://tools/test_ui.gd

# Contact sheets (OpenGL renderer)
$env:MOLLY_PREVIEW_SET = 'main'
$env:MOLLY_PREVIEW_PATH = (Join-Path $PWD 'docs/previews/molly_b1_main.png')
godot --path godot --rendering-driver opengl3 --resolution 1920x1080 --script res://tools/molly_preview.gd

$env:MOLLY_PREVIEW_SET = 'specials'
$env:MOLLY_PREVIEW_PATH = (Join-Path $PWD 'docs/previews/molly_b1_specials.png')
godot --path godot --rendering-driver opengl3 --resolution 1920x1080 --script res://tools/molly_preview.gd

# Desktop 30-fish benchmark (quits and prints one result line)
godot --path godot --rendering-driver opengl3 --resolution 1600x900 res://tools/molly_bench.tscn

# Regenerate the base kit (Blender 4.5.18 LTS)
blender -b --factory-startup -P godot/tools/blender/build_molly_base.py
```

Results at this checkpoint:

- `test_molly.gd`: **789 checks, 0 failures**.
- `test_core.gd`, `test_world.gd`, `test_ui.gd`: all **PASS**.
- Main/special previews render with the Godot OpenGL Compatibility renderer
  (shader compiles cleanly; saved PNGs verified).
- Desktop benchmark, 30 fish, 1280×720 uncapped:
  `avg_fps=357.17`, `worst_frame_ms=16.36` (worst FPS 61.1), Intel Arc 140V.
- TECNO LJ8k benchmark, 30 fish, OpenGL ES 3.2 / Mali-G615 MC2:
  `avg_fps=60.00`, `frames=301`, `time=5.017 s`, `worst_frame_ms=16.67`,
  viewport `1624×720`. The benchmark APK was built as a separate debug package
  (`com.dex008.tanksimbench`) with the main scene temporarily switched to the
  benchmark scene, then the project configuration was restored. It is not
  committed and does not replace the installed game.

## Acceptance mapping (`base_asset_spec_v1.md` §13)

- ✅ `molly_base.glb` imports cleanly; all named nodes and Body blend shapes found.
- ✅ Normal + `body_balloon`, male/female body shape, fry/juvenile/subadult/adult,
  and gravid shapes are implemented and rendered.
- ✅ 7 cm+ and stunted balloons use the same balloon shape; `length_cm` gives the
  correct relative scale (rendered in the special sheet). The genetics/care
  calculation that produces those cm values belongs to B2+.
- ✅ Tail/dorsal/pectoral/anal variants swap; gonopodium appears on adult males;
  `sneaky` renders a low sailfin. All variants appear in main/special previews.
- ✅ Pigments rendered: silver, platinum, black, gold, lemonhead, sunkist,
  dalmatian, marble, calico, sakura, golden panda, blue electric, albino/ruby,
  blue diamond, amber, zebra (bars); pattern coordinates continue onto fins.
- ✅ Somatic mosaic overlay has a cosmetic shader path; it does not read or write
  germline data. Eye/fin asymmetry variants are deferred to B2/B4.
- ✅ 30 fish at 60 FPS measured on TECNO (bench scene); desktop 60 FPS with large
  headroom.
- ✅ No per-fish external textures; recipes are deterministic from the supplied
  parameters and seed.

## Known limitations / deliberately deferred

- This is a **blockout-level base kit**, not final art. The body is a lofted mesh
  with procedural skin/fin detail; there is no sculpted operculum, lips, normal
  map or texture atlas. The spec's node/shape/mask contract is in place so
  higher-fidelity geometry can replace the mesh later.
- The B1 recipe is not the final genetics mapping. B2 must generate balloon,
  age, sex, fin and colour parameters from the genome and the QTL model.
- The phone measurement used a bench-only scene without the full tank, water
  shader, UI or care simulation; repeat the measurement after B3/B4 integration.
- Mosaic is currently a procedural dark patch only; asymmetric eye/fin variants
  and germline logging are B2 work.
- TripoSR/ComfyUI was evaluated as an optional organic-base generator and was not
  used: the available NB-01 side-view inputs produced a background shell fused
  with the fish, and the model has no blend shapes/modular fins. The parametric
  Blender kit is the source of truth.
