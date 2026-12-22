# Stage 27 — Softer, per-vertex plant sway

Date: 2026-12-22. User feedback after Stage 26: plants were still too stiff.
Stage 26 bent each whole clump as one rigid holder rotation; Stage 27 replaces
that with a real spatial vertex shader.

## Shader `godot/shaders/plant_sway.gdshader`

- Holder node only carries position/yaw (and frogbit bob). No X/Z rotation.
- `h = clamp(VERTEX.y / uHeight, 0, 1)`, `bend = pow(h, 1.8)` — root vertices
  stay fixed; mid-stem bends progressively; leaf tips travel the most.
- Ambient wave combines a primary sine + secondary harmonic + 28% cross-wave.
- `uFlutter` adds a per-vertex edge ripple out of phase with the stem so
  individual ribbon leaves flutter differently.
- Small vertical shortening `−dot(disp,disp)*bend*0.22/uHeight` keeps bent
  leaves from stretching.
- `uAmp = local_height * ambient_amp * 1.55` (more visible than the old rigid
  tilt); `uTint` preserves Stage-26 plant-health stress tinting; vertex COLOR
  drives albedo, cull disabled, roughness 0.72 as before.

## Fish gust spring

Each plant clump stores its own local-space `gust` / `gust_vel`. Nearby fish
produce an away target scaled by clump height (minimum effective height 0.35
so short broad-leaf plants still react). The spring is softer/underdamped:
**stiffness 18, damping 4.2**; max gust clamp 45% of local height. The gust is
sent to the shader as `uGust`, so the entire stem bends in a curve and springs
back with a small overshoot when the fish leaves. Normal clumps gain 0.55 rad
equivalent, frogbit 0.32; Monte Carlo/Java moss remain non-reactive mats.

## Verification

- `test_aquascape_interactions.gd` updated to **11 checks**: rock collision
  unchanged (8/0 before the added sway checks); fish inside a clump gives
  |gust| 0.149 in the away direction, holder rotation X/Z stays <0.001, spring
  overshoots/rebounds when fish leaves and settles to |gust| <0.02.
- All **12 suites green** (core/world/ui PASS; molly 789/0; hybrid 552/0;
  lighting 37/0; interaction 11/0 etc.).
- Rendered Iwagumi with GL Compatibility: plant shader compiled, no
  SHADER/SCRIPT errors, foliage looks intact.
- Windows + Android rebuilt; APK installed via ADB; Windows game relaunched.

## Limits

- Bending is analytic per-vertex height weighting (not a cloth/soft-body or
  per-ray skeleton); leaves bend together by height with only a small
  independent edge ripple. Normal vectors are not recomputed for the bent
  leaf, so lighting is approximate at extreme bends. No plant–fish collision
  (fish can still enter foliage, which is what triggers the sway).
