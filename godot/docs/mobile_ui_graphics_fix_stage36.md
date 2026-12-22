# Stage 36 — Mobile-friendly HUD, safe graphics presets, reopenable panels, action icons

Date: 2026-12-22. Fixes user feedback after Stage 35: graphics broke after
settings, collapsed panels could not be reopened, phone UI text/buttons were
too small.

## Graphics settings made safe

Root cause of messy graphics: runtime `Viewport.scaling_3d_scale` (72/88%) made
3D render blurry/broken on phone, and High forced 4× MSAA on mobile.

- `_apply_graphics_settings` now **always sets `scaling_3d_scale = 1.0`** and
  restores full-resolution 3D, even if an older bad settings file exists.
- Presets now differ by safe features only:
  - Performance: shadows OFF, light effects/particles OFF, MSAA disabled
  - Balanced: shadows ON, effects ON, MSAA 2×
  - High: shadows ON, effects ON, MSAA 4× **desktop only**; Android caps at 2×
- Selecting a preset sets effects accordingly; effects toggle still works.
- Overlay note/status updated to say 3D scale always 100%.

## Panels always reopen

- Collapse buttons enlarged from 24×20 to **44×34**, font 17, using clear
  ▾ (open) / ▸ (collapsed) glyphs.
- Toggle now forces `panel.size = ZERO; reset_size(); size = combined_minimum_size()`
  after showing/hiding the body, then calls `_layout_ui()`. Previously reset_size
  could leave the panel stuck at title-bar height, making the expand target
  unreachable on phone.
- `_layout_ui` uses max(current size, combined minimum) for stacking decision.

## Phone-friendly compact UI

- New 12 action icon assets in `godot/assets/ui/action_icons/` (40×40 RGBA):
  feed, add fish, clock, water drop, rehome arrow, remove fish, light, filter,
  air, CO₂, fertilizer, screensaver.
- Action grid changed from 2 columns of long text buttons to **4-column icon
  toolbar**; each button 56×48 (56×54 on mobile), icon-only with tooltip
  carrying state (Light ON, Time 1m=1d etc). `_update_power_buttons` and time
  handler update tooltips rather than long text.
- This shrinks the tall stats panel substantially (3 rows instead of 6).
- Android theme: `default_base_scale = 1.22`, default font 14 instead of 12;
  larger touch targets for collapse/toolbar.

## Verification

UI suite extended and green: Performance keeps scale 1.0, disables
shadows/effects; effects toggle re-enables and disables; Balanced restores
MSAA 2×; collapse/expand and drag tests still pass; fish chooser thumbnails
present. All 14 suites green. Windows/Android rebuilt; APK installed via ADB.
