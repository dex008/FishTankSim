# Stage 35 — Movable/collapsible HUD panels, fish-icon chooser, graphics settings

Date: 2026-12-22. Fixes menu overlap after many new controls, makes fish
selection visual, and adds user graphics controls.

## Floating HUD panels

- Stats panel header **“WATER & FISH ⋮⋮”** and setup panel header
  **“TANK SETUP ⋮⋮”** are drag handles (mouse + touch) with move cursor.
- Each header has a **− / +** toggle that collapses the panel into its title
  bar and expands it again. `stats_body` / `setup_body` visibility toggled;
  panel resets size.
- `_input` tracks drag globally (mouse motion with left mask / ScreenDrag) so
  the pointer can leave the header while dragging. Dragged panels set
  `stats_user_moved` / `setup_user_moved` and are not reset by `_layout_ui`.
- Default layout no longer overlaps: stats at (16,84); setup is placed below
  stats if it fits; otherwise (720p/phone) it is docked to the right at
  (286,84). User can move either anywhere or collapse.
- Fish chooser title is also a drag handle; it still has Close.

## Fish chooser thumbnails

- Generated 13 actual hybrid molly thumbnails from the runtime templates via
  SubViewport/orthographic 3/4 renderer, saved to
  `godot/assets/ui/fish_icons/fish_01.png … fish_13.png` (resized 84×56 RGBA).
- Chooser rows now show the fish image (template appearance: color, balloon/
  normal body, fins, eye) plus name/sex/stage/age/length/health/generation.
  Rows are 62 px tall. Useful for remove/rehome now and a base for breeder
  selection/lineage UI later.

## Graphics settings

New **Graphics** button in title bar opens overlay with:

- **Quality** OptionButton: Performance / Balanced / High
  - Performance: 3D scale 72%, MSAA off, shadows off
  - Balanced: 3D scale 88%, MSAA 2×, shadows on
  - High: 3D scale 100%, MSAA 4×, shadows on
- **Light effects & particles** toggle: caustics, light rays, aerator/CO₂
  bubbles, dust particles.
- Status label shows active preset/scale/MSAA/shadows/effects.
- `_apply_graphics_settings` sets Viewport `scaling_3d_scale`, `msaa_3d`, each
  world's directional light shadow and `TSWorld.set_graphics_effects`.
- Saved via ConfigFile `user://tanksim_graphics.cfg`; loaded at startup and
  reapplied when a new tank world is bound.

## Verification

UI suite extended and green: collapse/expand both panels, simulated header
drag changes stats position and sets user_moved, Graphics overlay has 3
presets, Performance lowers scale to .72 and disables shadows, effects toggle
turns off world effects, Balanced restores MSAA 2×. All 14 suites green.
Windows + Android rebuilt; APK installed via ADB.
