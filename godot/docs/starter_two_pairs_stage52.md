# Stage 52 — Default starter tank is 2 pairs of mollies (4 adults)

Date: 2026-12-22. User request: “bawaan kasih aja 2 pasang molly”.

- `TSModel._make_starter_individuals(total)` now, for any new tank with fish
  (total > 0), creates exactly 4 adult individuals instead of up to 13 mixed
  stages:
  - Molly 01: template 0 platinum blue-eye, F, 6.4 cm
  - Molly 02: template 1 blue-electric, M, 6.0 cm (gonopodium)
  - Molly 03: template 4 gold, M, 6.0 cm (sex override → gonopodium)
  - Molly 04: template 2 sunkist, F, 6.2 cm
  - Pair A = Molly 01 + Molly 02; Pair B = Molly 04 + Molly 03.
- All are generation 0, age 30 adult, health 1.0, satiety 1.0, parents [],
  lifespan as before. Existing saved tanks are not wiped; newly created tanks
  and fresh installs get 2 pairs.
- Add fish panel still lists all 13 fish types; `STARTER_ARCHETYPES` remains
  for add-fish template metadata.
- Tests updated: core clone/default count 4, lifecycle starter 4 and fry count
  > 4, UI default tank 4, chooser 4, new nano tank 4; load expectation
  comfortable at ~2.5–4 / capacity >10. All 14 suites rerun; Windows/Android
  rebuilt; APK installed via ADB.
