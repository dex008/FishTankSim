# Stage 28 — Light cones follow emitter type (LED bars diffuse, no cones)

Date: 2026-12-22. User feedback: “LED bars usually have many LEDs inside, so
the colour spreads and no clear cone is visible.” Previous Stage 24/28 draft
gave several fixtures discrete cone counts (3 or 2), which still looked like
spotlights.

## Final emitter model

| Fixture | Visible god-ray cones | Beam settings |
|---|---:|---|
| nanoClip | **1** narrow directed pencil | factor .085, alpha .042, offset 0, height .86 |
| slimLed | **0** — linear multi-LED bar, even diffuse wash | beam_count 0 |
| fullSpectrum | **0** — multi-LED bar, broad warm diffuse wash | beam_count 0 |
| pendant | **1** broad soft pendant cone | factor .270, alpha .060, offset 0, height 1.22 |
| twinBar | **0** — twin-tube linear bar, wide even cool wash | beam_count 0 |

`world.apply_lighting()` only shows rays for `beam_count == 1` (centre) / 2
(side pair) / >=3; count 0 hides all cones. Bars still keep their distinct
fixture meshes, light colour, energy, glow height, caustics and rim light;
they simply rely on broad illumination instead of a spotlight cone.

Preview: `docs/previews/molly_lamp_cone_shapes_stage28.png`.

`test_lighting_equipment.gd` updated (37 checks): cone visibility must be
nanoClip 1, pendant 1, slimLed 0, fullSpectrum 0, twinBar 0; width/alpha/tint
and fixture energy ordering checks remain.

## Verification

- Lighting suite 37/0; all five lamps captured with new settings and
  inspected (bars show even wash/no cones; nanoClip one narrow pencil;
  pendant one broad cone).
- Full 12-suite regression run after change; Windows + Android rebuilt and
  APK installed via ADB.
