# TankSim v0.1 — fish assets

## Built-in fish (default)

You do **not** need to download or install anything. TankSim uses the
procedural fish factory (`src/fishfactory.js`) with **photo-projected skins**
from `assets/skins/` (built by `tools/make_skins.py` from reference photos):

- body lofted from real fish cross-sections (not a stretched sphere)
- dorsal / anal / tail / pectoral / pelvic fins with ray-striped, translucent
  membranes
- painted skin (species patterns, gill line, mouth, scale shimmer), eyes
- a spine-bend vertex shader that makes the whole body undulate — the same
  shader is also used for imported GLB models
- tuned against real reference photos in `tools/refs/` (see `CREDITS.md`)

Open `tools/fish-gallery.html` to inspect the three models large and rotating.

## Optional: drop in real .glb models

If you find (or generate) a better `.glb`, put it here with these exact names:

  angel.glb   — angelfish centerpiece
  platy.glb   — orange platy / molly
  tetra.glb   — neon / cardinal tetra

A file that exists here automatically overrides the procedural fish for that
species. Orientation and scale are tuned in `MODEL_CONF` in `src/main.js`
(`rotY` if it faces the wrong way, `size` if it is too big/small).

### Where to get them
- Sketchfab search, "Downloadable" filter, CC licence, download as **.glb**
- Meshy.ai / Tripo3D image-to-3D from a clean side-view photo (Wikimedia
  Commons is a good source)

One fish per file, under ~5 MB. Static/unrigged is fine — TankSim bends the
spine in the shader.
