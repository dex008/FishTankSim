# Stage 32 — Water change, rehome/remove, visible Care XP, food nutrition, time conversions

Date: 2026-12-22. Follow-up to Stage 31 lifecycle/capacity.

## Water change

TANK SETUP has a **Water %** selector: 10 / 25 / 50 / 75% (default 25).
New **Change water** button calls `TSModel.water_change(record, percent)`:
- NH3, NO2, NO3, fertilizer, root tabs and foodClock are multiplied by
  `1 - fraction`;
- O2 moves toward 7.9 mg/L, CO2 toward 3 ppm, pH toward 7.0 and temperature
  toward 25.2°C proportionally to the changed fraction.
- +18 Care XP; message shows the new NH3/NO3.

## Rehome / remove fish

- **Rehome fish**: removes the oldest adult (or another alive fish if no adult),
  increments `rehomed`, does not count as death, relieves stocking, +10 Care XP.
- **Remove fish**: removes one alive fish, increments `removed`, no XP.
- Both update the world through `sync_individuals(true)`.
- Current UI picks automatically (oldest adult); a per-fish selection screen is
  not built yet.

## Visible gamification

- New stats-panel **CARE Lv N · XP · fish count** badge and XP progress bar
  (0–100 per level). `careXP/careLevel` persist in the tank record.
- XP: Feed +12 (only +2 if overstocked), water change +18, rehome +10,
  liquid fertilizer +8, root tabs +8. Reaching 100 levels up and the message
  announces LEVEL UP.
- New **Diet colour N% · growth N%** line under the XP bar averages live fish
  nutrition boosts so the gamified effect is visible.

## Food → colour + body size

Each food applies per-fish nutrition to every live individual:
flakes color .04/growth .02; pellets .015/.06; wafer .01/.035; bloodworms
.06/.05; earthworm .03/.08; mosquito larvae .045/.04; daphnia .055/.035;
brine shrimp .065/.03. Mixed uses .04/.045. Boosts clamp to 1.0.

- Colour boost is applied when building the hybrid appearance recipe:
  xantho + boost*.25, silver + boost*.10, saturation + boost*.30.
  `_on_feed_pressed` rebuilds fish visuals so colour change is immediate.
- Growth boost raises effective adult length by up to +12%
  (`adult_length*(1+0.12*growth_boost)`) during age growth; inherited children
  start with half of each parent’s accumulated boost.
- Feeding test/UI still spawn 10 pieces; message now includes colour %, growth
  potential % and Care XP.

## Time comparison

Time button remains 1×/8×/32× with explicit conversion:
- 1×: 1 real second = 6 simulated hours → **1 simulated day per 4 seconds**.
- 8×: 1 real second = **2 simulated days**.
- 32×: 1 real second = **8 simulated days**.
Message on cycling explains the conversion. Base simulation still advances
`0.25 days * time_scale` per one-second tick.

## Verification

- `test_lifecycle.gd` expanded to **21/0**: water change halves NH3/NO3 and
  restores O2; rehome/remove counts; Care XP level-up at 100; bloodworm gives
  colour .06/growth .05; growth boost fry grows >0.68 adult length.
- All **14 suites green**; UI tests include Add fish/time buttons, Food selector.
- Windows + Android rebuilt; APK installed via ADB.
