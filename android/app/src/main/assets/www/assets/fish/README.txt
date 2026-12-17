# TankSim fish assets

## Current fish roster (v0.2.3, temporary): Balloon Mollies

All fish in TankSim now use the built **balloon molly `.glb` models** in
[`molly/`](molly/). The old procedural tetra / platy / angelfish models are no
longer loaded by the app (`src/fishfactory.js` and `assets/skins/` remain only
for the old standalone tools gallery).

There are **11 molly models**:

| id | strain / tail |
|---|---|
| `calico_round.glb` | Calico, round tail |
| `lemonhead_round.glb` | Lemonhead, round tail |
| `lemonhead_veil.glb` | Lemonhead, veil tail |
| `lemonhead_lyre.glb` | Lemonhead, lyre tail |
| `sakura_round.glb` | Sakura, round tail |
| `sakura_veil.glb` | Sakura, veil tail |
| `sakura_lyre.glb` | Sakura, lyre tail |
| `dalmatian_round.glb` | Dalmatian, round tail |
| `dalmatian_veil.glb` | Dalmatian, veil tail |
| `dalmatian_lyre.glb` | Dalmatian, lyre tail |
| `dalmatian_classic.glb` | Classic Dalmatian long-tail build from the first sheet |

Each fish is assigned variants in catalog order from `MOLLY_CATALOG` in
`src/main.js`, so a larger tank shows all 11 models. All fish use the existing
record keys only to size the roster. Mollies loosely shoal part of the time,
then individual fish take short solo roams and regroup (separation + alignment
+ cohesion with a varying shoal mood; smooth rate-limited turns and banking,
plus animated fins in the vertex shader); existing libraries and backups
restore without migration and now display mollies.

### Fin/tail animation data
Each bundled molly GLB carries a normalized UBYTE `_FIN` attribute (4 bytes per
vertex, ~0.3 MB total across the 11 models): R = tail fin (root 0 → tips 1),
G = dorsal fin, B = anal/pelvic fins, A = reserved. The weights were baked from
the original side-view cutouts and body polygons. In the vertex shader the tail
rotates around a hinge near the peduncle with lagging tips, the dorsal sail
ripples/flutters, and the anal/pelvic fins trail softly; the body wave travels
head-to-tail and the tail beat is ~1.2–1.9 Hz (faster while feeding). Motion
and fin kinematics were tuned against a Wikimedia Commons slow-motion
Poecilia velifera clip (CC BY-SA 4.0, Romik69) and free molly video references.

### Size and orientation
- Adult balloon molly length in this roster is **5–7 cm = 0.50–0.70 scene units**
  (1 unit = 1 dm), chosen per fish. Fish are centred at origin; the model's length runs on +Z.
- Models are static (no rig); TankSim bends the body with its vertex swim shader.
- The GLBs are the generated molly builds from the user-provided Gemini 6-view
  sheets. As bundled for the game, embedded 1024² textures were resized to
  512² (RGBA, alpha cutout) to keep the APK and WebView memory small. Full copies
  and `.blend` sources remain in the untracked `_molly_tmp/` working folder.
- Material: alphaMode MASK (cutoff 0.40), double-sided, roughness 0.46,
  clearcoat 0.18, planar side-projected UVs (opposite side mirrored).

### Licensing
The molly models/textures were built from Gemini-generated reference sheets
supplied by the project owner. Confirm rights/provenance before redistributing
this repository or the APK publicly.
