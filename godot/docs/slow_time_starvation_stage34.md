# Stage 34 — Realistic time ratios + satiety/starvation

Date: 2026-12-22. User asked for longer real-time-to-sim-time ratios such as
1 real minute = 1 simulated day, because fish should not starve unrealistically
fast when the app is left running.

## Time selector (5 ratios)

`TSData.TIME_SPEEDS` now stores simulated days per real second directly:

| Button | Real time → simulated time | Days / real second |
|---|---|---:|
| **Time: 1m=1d** (default) | 1 real minute = 1 simulated day | 1/60 |
| Time: 1s=1h | 1 real second = 1 simulated hour (1 day per 24 s) | 1/24 |
| Time: 1s=6h | 1 real second = 6 simulated hours (1 day per 4 s) | 0.25 |
| Time: 1s=1d | 1 real second = 1 simulated day | 1.0 |
| Time: 1s=8d | 1 real second = 8 simulated days | 8.0 |

`_tick_active` now passes `time_scale` directly (days per second) to
`advance_life`; the old `0.25 * time_scale` multiplier is gone. Button text and
message explain the current conversion. Default is the slow 1m=1d ratio.

## Satiety / hunger / starvation

Every individual stores `satiety` 0..1 (start 1.0; children and added fish 1.0).

- Feeding adds satiety per food: wafer .85, earthworm .75, pellet .60,
  bloodworm .55, flakes/mosquito .45, daphnia/brine shrimp .40, mixed .55.
  Satiety clamps at 1.0; feeding still also adds colour/growth nutrition.
- Satiety falls 0.20 per simulated day (0.23 if overstocked).
- Below 25% satiety fish begin to starve: health drains up to 0.28/day at zero
  satiety. The penalty is integrated over the time below 25% so a large
  time-step does not over-penalize.
- An unfed fish reaches 0 satiety in ~5 days and dies around day 8–9. Feeding
  every other day keeps it alive and healthy (tested).
- Tick status overrides: `<25%` → **“STARVING — feed now!”** red;
  `<50%` → **“hungry — feed soon”** amber. Stats nutrition line now also shows
  average **satiety %**.

## Tests

`test_lifecycle.gd` now **25/0**:
- unfed lone adult dies within 10 simulated days, satiety 0;
- fed every other day for 10 days stays alive with health >.8;
- time table contains 1m=1d;
- existing growth tests feed during their 13-day growth runs so fry do not
  starve before reaching adult; growth boost, overstock death, water change,
  chooser/removal, Care XP and food nutrition checks still pass.
UI test updated for five time ratios and wraps back to 1m=1d. All suites rerun;
Windows + Android rebuilt and APK installed via ADB.
