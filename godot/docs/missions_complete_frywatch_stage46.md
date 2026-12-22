# Stage 46 — Completed guide: next goals, Close guide, FRY WATCH (who will give fry)

Date: 2026-12-22.

- After all 5 FIRST AQUARIUM tasks are done, panel shows `COMPLETE!`, a
  **NEXT THINGS TO DO** section with status items:
  - Raise a fry to adult
  - Breed a second generation
  - Keep every fish above 80% health
  - Keep NH₃ and NO₂ below 0.05 ppm
  - Try another aquascape preset / new tank
- Header gains a **× Close guide** button (only visible when complete). Closing
  sets `sim.missions.guide_closed = true`, hides panel and persists per tank;
  it stays hidden when switching back to the tank. Title-bar **Missions**
  button reopens the completed guide (refresh no longer auto-hides on reopen).
- **FRY WATCH** line is always appended to the missions list:
  - Lists gravid adult females with name, due days (`gravid_days`, 3-day
    gestation) and sire name when available.
  - If no gravid female: names a healthy adult male + ready adult females that
    will pair automatically when healthy.
  - Otherwise says a healthy adult male + adult female are needed.
- Fish chooser rows also append `· GRAVID ~X.X d to fry` for gravid adult
  females, so remove/rehome/breeder selection shows who is pregnant.
- Tests: UI checks FRY WATCH contains GRAVID + gravid female name; completing
  remaining missions shows COMPLETE + Close guide + next goals; closing hides
  panel and sets guide_closed; Missions button reopens it. All 14 suites rerun;
  Windows/Android rebuilt; APK installed via ADB.
