# Lighting and equipment feedback pass (2026-12-18)

Triggered by the tank review: "whatever lamp type I choose no change in the lighting"
and "no change in the water parameter for equipment".

The old wiring was mostly connected, but the effects were nearly invisible:

- Lamp types only changed the key light by ~5–7% and the top glow by a similar
  amount; ambient blue light was constant and the fill light never changed.
- Filter types only used `bio`, and with no baseline fish waste (NH3 stayed at
  0.00), a filter change barely changed anything except nitrate over minutes.
- CO2 became "installed" with no effect until the separate CO₂ power button was
  pressed, and pH jumped on the switch rather than following dissolved CO2.
- Selecting an equipment type showed no explanatory message.

## Lighting: distinct lamp profiles

`TSData.LIGHTS` now has a rendering-only `render_gain` and `glow_height`, plus
stronger colour temperatures. `TSWorld.apply_lighting()` uses them for the key
directional light, top glow, fill, caustic strength and ray colour/opacity.
Plant-growth numbers (`coverage`, `factor`) are unchanged, so the existing
`TSModel.lighting_metrics` contract is intact.

At 80% dimmer (all values from the exported Windows build's runtime formulas):

| Lamp | Character | render_gain | Key light energy | Glow energy | Top glow height |
|---|---|---:|---:|---:|---:|
| Nano clip LED | cool blue, dim | 0.58 | 1.012 | 1.785 | +0.56 |
| Slim LED bar | neutral cool | 0.80 | 1.320 | 2.348 | +0.27 |
| Full-spectrum planted LED | warm/amber | 1.00 | 1.600 | 2.860 | +0.44 |
| Pendant LED | warmer, brighter | 1.16 | 1.824 | 3.270 | +0.82 |
| Twin-tube LED bar | bright cool | 1.36 | 2.104 | 3.782 | +0.34 |

Also changed:

- The key/glow colour comes from each lamp's `tint`; the old constant blue
  fill is now tinted relative to the selected lamp and scales with output.
- Light OFF drops key energy to 0.06 and glow to 0.10 (previously a visible blue
  ambient wash kept the tank looking lit).
- The main scene ambient light is dimmer and neutral (0.30 energy) instead of
  blue 0.42, so the selected lamp profile dominates.
- Caustic strength, ray colour and ray opacity scale with the lamp profile;
  dimmer changes still scale everything continuously.
- Fixture geometry was already swapped per model; it is now matched by a
  corresponding visible lighting change.

Captured from the Windows desktop build:
[`../docs/previews/lighting_lamp_compare_windows.png`](../docs/previews/lighting_lamp_compare_windows.png)
(contact sheet: Nano clip, Slim LED, Full spectrum, Pendant, Twin-tube).

## Equipment: parameters now respond meaningfully

`TSModel.tick_sim()` now includes:

- **Baseline fish waste:** `0.0005 × fish_count × (36 / water_L)` ppm NH3 per
  1 s tick (13 fish in 36 L = 0.0065 ppm/tick). Filter bio capacity now has a
  load to process instead of NH3 sitting at exactly zero.
- **Filter bio + flow:** bio still removes NH3/NO2; `flow` now contributes to
  gas exchange through `flow_factor = clamp(flow / 300, 0.70, 2.0)` (0.55 when
  the filter is switched off).
- **O2 target:** `5.55 + 2.20·air + 0.38·(flow_factor−1) − 0.35·co2On`, then
  the usual relaxation plus photosynthesis from the actual lamp intensity
  (`.045·intensity`, or −0.05 when dark). Lamp model/dimmer therefore also
  affects dissolved O2 over time.
- **pH follows dissolved CO2:** `pH_target = 7.0 − 0.024·(CO2 − 3.0)`, with a
  small −0.08 dark shift, instead of an instant jump when the CO2 button is
  toggled. Pressurised CO2 lowers pH more than DIY because it reaches a higher
  CO2 level.
- Filter OFF still adds +0.02 ppm NH3 per tick (plus the new bioload).
- Selecting a filter, CO2 system or lamp now sets a message explaining the
  expected effect (e.g. CO₂ system installed → press CO₂ power to start).
- Light DOM selection is exposed for reproducible captures through the debug
  hook `GODOT_DEBUG_LIGHT=<nanoClip|slimLed|fullSpectrum|pendant|twinBar>`.

Measured default 40 L, 30 ticks (30 s), full-spectrum @80%, aerator ON, CO₂ OFF:

| Filter | NH3 ppm | NO2 ppm | NO3 ppm | O2 mg/L |
|---|---:|---:|---:|---:|
| HOB | 0.049 | 0.005 | 4.595 | 8.016 |
| HOB canister | 0.035 | 0.000 | 4.802 | 8.166 |
| Canister | 0.026 | 0.000 | 5.000 | 8.393 |
| Filter box | 0.045 | 0.000 | 4.658 | 8.078 |
| Fish toilet | 0.049 | 0.028 | 4.505 | 7.990 |

Other measured checks (see `tools/test_lighting_equipment.gd`):

- 60 ticks, aerator OFF: HOB O2 5.819 vs canister 6.199 mg/L.
- Filter OFF for 30 ticks after the baseline: NH3 climbs above 0.5 ppm and NO2
  above 0.4 ppm.
- 160 ticks with CO₂ ON: pressurised CO2 > 25 ppm; DIY reaches > 12 ppm but
  less than pressurised; pH is lower with pressurised.
- 120 ticks, aerator ON: twin-tube O2 8.081 mg/L vs nano clip 7.886 mg/L.
- Light OFF lowers O2 and pH relative to light ON.

## Tests

- New `tools/test_lighting_equipment.gd`: **34 checks / 0 fails**.
- `test_core.gd`: PASS (O2 after one tick updated to 7.66282 because the new
  light-intensity + flow term is intentional).
- `test_ui.gd`: PASS; `test_world.gd`: PASS; `test_molly.gd`: 789/0;
  `test_molly_hybrid.gd`: 552/0; `test_hybrid_tank.gd`: 56/0.
- Windows debug build re-exported and captured for all five lamp types.

## Remaining limitations / candidate next work

- Lamp spectrum is a tint/energy approximation, not wavelength-resolved PAR or
  species-specific action spectra.
- Filter `mech` and filter `power` values are still unused; there is no water
  clarity/turbidity simulation, and pump waste heat/electricity is not modeled.
- Substrate affects root-zone plant health only (not pH/KH buffering).
- Temperature has no heater/light heat model (it relaxes to 25.2°C).
- New filter media is assumed instantly mature; no cycling/crash dynamics.
- Water changes are 1 s simulation ticks; visible equipment effects take seconds
  to tens of seconds, CO2 stabilization around 1–2 minutes. A trend readout
  (↑/↓ arrows or "last change") would make this clearer in the HUD.
- The legacy/static tank colors and overall molly coloration realism are still
  separate open items from the colour review.
