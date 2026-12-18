# Hybrid fin/tail pass — Stage 1 swim + Stage 2 pectoral modularization

Status: **Stage 1 done; Stage 2 pectoral fins done (2026-12-18)**.
Still open: seam/alpha cleanup on tail/dorsal, texture synthesis behind the
pectoral cutout, and any extra fin sculpts.

![Stage-1 swim phases](../docs/previews/molly_hybrid_swim_stage1.png)

## What changed

### One material per fin role

`MollyHybridVisual` now creates separate fin materials per role for each kit:

- `tail` → all four `FinTail*` nodes
- `dorsal` → all three `FinDorsal*` nodes
- `anal` → `FinAnalFemale` / `FinAnalMaleGonopodium`
- `pelvic` → `FinPelvic`

New shader uniforms: `uFinRole` (0 body, 1 tail, 2 dorsal, 3 anal, 4 pelvic)
and `uFinRoot` (the fin attachment point in fish-root-local space, from the
node's actual origin). `_all_mats` holds body + role materials so pigment,
mosaic, root-inverse uniforms, stress and swim parameters reach every module.
The public `set_swim_loop(phase, amp, stress)` now drives all of them.

### Body spine wave

The old single sinusoidal lateral offset (mainly near the tail) was replaced by:

- A progressive envelope: head quiet; amplitude ramps through the rear half
  and continues growing toward the tail tip.
- Traveling phase along `-Z` (tail direction), so body and all attached fins
  share the same spine field and stay continuous at every root.

### Root-anchored secondary fin motion

Every extra offset is zero at the fin's own root and grows as `t²` toward the
free edge, so no crack opens at the attachment:

| Role | Extra motion (relative to spine wave) |
|---|---|
| Tail fan | tip lateral lag/flex, plus small vertical fold |
| Dorsal | gentle lateral flag + fore/aft trail, lagging the body |
| Anal / gonopodium | short trailing lateral + fore/aft flutter |
| Pelvic | gentlest lateral sculling trail |

This is still a vertex-shader deformation (no bone rig) but now each modular
role can move independently around its actual root instead of moving rigidly
with one shared tail envelope.

### Bend-aware normals

The vertex shader derives the main wave's slope and rotates `NORMAL` around Y
by `atan(slope)` so scale lighting follows the bend instead of still lighting a
straight body. Secondary fin folds are not included in this normal
approximation yet.

### Amplitude tuning

After the first top-down review the base body wave was increased to 0.043
(root-local) per unit `uSwimAmp`; tail extra flex is 0.034, dorsal 0.015,
anal 0.012, pelvic 0.009. Static recipe previews (swim_amp = 0) remain
unchanged, so the old hero/contact sheets stay valid stills.

## Verification

- New `tools/molly_hybrid_swim.gd`: top-down 3 recipes × 6 fixed phases (one
  beat, 0°–300°). Run with OpenGL; `MOLLY_SWIM_PATH` selects the raw PNG.
  Sheet: `docs/previews/molly_hybrid_swim_stage1.png`.
  Rows: normal silver lyre+sail; balloon dalmatian veil+sail; balloon
  platinum-blue-eye butterfly+sail.
- New `tools/test_hybrid_swim.gd`: **46 checks / 0 fails** — role materials,
  `uFinRole`, root anchors, shared tail material/anchor, `set_swim_loop` reaching
  body+all roles, male gonopodium under the anal role, balloon/male anchor
  refresh, static recipe unchanged.
- Regression: `test_core`, `test_world`, `test_ui` PASS; `test_molly` 789/0;
  `test_molly_hybrid` 552/0; `test_hybrid_tank` 56/0;
  `test_lighting_equipment` 34/0.
- Desktop benchmark, 30 hybrid fish, 1280×720 uncapped: **370.09 FPS avg**,
  1,851 frames / 5.001 s, worst frame 8.67 ms (115.4 FPS). (Earlier values were
  measured under different machine load; shader is still comfortably
  real-time.)
- Windows debug build re-exported; tank capture (`tank_capture_swim_stage1`)
  rendered with no shader errors.

## Stage 2 — modular pectoral fins (done)

![Stage 2 pectoral kinds](../docs/previews/molly_hybrid_pectoral_variants.png)
![Stage 2 pectoral sculling](../docs/previews/molly_hybrid_pectoral_sculling.png)

### New assets

- `godot/assets/molly/molly_hybrid_pectoral_normal.png` and
  `_balloon.png`: RGBA neutral-detail cutouts traced from the photo atlas
  (the original fan, rays and root on transparent background).
- `molly_hybrid_detail_normal.png` and `_balloon.png` are now **inpainted
  behind the pectoral** (OpenCV Telea on the traced mask), so the painted
  fin is gone from the body atlas. Other fins use untouched atlas regions.
- Scratch generator: `_molly_tmp/hybrid/build_pectoral_assets.py` (not
  committed; asset-generation provenance remains scratch for now).

### Runtime

- New role `"pectoral"` (id 5) in `MollyHybridVisual`, with its own material
  per kit using the pectoral cutout as `uDetailTex`.
- `_build_pectoral_nodes()` extracts body-surface faces whose UVs fall in the
  cutout, splits them by left/right flank (`FinPectoralL/R`), moves them into
  two `MeshInstance3D` sheets and caches them **once per kit** across all fish.
  Body geometry stays complete; the inpainting supplies the flank detail
  underneath.
- The texture-UV row convention is now correct (v maps top-down for these
  imported atlases); the first extraction was accidentally flipped and is
  fixed in committed code.
- Recipe keys now work: `fins.pectoral = normal | longfin | butterfly` and
  `pectoral_scale`. Shape stretch is centred on the fin root: longfin ≈1.36×
  vertical / 1.46× trailing; butterfly ≈1.20× / 1.62×. Invalid values fall
  back to normal.
- Vertex shader (`uFinRole = 5`) leaves the root attached, adds a small rest
  offset to avoid z-fighting, and sculls the free edge outward with a
  side-dependent phase (`sin(phase + side×1.7 + t×1.15)`), plus a small
  lift/trail. Static recipes (`swim_amp = 0`) remain the original photo pose.
- `uFinRoot` for pectoral sculling: normal `(0, −0.037, 0.2315)`, balloon
  `(0, −0.0477, 0.2215)` in root-local coordinates (from the mapped UV root).

### Verification

- New `tools/test_hybrid_pectoral.gd`: **39 checks / 0 fails** — L/R nodes,
  role 5, cutout vs inpainted atlas binding, extracted triangle subsets,
  kinds/scale, balloon switch/anchors, fallback, cached mesh sharing, asset
  existence.
- `test_hybrid_swim.gd`: still **46/0**; `test_core`, `test_world`, `test_ui`
  PASS; `test_molly` 789/0; `test_hybrid_tank` 56/0;
  `test_lighting_equipment` 34/0.
- `test_molly_hybrid.gd`: **552/0** after raising its active-triangle budget
  from 28k to 29k; max visible is now **28,217** (previous 27,121; the two
  extracted pectoral sheets add ~1.1k visible tris).
- 30-fish benchmark after Stage 2: **359.17 FPS average**, 1,796 frames /
  5.000 s, worst frame 5.03 ms (198.8 FPS).
- New review tools: `tools/molly_hybrid_pectoral.gd` (top-down sculling sheet
  or `MOLLY_PECTORAL_VIEW=variants` 3/4 static comparison). Updated main,
  specials and hero 3/4 previews are in `docs/previews/`.

### Stage 2 limits still open

- The sheet is extracted from the painted fin's **body-surface faces**, not a
  separately sculpted fin. When sculling lifts it, the inpainted flank behind
  shows a soft Telea blur (no real scale texture synthesis yet).
- Longfin and butterfly are vertex-stretched versions of the same photo fan,
  not new sculpts with different ray counts.
- Pectoral anchors are traced constants per kit; there is no bone/ray
  articulation or collision, only shader deformation.
- Tail/dorsal root seam and ragged normal-tail cutout pixels are not touched
  in Stage 2 — the next feasibility stage.

## Stage 1 limits (historical)

- **Pectoral fins still painted on the body.** They do not yet flap or swap to
  longfin/butterfly; this is the biggest remaining modularity gap.
- Fin variants are still photo-deformation derivatives, not new sculpts.
- Tail-root bright seam and ragged cutout pixels on the normal tail still need
  the planned seam/alpha cleanup.
- Normals are approximated from the main lateral wave; secondary fin fold
  normals are not adjusted.
- Motion is still shader-driven with no actual bone chain, collision or
  per-ray stiffness; tail stiffness varies only through role amplitude, not per
  fin type. Long-fin inertia and turn bursts are future polish.
- No true blend shapes; modules swap and scale only.
