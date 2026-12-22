# Stage 51 — Android readable fonts + fix hybrid fish body holes

Date: 2026-12-22, verified from actual TECNO LJ8k screenshots (2436×1080).

## Android font too small
Root cause: Android logical viewport is full native 2436×1080; most labels use
explicit font overrides 10–12px, so theme default_font_size/base_scale did not
help.

Fix:
- `ui_scale = 1.55` on Android (1.0 desktop). New `_scale_ui_fonts(node)`
  recursively multiplies every Control's effective `font_size` once (metadata
  `_ts_font_scaled` prevents double-scaling). Called after `_setup_ui` and after
  dynamic overlays (fish chooser rows, fish card, add fish panel, graphics,
  care report rows, library).
- Mobile panel widths increased: stats/setup 258→390, missions 310→470, care
  336→450, fish chooser 580→760 / 470→600, fish card 360→480 (info 300→420,
  thumbnail 96×64→120×80), level-up overlay 430×280→580×380, graphics
  380×270→560×410, add-fish list/side 360→440, chooser row 62→76.
- `_layout_ui` computes `right_x` from actual stats width (no overlap), top_y
  136 on mobile so panels clear enlarged title/help line.
- Screenshot confirms stats/values/setup/missions text now comfortably readable.

## Fish body broken on Android
Root cause: `molly_hybrid.gdshader` used `textureLod(uDetailTex, UV, 1.0).a`
for soft alpha, but detail atlases are imported with `mipmaps/generate=false`.
LOD 1 sampling is undefined on Android GLES; many fragments got alpha 0 → fish
bodies looked shattered/holey (especially visible when zoomed).
Fix: use `texture(uDetailTex, UV).a` (base-level alpha that exists on every
renderer). Post-fix Android screenshot shows whole, clean fish bodies.

Tests: UI suite passes. Windows/Android rebuilt; APK installed on TECNO and
screenshot-verified.
