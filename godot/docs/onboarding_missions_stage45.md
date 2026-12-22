# Stage 45 — Guided onboarding: FIRST AQUARIUM missions

Date: 2026-12-22. Next priority after sound: guided first-time experience and
missions.

- New draggable/collapsible **FIRST AQUARIUM** panel (green accent) at top-right
  by default, with a title-bar ▾ toggle. A **Missions** button in the title bar
  shows/hides the panel.
- Five guided tasks, persisted in `record["sim"]["missions"]`:
  1. Feed the fish once — completes on Feed
  2. Change some water — completes on Change water
  3. Add a new fish — completes on Add fish confirm
  4. Get plant health above 80% — auto-checks plant summary average during tick
  5. Welcome your first fry — completes when births > 0
- Panel shows ○/✓ per task, `N / 5 complete` (or COMPLETE!), subtitle explains
  tasks teach controls and give Care XP.
- Each mission completion gives **+15 Care XP** with message `Mission complete:
  ... · +15 Care XP` and sound (ui_click or level_up). Completing all 5 gives a
  one-time **+50 bonus Care XP** and `FIRST AQUARIUM COMPLETE!` message.
- Default mission flags added to `TSModel.default_sim`; old records get missing
  flags lazily. State survives saves/backups via sim dict.

Tests: UI checks mission panel exists with 5 rows, feeding sets feed flag true,
mission completion message shown. All 14 suites rerun; Windows/Android rebuilt;
APK installed via ADB.
