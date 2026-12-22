# Stage 33 — Choose the exact fish to rehome/remove

Date: 2026-12-22. Rehome/Remove no longer auto-pick.

- New fish chooser PanelContainer overlay (`fish_chooser`) built in `_setup_ui`:
  title, instructions, scrollable list of every living individual sorted oldest
  first, Close button. Each row is a Button showing:
  `name · sex stage · age days · length cm · health % · generation`.
- **Rehome fish** / **Remove fish** now call `_open_fish_chooser(mode)`.
- Tapping a row calls `_on_fish_chosen(ind_id)`, closes chooser and invokes
  `TSModel.remove_fish(record, mode, target_id)`.
- `remove_fish(..., target_id)` searches alive individuals for exact id; legacy
  calls without target_id still auto-pick oldest adult.
- World rebuilds through `sync_individuals(true)`; rehome gives +10 XP, remove
  does not; both update Care badge and persist.
- Test: UI opens chooser listing 13 fish, choosing row removes exactly one and
  closes overlay; lifecycle suite 22/0 (target id removal check). All 14 suites
  green; Windows/Android rebuilt and APK installed.
