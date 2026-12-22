# Stage 41 — Cap simulator time speed for breeding/fasting balance

Date: 2026-12-22. User feedback: 1s=1d and 1s=8d are too fast for breeding;
fish starve before keeper can act. Maximum allowed is 1 real second = 6 sim
hours.

Final TIME_SPEEDS (simulated days per real second) / labels:
- 1m=1d: 1 real minute = 1 simulated day (default, slowest/safest)
- 1s=30m: 1/48 day/s (1 day per 48 s)
- 1s=60m: 1/24 day/s = 1 hour/s (1 day per 24 s)
- 1s=6h: 0.25 day/s (1 day per 4 s) — MAXIMUM

Removed `1s=1d` and `1s=8d`. Notes/messages updated; TIME button cycles these
four and wraps to 1m=1d. UI test updated for 4 steps and asserts
`TIME_SPEEDS.max() <= 0.25`. Satiety/starvation model unchanged; at max speed
fish still need regular feeding (unfed death ~8–9 sim days = ~36 real seconds
at max, much longer at slower ratios).
