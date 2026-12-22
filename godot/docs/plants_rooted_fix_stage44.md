# Stage 44 — Root plants into the substrate (fix floating carpet)

Date: 2026-12-22. Screenshot showed Monte Carlo carpet leaves hovering above
the contoured sand.

Root cause: each Monte Carlo cluster is one large mesh placed at a single Y =
substrate height at the cluster centre. The substrate has dunes/dips; a 2–4 m
carpet rectangle at one constant height floats over low spots and buries in
high spots.

Fix:
- `_build_aquascape` passes each monte cluster's centre x,z, holder scale and
  abs_y into its mesh options (`center_x`, `center_z`, `scale_val`, `abs_y`).
- `_mesh_montecarlo`: for each leaf, compute world-design ground height
  `height_design(center_x + bx*scale, center_z + bz*scale)` and set its local
  base Y so world root is `ground - 0.012 + random(0..0.010)` — i.e. embedded
  ~1.2 cm into the sand and following every dip/rise.
- Ground-rooted layout plants (off <= .05: vallisneria, egeria, rotala, crypts,
  ferns, etc.) are also placed 0.018 below substrate height so their bases are
  planted rather than pasted on top. Rock epiphytes (off > .05: buce/anubias/
  moss on stone) keep their explicit offset.
- Iwagumi render after fix confirms carpet now contacts sand across the whole
  area.

All suites rerun; Windows/Android rebuilt and APK installed.
