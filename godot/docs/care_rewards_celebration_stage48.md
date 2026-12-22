# Stage 48 — Care XP becomes visible progression: LEVEL UP overlay, titles, TANK GRADE

Date: 2026-12-22. Next priority after onboarding/missions (No. 2).

- `TSModel.care_title(level)` titles: Lv1 Novice Keeper, Lv2 Tender Keeper,
  Lv3 Aquascaper, Lv4 Breeder, Lv5 Master Aquarist, Lv6+ Legendary Keeper.
- Stats CARE badge now shows title: `CARE Lv N <Title> · XP`.
- New centered **★ CARE LEVEL UP! ★** overlay (gold border) appears whenever
  careLevel increases (detected centrally in `_update_stats_ui` by comparing
  `_last_care_level`; tank switches reset baseline so no false popup):
  - large new title
  - “Care Level N reached!”
  - reward/unlock text explaining new title
  - Continue button; auto-hides after 4.5s with serial guard
  - level_up sound plays.
- New live **TANK GRADE** line in stats panel (also in gold/green accent):
  computed from water score (NH3, NO2, O2, CO2, overstock penalty), average plant
  health, average fish health → grade A+/A/B/C/D plus numeric water/plants/fish
  scores. Updates every tick/action.
- Existing Care XP awards remain (feed, water change, rehome, fertilizer, root
  tabs, missions +15 each, completion bonus +50).

Tests: UI sets care level 3 with previous baseline 2, calls update stats, sees
overlay visible with title Aquascaper, Continue hides it; badge contains title;
TANK GRADE label contains grade. All 14 suites rerun; Windows/Android rebuilt;
APK installed.
