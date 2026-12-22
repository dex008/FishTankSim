# Hybrid fin/tail pass — Stage 1 swim + Stage 2 pectoral modularization

Status: **Stage 1 swim done; Stage 2 pectoral fins done; Stage 3 tail alpha
cleanup + duplicate root-face cleanup done; Stage 4 hidden-flank scale transfer
done; Stage 5 root-seam material diagnosis done; Stage 6 per-fin-type swim flex
done; Stage 7 cut-gap fix done; Stage 8 belly/body vertical-seam alpha fix done
(2026-12-19); Stage 9 dorsal-ridge highlight feathering done; Stage 10 TripoSR
watertight safety core done; Stage 11 dorsal-ridge split-normal crease +
stronger ridge feathering done; Stage 12 close-up alpha edge smoothing +
defringe done; Stage 13 tank highlight rolloff (AgX) done; Stage 14 tuned
hybrid swim flexibility done; Stage 15 root-anchored fin phase done; Stage 16 pectoral scull phase anchored + tuned done; Stage 17 secondary fin flutter boosted done; Stage 18 per-ray membrane ripple done; Stage 19 max-amplitude fin/age stress pass done; Stage 21 lamp-profile highlight audit done**. Still open: the tail/dorsal root highlight
crescent, the visible shape gap between the hybrid body and the more organic
TripoSR mesh as a full replacement, and any extra fin sculpts / true bone
articulation.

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
  to 29k for Stage 2; after Stage-3 body-duplicate cleanup the max is
  **27,994**, back under the 28k budget (previous Stage-1 27,121).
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

## Stage 3 — fin-root duplicate cleanup + tail cutout alpha (partial)

![Tail alpha before/after](../docs/previews/molly_hybrid_tail_alpha_stage3.png)

### Kit rebuild

The kit builder copy (`_molly_tmp/hybrid/build_hybrid_kit_stage3.py`, scratch)
now removes the body-side faces that were duplicated into each fin's root
overlap skirt. The fin skirt stays, but the same band no longer exists twice
with two materials at identical depth. Body triangles: normal 19,508 /
balloon 17,936; max visible hybrid recipe **27,994** (back under the 28k budget).
Updated `molly_hybrid_base.glb` (~8.38 MB) and its meta JSON are committed.

### Root seam investigation (not fully solved)

Before/after 3/4 crops show the bright crescent at the normal tail root is
**unchanged** after removing the duplicate body faces. A second experiment
with the overlap skirt removed entirely also left the crescent unchanged.
So it is not z-fighting between duplicate draws; it is a photographic root
highlight + normal/shading transition at the base. Flattening fin-root detail
in the fragment shader was tried and reverted (no visible benefit).

The tail/dorsal root crescent therefore remains an **open seam**; the next
approach needs real normal blending / a root strip retouched in the texture,
not more duplicate-face removal.

### Cutout edge cleanup (done)

`clean_tail_alpha_stage3.py` (scratch) applies an elliptical 3×3
open/close to round 1-pixel teeth, dilates the tail mask into a 25 px ROI and
Gaussian-blurs the binary contour (sigma 1.15) for both normal and balloon
detail atlases. Interior opacity stays 1; ROI antialias goes to the alpha
channel; the rest of the atlas is untouched. Since the hybrid shader uses
alpha-scissor at 0.36, the rounded soft contour removes most visible
stair-stepping along the normal tail edge. The result is visible in the
before/after preview above. Pectoral cutouts are unchanged.

### Stage 3 verification

- `test_molly_hybrid.gd`: **552/0**, max visible triangles **27,994** (budget
  restored to 28k after the duplicate cleanup).
- `test_hybrid_swim.gd` 46/0; `test_hybrid_pectoral.gd` 39/0; `test_hybrid_tank`
  56/0; `test_lighting_equipment` 34/0; `test_core`, `test_world`, `test_ui`
  PASS; `test_molly` 789/0.
- 30-fish desktop benchmark after Stage 3: latest run **275.14 FPS** (1,377
  frames / 5.005 s, worst 12.21 ms); repeated runs varied widely (96–275 FPS)
  under current machine load, so treat this as a noisy checkpoint rather than
  a regression measurement. Earlier Stage-2 run was 359.17 FPS.
- Windows debug build rebuilt and smoke-captured with the new GLB + atlases.

### Still open after Stage 3

- Tail/dorsal bright root crescent (photographic highlight/normal seam).
- Texture synthesis / scale cloning behind the pectoral cutout (Telea blur
  currently shows when the fin lifts).
- Longfin/butterfly as independent sculpts; true bone/ray articulation;
  per-fin-type stiffness.

## Stage 4 — scale transfer behind the pectoral cutout (done)

![Pectoral hidden-flank texture: old blur vs new scale transfer](../docs/previews/molly_hybrid_pectoral_inpaint_stage4.png)
![Lifted butterfly pectoral over scale-transferred flank](../docs/previews/molly_hybrid_pectoral_lift_stage4.png)

The Stage-2 Telea fill was smooth blur, visible whenever the pectoral lifted.
`improve_pectoral_inpaint_stage4.py` (scratch) now adds a band-limited scale
transfer:

- Low frequency stays the Telea inpaint (preserves the local brightness
  gradient).
- High frequency comes from the same atlas's clean upper flank, shifted down
  112 px (normal) / 113 px (balloon); a Gaussian high-pass (sigma 6) isolates
  scale edges and grain from that donor band.
- The high-pass is added back over the pectoral mask with a feathered mask
  (sigma 2.2, strength 0.95). RGB only; the tail alpha cleaned in Stage 3 is
  preserved; pectoral cutouts are untouched.

The before/after table above shows the normal and balloon atlases: the smooth
patch becomes a scale pattern matching the donor flank's grain. The second
image shows a butterfly pectoral at rest (top) and lifted (bottom): the exposed
flank now shows scales instead of a gray blur. Limits: donor band brightness
is inherited from the upper flank, the pattern is a shifted copy rather than
generated, and the soft lower mask edge can still show on extreme lifts.

### Root-seam experiments (still not fixed)

On top of Stage 3's duplicate-removal result, three more approaches were
tested and reverted because the normal-tail bright crescent stayed visible:

1. Matte root-cap on fins: roughness 0.48→0.82, specular 0.34→0.08, metallic
   and clearcoat down in a narrow root band. No reduction.
2. Flattening `detail` over the body+fin tail-root band (z≈−0.25) toward the
   mid-grey. No reduction.
3. Multiplying albedo by 0.68 over the same body+fin band. The band dimmed but
   the bright line remained (plus visible band boundary), so reverted.

Conclusion: the crescent is not simple specular, detail contrast, or duplicate
z-fighting. It behaves like a baked root highlight/normal transition at the
peduncle. Next feasible approach would be a texture-level retouched root strip
or real split-normal blending across the root, not more shader masking.

Stage-4 verification: full regression rerun after the atlas RGB change:
`test_molly_hybrid` 552/0, `test_hybrid_swim` 46/0, `test_hybrid_pectoral`
39/0, `test_hybrid_tank` 56/0, `test_core/world/ui` PASS, `test_molly` 789/0,
`test_lighting_equipment` 34/0. Max visible triangles remain 27,994; shader
and runtime code are unchanged in Stage 4 (asset-only detail change), so the
Stage-3 benchmark is still the latest relevant performance number.

## Stage 5 — root-seam material diagnosis (seam still open)

![Root-seam material-color diagnostic — red body, green fins](../docs/previews/molly_hybrid_root_seam_material_debug_stage5.png)

A temporary debug tint (`ALBEDO` red for `uMeshMode=0`, green for fins) showed
the white crescent sits on the **body material** at the tail root (and the
same on the dorsal root on the body's back), immediately before the green fin
starts. Earlier matte/recolour tests had only changed fin materials, which
explains why they never touched it. This diagnostic was reverted.

With the body side identified, the anchored root cap was retested properly:
tail `uFinRoot.z` and a new dorsal anchor passed to the body material, with
`ROUGHNESS 0.48→0.82` and `SPECULAR 0.34→0.08` on both body and fin within the
root band.

- ROI (normal silver tail root) brightness: mean 0.605→0.603, p95 0.907→0.885,
  fraction above 0.85 0.111→0.094. The crescent remains visible in the zoom.
- A stronger cap (roughness 1.0, specular 0.0, metallic 0, clearcoat 0) did
  **not** clear it either (fraction above 0.85 = 0.113).
- All anchored-cap shader/GDScript code was reverted. The only retained change
  from this diagnostic round is the corrected `uFinRole` comment (now lists
  role 5 pectoral).

So the crescent is not ordinary roughness/specular, and previous detail/albedo
remaps also left it visible. It is most likely a baked body-root highlight
and/or a normal discontinuity at the split boundary rather than material
gloss. Fixing it needs a texture-space retouch of the body-root strip or
explicit normal blending across the body/root boundary; both remain open.
No mesh, texture, runtime behaviour or test expectation changed in Stage 5.

## Stage 6 — per-fin-type swimming flex (done)

![Per-fin-type swim flex — tail and dorsal sheets](../docs/previews/molly_hybrid_fin_flex_stage6.png)

The shared swim loop now carries a `uFinFlex` multiplier/phase-lag profile per
fin kind, set by `MollyHybridVisual` and applied only while `uSwimAmp > 0`
(static previews/recipes stay identical):

| Role | Kind → uFinFlex |
|---|---|
| tail | round 0.80 · lyre 1.04 · veil 1.20 · butterfly 1.32 |
| dorsal | short 0.74 · sail 1.12 · veil 1.30 |
| pectoral | normal 0.90 · longfin 1.06 · butterfly 1.18 |
| anal / pelvic | 0.92 / 0.84 |

Round/short fins stay stiffer and settle earlier; long veil/butterfly/sail
fins trail further and lag more at the free edge. Root attachment is still
zero-displacement (`t²`), so no extra root crack is introduced. The per-type
profiles are a breeding asset foundation: future genotype→recipe code can map
the fin loci (e.g. Pectoral `PcL` dosage, tail/dorsal alleles) into the recipe
keys `fins.pectoral = normal|longfin|butterfly`, `fins.tail = round|lyre|veil|
butterfly`, `fins.dorsal = short|sail|veil`; each will already inherit its
appropriate motion profile, not just a shape swap. The B2 phenotype compiler
itself is still future work.

New `tools/molly_hybrid_fin_flex.gd` renders the two top-down review sheets
(same balloon F silver body, four phases); new `tools/test_hybrid_fin_flex.gd`
**30 checks / 0 fails** (tail/dorsal/pectoral mappings, ordering, L/R sharing,
unknown-kind fallback, anal/pelvic flex, swim-loop preservation, kit switch).
Full regression after the change: core/world/ui PASS, `test_molly` 789/0,
`test_molly_hybrid` 552/0, `test_hybrid_tank` 56/0, `test_lighting_equipment`
34/0, `test_hybrid_swim` 46/0, `test_hybrid_pectoral` 39/0,
`test_hybrid_fin_flex` 30/0. 30-fish benchmark: **329.49 FPS**, 1,648 frames /
5.002 s, worst 4.95 ms.

### Stage-5 follow-up tests (after the user asked to try the invasive route)

After Stage 5, two further root-retouch experiments were built and reverted
because they did not remove the tail-root crescent:

- **Cross-boundary normal blending in the kit builder:** root-band loop normals
  of body + fin were spatially averaged in the original model space and
  re-exported (tail/dorsal/anal/pelvic). Hero ROI p95 moved only 0.907→0.892
  and the crescent remained (with a slightly broader bright smear around the
  dorsal root), so the Stage-4/3 kit was restored.
- **Strong albedo probe:** `ALBEDO × 0.20` over the body+fin tail-root band
  lowered ROI p95 to 0.864 but the white crescent remained visible against the
  darker band, so the shader was reverted.

Together with Stage 5, these rules out ordinary diffuse albedo, roughness,
specular, detail contrast and cross-boundary normal averaging as the sole
cause. The seam remains the one open visual limitation; Stage 6 deliberately
adds no hacks for it.

## Stage 7 — black cut-gap fix (done)

![Animated cut-gap before/after — root-locked fin variants](../docs/previews/molly_hybrid_cut_gap_fix_stage8.png)

The user-reported empty black gaps in the cut regions (vertical fin bases, the
tail/dorsal junction and other fin roots) were real. Two causes were found:

1. **Fin-variant deformation moved the root ring.** `tail_variants()` and
   `dorsal_variants()` in the kit builder scaled the *whole* part about its
   anchor. That also scaled the overlap skirt + root ring, pulling it off the
   body's fixed cut boundary for veil/butterfly/lyre tails and sail/veil
   dorsals. The fix blends the enlargement in with a smooth root weight:
   skirt/root band (`Y<=0 … 0.075` for tail, `Z<=0 … 0.060` for dorsal) stays
   locked; the full original enlargement still applies toward the free edge.
   `FinTailVeil/ Lyre/ Butterfly` and `FinDorsalSail/ Veil` are rebuilt in
   `molly_hybrid_base.glb`; tail/dorsal tips keep their original size.
2. **Stage-3 alpha cleanup erased opaque body pixels around the tail root** in
   a 25 px ROI (normal 1,492 px, balloon 2,142 px). The pre-cleanup alpha is
   restored for body/dorsal/anal/pelvic labels; the antialiased tail edge
   cleanup is kept for tail pixels + the exterior fringe.

The Stage-3 removal of body faces under fin root skirts was also reverted:
the original body underlap is back beneath every fin root (223 body faces see
full coverage). Max visible recipe triangles are **28,217**; test budget is
29k again.

Several purely UV/alpha-coverage fills were tested while tracing the cause
(general UV coverage, root-band UV fill, fin-base plane UV fill) and were not
kept: they did not close the dominant gap, because the gap was moved geometry,
not missing alpha. Their diagnostic render proved valuable: the final zoom
shows the same animated frame before (black junction hole) and after
(continuous tail/dorsal skin) the rooted-variant rebuild.

Verification: full regression after the GLB + alpha changes — core/world/ui
PASS, `test_molly` 789/0, `test_molly_hybrid` 552/0 (max 28,217),
`test_hybrid_tank` 56/0, `test_lighting_equipment` 34/0, `test_hybrid_swim`
46/0, `test_hybrid_pectoral` 39/0, `test_hybrid_fin_flex` 30/0. 30-fish
benchmark **278.13 FPS**, worst 13.67 ms. Static and 4-phase animated
close-ups (veil tail + sail dorsal + butterfly pectoral, extreme amp 1.0)
show no black cut gap at the tail/dorsal junction. The Stage-5 bright root
crescent remains separate and open.

## Stage 8 — belly/body vertical seam alpha fix (done)

![Belly vertical seam before/after — bottom view](../docs/previews/molly_hybrid_belly_vertical_cut_stage9.png)

After Stage 7 fixed the tail/dorsal junction, a second cut was still visible
as a **vertical dashed line along the belly midline** from the bottom/front
view (bright-blue background showing through). Disabling alpha scissor removed
it, confirming it was a texturing/alpha seam on the body, not a missing face.

Stage 7's tail/dorsal variant rebuild had already restored the opaque body
alpha that Stage 3 erased. The remaining dashes were body triangles along the
left/right UV seam whose UV interpolation crossed transparent atlas pixels.
`fill_body_alpha_stage8.py` (scratch) now:

- rasterises **only the body mesh's UV triangles** (`Normal_Body` /
  `Balloon_Body`) into atlas space (Godot top-down V, `1-v` from the Blender
  dump), dilates that coverage by 2 px for sub-pixel cracks;
- sets alpha=255 and inpaints RGB (Telea, radius 3) for every non-opaque
  pixel inside that body-only coverage.

This filled 11,073 px (normal) / 7,701 px (balloon) of body-seam atlas pixels.
Fin alpha, tail-edge cleanup, pectoral cutout textures, meshes, shaders and
triangle counts are unchanged. Bottom and front close-ups show the blue dashed
midline replaced by continuous belly skin; only normal photographic shading
remains along the centre line.

Full regression rerun after the atlas change: core/world/ui PASS,
`test_molly` 789/0, `test_molly_hybrid` 552/0, `test_hybrid_tank` 56/0,
`test_lighting_equipment` 34/0, `test_hybrid_swim` 46/0, `test_hybrid_pectoral`
39/0, `test_hybrid_fin_flex` 30/0. Asset-only change; no runtime/shader
changes and no new performance measurement needed (Stage-7 benchmark 278 FPS).

### Stage-8 residual: anal/pelvic root band alpha

After the body-atlas fill, a few blue punctures were still visible along the
belly line. Material isolation tests (alpha forced opaque for body only, fin
only, pectoral only, anal/pelvic only) showed the remaining dots came from the
**anal/pelvic fin materials at their root band**, not the body. The shader now
raises alpha to `1.0` in a feathered band at those two roots only:

`ALPHA = max(texel.a, 1.0 - smoothstep(0.035, 0.090, abs(v_fish_pos.y - uFinRoot.y)))`
for `uFinRole` 3 and 4.

Bottom and front bright-background close-ups now have **zero** enclosed
background-coloured pixels along the belly line (component test on both views);
the body-only atlas counts remain 11,073 px normal / 7,701 px balloon. Shader
change only; full regression rerun after it.

## Stage 9 — dorsal-midline bright highlight feathering (done)

![Dorsal ridge highlight before/after — top view](../docs/previews/molly_hybrid_dorsal_ridge_stage10.png)

The in-game screenshot showed a white line along the centre of the back on
several fish seen from above. Isolation showed:

- hiding the dorsal fin did not remove it → it is the **body** dorsal ridge;
- a fully matte material removed it on the **black** fish (specular) but not
  on silver (where bright detail/glint also contribute);
- material tint + diffuse/detail tests confirmed the additive mix.

The shader now feathers a narrow **body-only** ridge strip:

`ridge_seam = smoothstep(0.020, 0.060, p.y) * (1.0 - smoothstep(0.003, 0.016, abs(p.x)))`

Within that strip only: bright detail is capped at 0.58 (scale texture is
kept), glint is multiplied by `1 - 0.95·mask`, albedo by `mix(1, 0.80, mask)`,
roughness blends 0.48→0.86, specular 0.34→0.06, metallic is reduced 50% and
clearcoat 80%. Flanks, pigment patterns, fins and static geometry are
untouched.

Measured on the top-view silver render: centre-line / adjacent-scale mean
luminance ratio **1.109 → 0.995**; the black-fish top view no longer has the
white midline (the matte test became a dark natural ridge). Full regression
rerun after the shader change: all 10 suites green (552/0, 789/0, 46/0, 39/0,
30/0, 56/0, 34/0, core/world/ui PASS).

## Stage 10 — TripoSR watertight safety core (done)

![Stage 10 safety core comparison — without/with core](../docs/previews/molly_hybrid_triposr_core_stage10.png)

The user's Hermes agent generated `fish_cut.obj` with the TripoSR
image-to-3d skill. It is a closed, single-component manifold (16,596 vertices /
33,188 triangles, every edge shared by exactly two triangles, 0 boundary
edges) with a more organic body shape, but it has no UVs, normals, material or
modular fins and its two sides have different baked vertex colours. It is
therefore used as an **interior safety volume**, not as a replacement outer
skin.

- `godot/tools/build_hybrid_triposr_core.py` (Blender 4.5) imports the OBJ,
  maps its axes to the kit, decimates to **2,500 triangles / 1,252 vertices**
  (collapse) and fits one copy just inside each hybrid kit body.
- `godot/assets/molly/molly_hybrid_triposr_core.glb` (96,984 bytes) contains
  `Normal_Core` and `Balloon_Core`. Both are attached under the base root and
  hidden/shown with the active kit; the standalone-GLB +90° X import rotation
  is explicitly reset so the mesh-local axes match the kits.
- The core uses `uMeshMode = 2.0`, forces `ALPHA = 1.0` (no alpha cutout), uses
  neutral detail 0.50 and a desaturated/darkened core pigment (plus higher
  roughness, lower specular/metallic), so any residual transparent seam shows
  neutral recipe-coloured skin instead of the background.
- It receives the same recipe pigment uniforms and `uSwimAmp/uSwimPhase` spine
  wave as the body. It is not a fin role; fins stay modular and no new outer
  triangles are added to the visible photo skin.
- Cost: **+2,500 triangles** per active recipe; `test_molly_hybrid` max visible
  is **30,717**, budget **31,000**. The new `test_hybrid_triposr_core.gd` has
  **21 checks / 0 fails** (both kits, AABB containment, material mode, axis
  alignment, pigment and swim uniform propagation). Full regression: 11 suites
  green (core/world/ui PASS; molly 789/0; hybrid 552/0; tank 56/0; lighting
  34/0; swim 46/0; pectoral 39/0; fin-flex 30/0; TripoSR core 21/0).

This stage closes the remaining empty-space risk with a watertight TripoSR
volume while preserving the existing modular/PBR/breeding pipeline. It does
not yet replace the outer hybrid body with the TripoSR body shape; that
(retopology + UV transfer + modular re-fit) remains the next body-v2 step.

## Stage 11 — dorsal-ridge split-normal crease + stronger feathering (done)

![Stage 11 dorsal ridge before/after — dark-backed orange recipe, top view](../docs/previews/molly_hybrid_ridge_crease_stage11.png)

The Stage-9 ridge cap was still not enough at close zoom on dark-backed
xanthic fish: the user saw a 2–3 px yellow stripe down the centre of the back.
Reproduction: gold recipe with `bars` cover 0.55, xantho 0.95, hue 0.30,
seed 11, normal/round fins. A/B renders with **TripoSR core hidden** and
**all fins hidden** kept the stripe → it comes from the body, not the safety
core or fin roots.

Root cause: the baked photo ridge highlight **plus split vertex normals along
the two half-shells of the dorsal midline** create a hard lighting crease.
Shader changes:

- vertex: for body mode only, blend `NORMAL` toward `(0,1,0)` by 0.95 across
  `smoothstep(0.020,0.060,p.y) * (1-smoothstep(0.002,0.020,abs(p.x)))`;
- fragment body ridge mask widened to
  `smoothstep(0.020,0.060,p.y) * (1-smoothstep(0.003,0.018,abs(p.x)))`;
- inside it: detail cap **0.40** (was 0.58), glint ×0.05, albedo ×**0.62**
  (was 0.80); the existing roughness .48→.86 / specular .34→.06 / metallic −50%
  / clearcoat −80% PBR feathering remains.

Result on the reproduced dark-orange fish: the bright yellow stripe through the
dark bands is gone in top view; the flank scales and pattern outside the strip
are unchanged. Silver top view now shows a narrow muted ridge instead of a
bright/tan line. All 11 suites green after the shader-only change (hybrid
552/0, molly 789/0, swim 46/0, pectoral 39/0, fin-flex 30/0, core 21/0, tank
56/0, lighting 34/0, core/world/ui PASS). Preview linked above.

## Stage 12 — close-up alpha edge smoothing + defringe (done)

![Stage 12 alpha edge smoothing before/after](../docs/previews/molly_hybrid_alpha_edges_stage12.png)

Close-up silver butterfly fin/tail edges showed hard staircase pixels and a
white/cream cutout fringe. Changes:

- render mode is now `cull_disabled, depth_prepass_alpha`; `ALPHA` is written
  for the whole material (core stays `1.0`), instead of hard 0.36 alpha scissor;
- alpha is sampled from mip LOD 1 (`textureLod(uDetailTex, UV, 1.0).a`) and
  remapped with `smoothstep(0.18, 0.64, soft_alpha)`, giving a 1–2 px soft edge;
- edge defringe: where `soft_alpha` is partial, detail is pulled 65% toward
  the neutral 0.52 midtone so bright cutout RGB no longer forms a halo;
- `project.godot` MSAA stays at the original 2× (msaa_3d=1). A 4× test looked
  no better on the edge and cost performance, so it was reverted.

Close-up tail-edge pixels now blend through intermediate tones instead of
hard black/white steps; hero, multi-view and tank smoke renders show no
transparent-sorting or body visibility regressions. Full 11-suite regression
green. 30-fish benchmark: single run **126 FPS** / worst 26.8 ms with the
transparent+prepass path (noisy desktop measurement; earlier runs 181 with
4× MSAA and 214 before the alpha-edge work). Stage 13 will address remaining
root highlights and lighting.

## Stage 13 — tank highlight rolloff + root-highlight investigation (done/partial)

![Stage 13 AgX tank rolloff before/after](../docs/previews/molly_hybrid_tank_tonemap_stage13.png)

**Lighting (done).** `main.gd` tank environment now uses `TONE_MAPPER_AGX` at
exposure **1.35** instead of ACES at 1.0. Same fullSpectrum 80% frame capture
(1280×720) region around the school: mean luminance 80.2 → 79.4, mean chroma
29.5 → 29.2; pure-white pixels (all channels >250) **0.85% → 0.17%**, luminance
>245 **1.96% → 0.70%**. Highlight rolloff is softer with brightness and
saturation essentially preserved. The current tank preview
(`docs/previews/molly_hybrid_tank_windows.png`) is refreshed from the AgX
capture.

**Root-highlight investigation (still open, no shader change kept).**
Reproduced the white crescents on the silver balloon close-up with fins and
core hidden: it is present on the body underlap alone. Flat albedo (0.5) plus
fully matte body removed the tail-root sliver, so part of it is grazing
specular; a beige diffuse rim remains along the dorsal underlap.

- Anchored root matte / albedo / detail bands in the body shader left the
  visible crescent and introduced dark collars around the peduncle and a gray
  patch behind the dorsal root; all reverted.
- Fin-root matte/tone masks either covered half the dorsal fin or produced a
  dark spot mid-fin; reverted.
- Blending the dorsal-root vertex normal toward up had no visible effect on
  the crescent; reverted.

So the remaining crescent is not solvable by more shader masking without
visible artifacts; it needs a texture-space retouch of the photo atlas at the
root strip (or new geometry/UVs in Body v2). Pectoral fins were re-checked on
gold, sunkist and golden panda close-ups: the fan follows the recipe body
colour; the greenish fan seen in the user screenshot is an overlapping
neighbouring fish, so no pectoral shader change was made.

## Stage 14 — tuned hybrid swim flexibility (done)

![Stage 14 hybrid swim tuning before/after — top view, 4 phases](../docs/previews/molly_hybrid_swim_tune_stage14.png)

The scratch procedural body (v3e) is not integrated: its visual finish is still
too stylised compared with the photo hybrid. The useful lesson from the v3
experiments is that flexibility is shader-driven. Both kit bodies use the same
`molly_hybrid.gdshader` vertex wave, so the photo body was kept and its swim
wave was tuned instead of replacing it.

- Main lateral amplitude **0.043 → 0.060** (`lateral` and bend-aware `slope`
  both updated); tail fan flex **0.034 → 0.043**; dorsal **0.015 → 0.018**;
  anal **0.012 → 0.014**; pelvic **0.009 → 0.011**. Pectoral scull unchanged.
- Spine envelope widened from `1-smoothstep(-0.42,0.16,z)` to
  `1-smoothstep(-0.46,0.22,z)` so the mid/rear body joins the S-wave earlier
  while the head/eyes remain steady.
- Every fin's secondary motion is still zero at its attached root (`t²`
  weighting), so the stronger stroke does not open roots.

Verified with the same four phases and amplitude 1.0: Normal silver and
Balloon Sunkist show a visibly wider tail stroke and earlier rear-body bend;
close 3/4 phases of veil+sail+butterfly keep tail/dorsal/pectoral bases
attached. Full 11-suite regression green (hybrid 552/0, molly 789/0, swim
46/0, pectoral 39/0, fin-flex 30/0, core 21/0, tank 56/0, lighting 34/0,
core/world/ui PASS). Static recipes (`uSwimAmp=0`) remain unchanged.

## Stage 15 — root-anchored fin secondary phase (done)

![Stage 15 fin phase anchored at root before/after — four phases](../docs/previews/molly_hybrid_swim_phase_anchor_stage15.png)

Stage 14 made the body wave livelier, but every fin's secondary swing used a
fixed phase offset unrelated to the travelling wave at its root. Tail, dorsal,
anal and pelvic secondary lags now start from
`root_phase = uSwimPhase - uFinRoot.z * 6.0` (the body wave phase at the fin
anchor) and accumulate extra lag toward the free edge:

- tail `root_phase - 0.20 - t*1.80*flex`; vertical flutter `root_phase - 0.25 - t*1.25*flex`;
- dorsal `root_phase - 0.35 - t*1.10*flex`;
- anal `root_phase - 0.20 - t*0.90*flex`;
- pelvic `root_phase - 0.15 - t*0.78*flex`.

Amplitude/envelope from Stage 14 are unchanged. Root displacement is still
zero (`t²`), and the extra tip lag is larger than before, so the fin trails
the body from the same phase instead of flicking with an independent offset.
Four-phase top and close 3/4 renders show the tail/dorsal base staying seated
and smoother trailing; Normal silver and Balloon silver both verified. Full
11-suite regression green (hybrid 552/0, molly 789/0, swim 46/0, pectoral
39/0, fin-flex 30/0, core 21/0, tank 56/0, lighting 34/0, core/world/ui PASS).

## Stage 16 — pectoral scull phase anchored + tuned (done)

![Stage 16 pectoral scull phase before/after — close 3/4 Balloon silver, four phases](../docs/previews/molly_hybrid_pectoral_scull_phase_stage16.png)

Stage 15 phase-locked tail, dorsal, anal and pelvic secondary motion, but the
pectoral scull still used an independent offset and Stage-9 amplitudes. It now
uses the body phase under the shoulder `root_phase = uSwimPhase - uFinRoot.z*6`:

- `scull = sin(root_phase + side*0.55 + t*1.25*flex)`; left/right keep
  opposing phase via the side offset, but stay coherent with the body.
- Lateral lift amplitude `(0.030 + 0.010*kind)` → `(0.034 + 0.011*kind)`.
- Fore/aft trail `0.014` → `0.016` and vertical beat `0.015` → `0.016`, both
  phase-locked to `root_phase + side*0.55` with flex-scaled tip lag.
- Rest offset `0.0012` and zero root lift (`t²`) remain, so static previews
  stay in the photo pose and the fin root does not leave the flank.

Close 3/4 Balloon silver with veil+sail+butterfly, amplitude 1.0 and four
phases: pectoral fan sweeps through a wider scull arc with the body wave rather
than an unrelated beat; root stays on flank, no visible crack. Full 11-suite
regression green (hybrid 552/0, molly 789/0, swim 46/0, pectoral 39/0,
fin-flex 30/0, core 21/0, tank 56/0, lighting 34/0, core/world/ui PASS).

## Stage 17 — secondary fin flutter boosted (done)

![Stage 17 secondary fin flutter before/after — 3/4 closeup, four phases](../docs/previews/molly_hybrid_swim_secondary_stage17.png)

Animated four-phase ping-pong preview: ![Stage 17 swim loop GIF](../docs/previews/molly_hybrid_swim_loop_stage17.gif)

After Stages 14–16 the body wave and pectoral scull were lively, but dorsal,
anal, pelvic, and tail-membrane secondary motion was still small. Boosted
only the free-edge secondary terms (all still `t²`-weighted and zero at roots):

- tail fan: vertical flap `0.006 → 0.009`, added fore/aft fold
  `sin(root_phase - 0.15 - t*1.15*flex) * 0.005`;
- dorsal: lateral flag `0.018 → 0.025`, fore/aft trail `0.005 → 0.008`, added
  vertical flutter `sin(lag+0.4) * 0.004`;
- anal/gonopodium: lateral `0.014 → 0.020`, fore/aft `0.003 → 0.005`, added
  vertical flutter `−sin(lag+0.5) * 0.005`;
- pelvic pair: lateral `0.011 → 0.016`, added fore/aft
  `−cos(lag+0.25) * 0.004`.

Pectoral scull, body amplitude/envelope, and phase anchoring from Stages
14–16 are unchanged. Four-phase 3/4 closeup: dorsal fan and pelvic/anal tips
flutter more visibly while roots stay seated; no tears seen. Full 11-suite
regression green (hybrid 552/0, molly 789/0, swim 46/0, pectoral 39/0,
fin-flex 30/0, core 21/0, tank 56/0, lighting 34/0, core/world/ui PASS).

## Stage 18 — per-ray fin membrane ripple (done)

![Stage 18 per-ray membrane ripple before/after — four phases](../docs/previews/molly_hybrid_swim_ripple_stage18.png)

Animated loop: ![Stage 18 swim loop GIF](../docs/previews/molly_hybrid_swim_loop_stage18.gif)

Live tank verification capture (14 frames from the rebuilt Windows debug
window, zoomed on the school): ![Stage 18 live tank capture GIF](../docs/previews/molly_hybrid_tank_swim_live.gif)

Until now each fin moved mostly as one rigid sheet. Added a small travelling
ripple across each membrane's width (x coordinate), so rays along one fin get
slightly different phase and the free edge undulates like cloth. All terms
are gated by `uSwimAmp * t*t*flex`, hence zero at roots and static when
`uSwimAmp=0`:

- tail: fore/aft `sin(root_phase - t*1.05*flex + x*30) * 0.006`;
- dorsal: lateral `sin(lag + x*26) * 0.006`;
- anal/gonopodium: lateral `sin(lag + x*32) * 0.005`;
- pelvic pair: lateral `sin(lag - x*32) * 0.004`;
- pectoral: fore/aft `sin(root_phase + side*0.55 + t*1.60*flex + rel_y*20) * 0.004`.

Stage 14–17 bulk motion and root anchors remain. Four-phase closeup and GIF
loop show slightly wavier free edges/tips, no visible root separation or
mesh tearing. Full 11-suite regression green (hybrid 552/0, molly 789/0, swim
46/0, pectoral 39/0, fin-flex 30/0, core 21/0, tank 56/0, lighting 34/0,
core/world/ui PASS).

## Stage 19 — max-amplitude fin & age stress pass (done)

Contact sheets from the 3/4 stress renders (amp 1.033, opposite peak phases
π/2 and 3π/2):

- tail variants: [round / lyre / veil / butterfly](../docs/previews/molly_hybrid_stress_tail_stage19.png)
- dorsal variants: [short / sail / veil](../docs/previews/molly_hybrid_stress_dorsal_stage19.png)
- pectoral & worst combo: [normal / longfin / butterfly / veil+sail+butterfly](../docs/previews/molly_hybrid_stress_pectoral_stage19.png)
- age/sex: [normal male, balloon male gonopodium, subadult veil+sail, juvenile calico, silver fry, gravid balloon](../docs/previews/molly_hybrid_stress_age_sex_stage19.png)

Stage-19 scratch renderer checked 17 configurations × 2 extreme phases = 34
captures at the tank maximum `swim_amp=(0.16+0.55)*1.45≈1.033`. All tail
kinds (including lyre which the older Stage-6 sheet omitted), all dorsal and
pectoral variants, combined maximum fins, both male gonopodium kits, subadult/
juvenile/fry and gravid balloon were checked. First pass clipped lyre/sail
tips by the **camera frame**; framing was widened (ortho 1.28) and re-rendered.

Result: no new fin-root detachment, tear, or body penetration attributable to
the Stages 14–18 motion tuning was visible in the inspected 3/4 frames. Long
veil/lyre/butterfly fins bend and trail, roots remain seated; age/sex configs
remain intact. Known pre-existing visual limits remain (bright root crescent /
dorsal ridge highlight on the photo texture at extreme close-up, especially
silver). No shader/code change was needed by this stress pass; production
remains the Stage-18/19-doc hybrid. 11-suite regression was already green at
the same shader state.

## Stage 21 — five-lamp highlight audit (done)

![Stage 21 lamp-profile audit after tuning](../docs/previews/molly_hybrid_lamp_audit_stage21.png)

Captured the current production Windows build under all five tank lamp
profiles (`GODOT_DEBUG_LIGHT`): nanoClip, slimLed, fullSpectrum, pendant and
twinBar, at 1280×720 with AgX exposure 1.35. Region metrics (screen x330–1030,
y120–620; includes lamp-lit substrate/equipment as well as fish):

| Lamp | Mean lum | all channels >250 | lum >245 |
|---|---:|---:|---:|
| nanoClip | 49.5 | 0.019% | 0.035% |
| slimLed | 56.5 | 0.288% | 1.448% |
| fullSpectrum 80% | 58.0 | 0.116% | 0.475% |
| pendant | 56.4 | 0.061% | 0.145% |
| twinBar before | 64.9 | **3.685%** | **7.136%** |
| twinBar after | 62.8 | **2.461%** | **5.145%** |

Fix in `scripts/data.gd`: `twinBar.render_gain 1.36 → 1.18` and
`nanoClip.render_gain 0.58 → 0.50`. `nanoClip` was lowered so the existing
lamp-ordering test (twinBar key/glow energy > 2× nanoClip) still passes while
twinBar keeps its position as brightest lamp above pendant. nanoClip after:
mean lum 47.3, pure-white 0.015%. Other lamp profiles unchanged. Full 11-suite
regression green after the data change. Residual twinBar clipping is mostly
direct lamp/substrate highlights; it remains the hottest profile but is
visibly less blown and fish retain colour. This is a lamp-gain balance, not a
geometry/texture change; Stage 20 atlas retouch remains deferred.

## Stage 20 — atlas highlight-rim retouch experiment (rejected, scratch only)

![Stage 20 atlas retouch A/B — rejected: rim remains, dorsal scales lose contrast](../docs/previews/molly_hybrid_atlas_retouch_rejected_stage20.png)

Tried a conservative texture-space retouch on the Balloon detail atlas:
within tail-root and dorsal-root rectangles, 14,815 pixels brighter than a
15-px local median + 0.085 (and >0.55 luminance) were blended 82% toward
`median × 0.94`; alpha untouched. Atlas Normal had 7,012 selected pixels but
was not rendered because Balloon already failed the A/B.

Four-phase amp-1.0 Balloon swim closeup (top before, bottom after): the bright
tail/dorsal-root rims did not disappear, while dorsal/back scale contrast and
silver sparkle visibly dropped. The retouch thus made the photo look duller
without solving the highlight; rejected. Production atlas restored and hash
verified (`molly_hybrid_detail_balloon.png` SHA-256 starts `7B1312DC66D53352`).
No production shader/asset change. Stage 20 remains open/deferred; a future
attempt needs an accurate per-root UV mask or geometry/seam fix, not broad
highlight flattening.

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
