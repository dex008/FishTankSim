# Molly base asset specification v1

Status: **draft for authoring** (2026-12-17). Engine: **Godot 4.8, GL Compatibility**
(desktop + Android TECNO LJ8k). This replaces the 11 per-strain GLBs as the
breeding-mode renderer. Legacy GLBs stay as fallback until B1/B2 are accepted.

## 1. Goals

- One reusable **molly base kit** instead of a GLB per strain.
- Support **normal body** and **balloon/short body** (blend shape), fry to adult
  stages, adult male/female, gravid female, gonopodium.
- Modular fins: tail (`round`, `veil`, `lyre`, `butterfly`), dorsal (`short`,
  `sail`, `veil`), pectoral (`normal`, `longfin`, `butterfly`), anal
  (`female`, `male gonopodium`), pelvic.
- Colour/pattern/mutation overlays are **procedural** (recipe-driven), not
  per-fish textures.
- v1 visual quality: semi-realistic, comparable to the current molly assets,
  no baked texture requirement. Mesh/material can be upgraded later without
  changing locus, recipe, save schema or node names.
- Godot-only target: no need to keep shader/material parity with Three.js.

## 2. Current assets vs new kit

The 11 current Godot molly GLBs are one-mesh, per-strain inflated-silhouette
models (~6.5k vertices / ~14k triangles, 1 material, no skin, no morph targets,
textures stripped to external PNGs). They cannot morph between tail types,
normal/balloon bodies, ages or sexes. The new kit replaces them for breeding
tanks.

Expected files in the repository (final paths):

```
godot/assets/molly/molly_base.glb          # meshes + blend shapes + materials
godot/assets/molly/README.md               # authoring notes, axes, masks, budgets
godot/docs/base_asset_spec_v1.md           # this file
godot/shaders/molly_visual.gdshader        # body + fins procedural shader
godot/shaders/molly_eye.gdshader           # iris/pupil shader
godot/scenes/molly_visual.tscn             # runtime assembly (or built in code)
godot/scripts/molly_visual.gd              # recipe/stage/fin application
```

## 3. Coordinates and scale

- Blender authoring: head **-Y**, up **+Z**, left/right **X**; glTF export with
  **+Y up** (default) → Godot/glTF: head **+Z**, up **+Y**, side **X**.
- Authored adult female = **1.0 unit** (head tip to tail tip, excluding veil
  extension). Runtime node scale = `standard_length_cm / 6.0` (base female 6.0 cm,
  male base 5.4 cm), so a 7 cm balloon is ~1.17 scale with the `body_balloon`
  shape — short/wide, but a large fish. Size comes from `body_size` QTL and care
  (`genetics_spec_v1.md` §4.4); it is independent of the balloon blend shape.
  Adult male is otherwise slightly slimmer via `body_male`.
- Origin at mid-body; all meshes under the `MollyVisual` root with identity
  transforms. Fin nodes carry their own attachment pivot (see §4).
- Normals/tangents clean; scale applied; no negative scale; no custom glTF
  attributes (`_FIN` is retired for the new kit).

## 4. Scene / node structure

Suggested hierarchy inside `molly_base.glb` (all names fixed so scripts can find
them by name):

```
MollyVisual (Node3D)
├─ Body                         MeshInstance3D  (blend shapes, Mat_Body)
├─ FinTailRound                 MeshInstance3D  (Mat_Fin)
├─ FinTailVeil                  MeshInstance3D
├─ FinTailLyre                  MeshInstance3D
├─ FinTailButterfly             MeshInstance3D
├─ FinDorsalShort               MeshInstance3D
├─ FinDorsalSail                MeshInstance3D
├─ FinDorsalVeil                MeshInstance3D
├─ FinAnalFemale                MeshInstance3D
├─ FinAnalMaleGonopodium        MeshInstance3D
├─ FinPelvicL / FinPelvicR      MeshInstance3D
├─ FinPectoralNormalL / R       MeshInstance3D
├─ FinPectoralLongfinL / R      MeshInstance3D
├─ FinPectoralButterflyL / R    MeshInstance3D
├─ EyeL / EyeR                  MeshInstance3D  (Mat_Eye)
```

- Only one tail, one dorsal, one anal, one pectoral set is visible per fish;
  `molly_visual.gd` toggles visibility.
- Each fin mesh has its **pivot at the body attachment**: tail at the peduncle,
  dorsal along the back ridge, anal at the vent, pectorals just behind the gill
  cover, pelvic below the belly. Local mesh extends away from the pivot:
  tail/dorsal/anal toward −Z (tail/back/down as appropriate), pectorals toward
  ±X and backward. Fin nodes are children of `MollyVisual`, not bone-parented in
  v1.
- **No skeleton in v1.** Swim motion and fin scaling are shader-driven in the
  fish's local space, so fin nodes must be authored in their rest pose relative
  to the body. (A skeleton can be added later as an optional upgrade.)

## 5. Blend shapes on `Body`

Blend shapes are authored in Blender and exported as glTF morph targets. All
are on the single `Body` mesh; values are 0..1 (combinations may be normalized
by the script when needed).

| Shape | Effect | Driven by |
|---|---|---|
| `body_balloon` | short-body/short-spine compressed torso, deeper belly, bulbous profile | `liability` from `genetics_spec_v1.md` §4.1, ramped by age stage |
| `body_male` | adult male: slimmer torso, slightly longer dorsal base/silhouette | sex + adult stage |
| `body_gravid` | adult female belly expansion | pregnancy state |
| `age_fry` | large head/eyes, tiny body, short fin bases, slender/translucent proportions | stage = fry |
| `age_juvenile` | intermediate proportions | stage = juvenile |
| `age_subadult` | near-adult proportions | stage = subadult |
| `age_adult` | neutral adult (can be the 0 baseline) | adult stage |

- `age_fry/age_juvenile/age_subadult` should be authored as deltas from the
  adult base; only one is non-zero at any time (or normalized crossfade).
- If blend shapes cannot produce acceptable fry proportions, a separate
  `BodyFry` mesh may be added; it must keep the same `COLOR_0` layout and
  shader. This is a fallback, not the default.
- `FinAnalMaleGonopodium` is swapped in for adult males; females/juveniles keep
  `FinAnalFemale`. Body blend `body_male` should not block the gonopodium
  geometry.
- Fin length/width/drape are **not** blend shapes; use the fin mesh variants +
  per-fin scale/drape shader parameters (see §7).

## 6. Vertex-colour masks (`COLOR_0`)

All vertex colours are masks, not albedo; the shader never multiplies albedo by
them.

- **Body:** `R` = belly/ventral weight, `G` = head/face weight, `B` = back/dorsal
  ridge weight, `A` = reserved (0.0). Used for belly shading, head-localised
  xanthophore (`head_boost`), back darkness, gravid spot placement.
- **Fins:** `R` = root→tip wave weight (0 at attachment, 1 at tip), `G` = ray
  mask (1 on fin rays/edges, 0 on webbing), `B` = tip/fan weight (for lyre
  fork/butterfly spread), `A` = reserved.
- **Eyes:** no vertex mask needed; iris/pupil is material/shader parameter.
- UVs: not required for v1 procedural pattern, but author a clean UV0 for
  future texture baking. Pattern placement uses the fish's local coordinates
  (z = head-tail axis, y = up, x = thickness), so spots can continue from body
  onto fins; `appearance_seed` drives exact blob positions.

## 7. Fin record (for authoring and runtime)

Each fin mesh must include:

- attachment pivot (node origin) and local forward/extend direction;
- vertex R root→tip weights (for swimming wave phase/amplitude);
- vertex G ray/webbing mask; B tip/fan mask;
- maximum dimensions and a `FinProfile` in the manifest:
  - `tail`: type (`round|veil|lyre|butterfly`), length, width, drape, fork depth;
  - `dorsal`: type (`short|sail|veil`), height, base length, ray count;
  - `pectoral`: type (`normal|longfin|butterfly`), length, fan width;
  - `anal`: female/male gonopodium, length; `pelvic`: length/width.
- Runtime scaling (vertex shader or Node3D scale) must keep the pivot fixed:
  - `tail_scale`, `tail_drape` from QTL `tail_drape`;
  - `dorsal_scale` from `F`/`dorsal_height`/sex/condition (sneaky low-fin can
    reduce or fold the sail);
  - `pectoral_scale` from `PcL`/`pectoral_scale`/sex/age;
  - fry/juvenile stages scale fins down and show initial pigmentation only.

## 8. Materials and shaders

### v1 materials

- `Mat_Body` / `Mat_Fin`: `molly_visual.gdshader` (spatial, unshaded base +
  lighting/clearcoat-like spec via standard fragment outputs; `cull_disabled`
  for thin fins; alpha not needed since geometry defines the fin edge in v1).
  Base look: semi-realistic, subtle sheen, no per-fish textures.
- `Mat_Eye`: dark glossy eye with separate iris/pupil regions; `molly_eye.gdshader`
  supports uniform `iris_color` and optional `pupil_scale`.
- Eye colour values: `dark` (near-black/very dark brown), `ruby` (deep red/pink
  with slight reflective highlight), `amber` (golden amber), `blue_diamond`
  (bright blue with reflective facet/gradient).
- Fin shader shares the pigment recipe with body but can use a slightly more
  translucent/lighter base and fin-ray contrast via G mask. `fin_tint` from
  recipe overrides edge/tip injection.

### Appearance recipe (CPU → shader)

`genetics_spec_v1.md` produces one JSON-like recipe per fish. Suggested fields:

```json
{
  "seed": 123456,
  "stage": "adult",
  "sex": "M",
  "pigment": {
    "melanin_on": true,
    "melanin_cover": 0.31,
    "spot_density": 0.42,
    "pattern_style": "spots",
    "piebald_cover": 0.0,
    "xantho_present": false,
    "xantho_intensity": 0.0,
    "xantho_hue": "yellow|gold|orange|red|pink",
    "silver_intensity": 0.70,
    "blue_intensity": 0.25,
    "head_boost": 1.0,
    "gravid_spot": 0.0,
    "maturity": 1.0,
    "saturation": 1.0
  },
  "fins": {
    "tail_type": "round",
    "tail_scale": 1.0,
    "tail_drape": 0.4,
    "dorsal_type": "short",
    "dorsal_scale": 0.8,
    "dorsal_sneaky": false,
    "pectoral_type": "normal",
    "pectoral_scale": 0.7,
    "gonopodium": true
  },
  "eye": { "iris": "dark" },
  "body": { "balloon": 0.8, "gravid": 0.0, "male": 0.9, "length_cm": 7.1 },
  "mosaic": []
}
```

- Pattern primitives: CPU derives up to ~24 spots/blobs, ~8 patches, and bar/
  streak parameters from the recipe + seed; implementation may pack them into a
  32×2 data texture or uniform array (document the chosen limit in the asset
  README). The shader composites layers in this order:
  1. base dermal/iridophore colour (silver/blue/white);
  2. xanthophore diffuse/patches (yellow → orange → red; head boost in G region);
  3. piebald white patches (`W`);
  4. melanin spots/bars/streaks (`D`, `Pat`) with black/brown depth;
  5. fin ray/edge/tip tint and translucency;
  6. somatic mosaic overlays (if any), then eye shader.
- `seed` affects only blob positions/shapes (and pattern phase), never coverage
  or pigment presence.
- Optional future upgrade: bake the same recipe into a 512–1024 px texture per
  fish or swap in PBR body/fin textures; node names/recipe API stay unchanged.

## 9. Runtime assembly (`MollyVisual`)

`molly_visual.gd` responsibilities (Godot):

1. Instantiate `molly_base.glb` and cache named nodes.
2. Apply stage/sex:
   - set `Body` blend shapes (`body_balloon`, `body_male`, `body_gravid`,
     `age_*`);
   - show/hide the tail/dorsal/anal/pectoral meshes from recipe/fin genotype;
   - set per-fin scale/drape/sneaky values via shader params or node scale.
3. Apply AppearanceRecipe to `Mat_Body`, each visible fin material, and eye
   materials. Cache per-fish materials if per-fish uniforms are used.
   Apply root scale from `body.length_cm / 6.0` (adult); size is independent of
   fin/body shape.
4. Run swim animation (shader time/phase; same tail-wave idea as v0.2.3 but
   with vertex-color fin weights and per-fish phase/throttle). Pectoral flutter
   uses fin G/B weights.
5. Apply mosaic overlay(s) and health/stress/diet colour modulation without
   touching genetic state.
6. Never generate pattern positions outside CPU recipe; never read round-trip
   UI state to decide phenotype.

## 10. Budgets and performance

| Item | Draft budget |
|---|---|
| Body | ≤ 6,000 triangles, ≤ 3,500 vertices |
| Each visible fin | ≤ 1,200 triangles (typical 300–800) |
| Eyes | ≤ 200 triangles total |
| Visible adult total | ≤ ~10,000 triangles |
| Hidden fin variants | not rendered; keep minimal vertices |
| Per-fish textures | none in v1 |
| Target | 30 fish at 60 FPS (minimum 30 FPS) on TECNO LJ8k, GL Compatibility; desktop comfortably 60 FPS |

Also test 1 fish zoomed in on phone for shader quality; optimization options:
hide distant/small LOD fins, cap visible pattern primitives, simplify eye shader.

## 11. Art direction and upgrade path

- v1 style: same family as current molly GLBs, semi-realistic stylized fish;
  procedural colour, subtle specular sheen, clean silhouettes. No tank props
  needed in the base asset.
- Forward-compatible realism upgrades:
  - replace mesh/topology/UV and increase triangle budget while preserving
    node names, masks and recipe fields;
  - add baked scale/ray normal/roughness textures or higher-res shader noise;
  - add optional LOD meshes and skeleton/rig in a later version, keeping
    `molly_visual.gd` as the adapter.
- Do not bake strain-specific patterns into textures; genetics must stay
  dynamic.

## 12. Reference material needed (Nano Banana prompt IDs)

Generate via [`nano_banana_prompts_v1.md`](nano_banana_prompts_v1.md); highest
priority first:

| Priority | Prompt(s) | Use |
|---|---|---|
| 1 | NB-01 normal female, NB-02 normal male | body proportions, neutral fins, eye/gonopodium placement |
| 2 | NB-03 balloon female, NB-04 balloon male | `body_balloon` shape, gravid silhouette reference |
| 3 | NB-05 age stages | `age_fry/juvenile/subadult`, pigment maturity targets |
| 4 | NB-06 sailfin study, NB-07 tail types, NB-08 pectoral longfin | modular fin silhouettes |
| 5 | NB-09 eye colours | iris colours |
| 6 | NB-10..13 colour/pattern sheets | shader palette/target validation (not textures) |

Existing 11 Gemini molly sheets remain style/proportion references. If AI
sheets disagree between views, trust the side view for silhouette and the
front/top view for thickness.

## 13. Acceptance checklist (before B2 UI work)

- [ ] `molly_base.glb` imports cleanly in Godot 4.8 Compatibility; all named
      nodes and Body blend shapes found.
- [ ] Normal body and `body_balloon` render as clearly different silhouettes;
      male/female, fry/juvenile/subadult/adult, gravid all distinguishable.
- [ ] A 7 cm+ large balloon (high `short_mod` + high `body_size` + good care)
      renders as wide/short but genuinely large at correct cm scale; a stunted
      balloon stays the same shape at a smaller scale.
- [ ] All tail/dorsal/pectoral/anal variants swap correctly; gonopodium appears
      on adult males; sneaky low-dorsal case renders visually low-fin with
      `sneaky` flag.
- [ ] Pigment recipes can render at least: silver, platinum, black, gold,
      lemonhead, sunkist, dalmatian, marble, calico, sakura, blue electric,
      albino/ruby eye, blue diamond eye, amber eye; patterns continue onto fins.
- [ ] Somatic mosaic overlay renders without changing germline data.
- [ ] `MollyVisual` runs in the test scene with 30 fish on TECNO at acceptable
      FPS (measured; target 60, floor 30) and on desktop at 60.
- [ ] No per-fish external textures in v1; all recipes deterministic from
      genome + seed + stage/sex/condition.
