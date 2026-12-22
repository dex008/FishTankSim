# Stage 24 — Plants care touch target, distinct lamp beams, open-top tank

Date: 2026-12-22 (Asia/Jakarta). Triggered by phone feedback: “needs care”
could not be tapped, every lamp appeared to cast the same downward light, and
lamps looked as if they shone through an opaque tank lid.

## 1. Plants care value is now a button

`main.gd` built the coloured value (`needs care (3)` / `growing`) as a Label
with `MOUSE_FILTER_IGNORE`; only the small left “Plants care” text was a
Button. On phone the natural touch target is the coloured value.

Fix: `val_plants` is now a flat `Button` (right aligned, pointing-hand cursor,
same flat normal/hover/pressed/focus styles), connected to `_toggle_care`.
Both left title and right status value open the care panel. Fixed the double
space in “Plants  care” → “Plants care”.

Tests added in `test_ui.gd`: value is a Button and emitting its pressed signal
opens the care panel. Android verification: tapped the coloured value at
x=330,y=350 on TECNO LJ8k; **PLANT CARE** panel opened showing Monte Carlo
59%, Rotala 65%, Egeria densa 73%, dosing buttons and Light 100%. Screenshot:
`docs/previews/molly_android_care_fix_stage24.png`.

## 2. Lamps have real beam-profile differences

Previously every fixture showed the same three god-ray cones (same radius,
height, alpha); only tint/energy changed. Added render-only beam profile data
to each `TSData.LIGHTS` entry:

| Lamp | beam_factor | bottom radius (45 cm tank) | alpha | cones | beam height factor |
|---|---:|---:|---:|---:|---:|
| nanoClip | 0.085 | ~0.255 | 0.042 | 1 centre | 0.86 |
| slimLed | 0.115 | ~0.345 | 0.058 | 3 | 0.95 |
| fullSpectrum | 0.165 | ~0.495 | 0.070 | 3 | 1.05 |
| pendant | 0.210 | ~0.630 | 0.060 | 3 | 1.22 |
| twinBar | 0.250 | ~0.750 | 0.085 | 3 | 1.12 |

`world.apply_lighting()` now updates each ray's own `CylinderMesh` bottom
radius/height, x spread, alpha (scaled by dimmer brightness), tint and
visibility (nanoClip shows only its centre cone; larger lamps show all three).
Alpha is still cool/warm tinted by lamp. `test_lighting_equipment.gd` extended
to 37 checks: widths strictly nano<slim<full<pendant<twin, beam alpha order,
and 1 vs 3 cone visibility.

Preview: `docs/previews/molly_lamp_beam_profiles_stage24.png`.

## 3. Removed the solid lid; open-top rim instead

Root cause: `_build_tank()` added one solid opaque box
`(w+0.15, 0.10, d+0.15)` covering the entire tank top at `top+0.05`. Every
fixture sits above it, so all downward rays and light appeared to pass through
an opaque lid. This was physically wrong.

Fix: replaced that slab with **four rim rails** (front/back full outer width,
side rails between them; thickness 0.12, height 0.10) leaving the centre open
like a planted open-top aquarium. Lamp fixtures now sit above an open water
surface; the floating plants at the surface are visible again. God-rays/glow
now legitimately enter through the opening. No changes to lamp fixture
meshes or light energies were needed for this fix.

Android screenshot: `docs/previews/molly_android_open_rim_stage24.png`.

## Verification

- 11 suites green: core/world/ui PASS; molly 789/0; molly_hybrid 552/0;
  hybrid_tank 56/0; lighting_equipment **37/0**; hybrid_swim 46/0;
  hybrid_pectoral 39/0; hybrid_fin_flex 30/0; hybrid_triposr_core 21/0.
- Desktop captures of all five lamp profiles rendered after the fix and
  inspected (distinct fixtures, beam widths/cone counts/alpha/tint).
- Android: rebuilt debug APK installed via `adb install -r` → Success at
  2026-12-22 09:58:28. Phone screenshot shows open-top tank with distinct
  fullSpectrum beams; tapping the coloured care value opened PLANT CARE.
- Windows debug build also re-exported after the fixes.

## Known follow-up

- Fixtures still share a similar simplified style; differences are primarily
  fixture geometry, beam width/count/height, alpha and tint, not spectral
  simulation or true light cookies. A future pass could add per-lamp gobo/IES
  or actual SpotLight distributions.
- Touch verification for this hotfix: Plants value → care panel (passed).
  Lamp dropdown popup opened; automated selection attempt did not change the
  selected model, so switching all five lamps was verified visually on desktop
  captures rather than via phone taps. Manual phone spot-check welcome.
