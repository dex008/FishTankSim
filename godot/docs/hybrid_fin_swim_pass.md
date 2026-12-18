# Hybrid fin/tail pass — Stage 1: articulated swim

Status: **Stage 1 done (2026-12-18)**. Stage 2 (modular pectoral extraction,
tail/dorsal seam + alpha cleanup, any extra fin sculpts) is still open.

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

## Stage 1 limits / Stage 2 candidates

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
