# Stage 26 — Fish–hardscape collision + fish-triggered plant sway

Date: 2026-12-22. Follow-up to the aquascape presets: fish passed through
Iwagumi stones and plants ignored nearby fish.

## Rock collision

- `TSWorld.rock_colliders`: one world-space ellipsoid per rock built in
  `_build_aquascape()` from its layout position/scale (`rx=sx*0.82*s_design.x`,
  `ry=sy*0.80*s_design.y`, `rz=sz*0.82*s_design.z`; centre at the rock node
  position).
- Steering in `_update_fish`: each fish gets a repulsive gradient from every
  ellipsoid inside 1.9× radius, so it turns away before contact.
- Hard correction after movement: if a fish is inside an ellipsoid (+0.07
  clearance), it is projected back to the surface and the inward heading
  component is reflected. **Up to 3 passes** resolve overlapping adjacent
  stones; exact-centre degeneracy pops the fish out on top. Fish can still
  swim freely above a stone where the ellipsoid no longer contains them.
- Applies to every aquascape (classic rocks and the new faceted Iwagumi
  seiryu stones alike).

## Fish-triggered plant sway

`plant_sway` entries now also store kind, world root position, reaction
radius/height and gain. In `_update_plants_anim(t)`, after the ambient sine
sway, each tall clump checks nearby fish:

- if a fish is within the clump's horizontal reaction radius and within its
  height band, the clump bends away from the fish; strength is
  `(1 - dist/radius)²` and attenuates with fish height;
- rotation is added to the existing ambient sway around X/Z, so the clump
  returns naturally as the fish leaves;
- gains: normal tall plants 0.36 rad max, frogbit 0.22, montecarlo/javamoss
  carpets 0.0 (a single giant carpet mesh should not tilt as one sheet).

## Tests

New `tools/test_aquascape_interactions.gd` (8 checks):

1. Iwagumi builds 6 rock colliders, ≥20 plant clumps, 10 fish.
2. Fish placed exactly at the main stone's centre is projected out (q=1.005).
3. Deterministic 900-frame steering: no fish ends inside any stone; worst
   clearance q≥1.0 (observed 1.012–1.034 in repeated runs).
4. A reactive tall clump exists.
5. Fish inside a clump bends it 0.242 rad away; direction check (fish on +X
   bends the top toward −X).

All **12 suites green** including the new interaction suite (8/0); existing
molly/hybrid/world/lighting checks unchanged. Windows + Android exports rebuilt
and APK installed via ADB.

## Limits

- Collision volumes are conservative ellipsoids around rocks, not per-triangle
  concave colliders; small lobes/gaps can feel slightly larger than the visible
  mesh. Wood is not yet a fish collider.
- Plant sway is per-clump rigid bending (no per-leaf soft-body); carp
  carpets/moss do not react in this pass. Stems can still overlap fish visually
  because there is no plant collision/avoidance (only reaction sway).
