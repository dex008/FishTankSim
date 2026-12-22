# Stage 40 — Add fish panel: choose type/template and age

Date: 2026-12-22. Replaces random adult Add fish with a full selection panel.

- New draggable PanelContainer overlay `add_fish_panel` (title “ADD FISH — choose
  type & age”, Close/Cancel).
- Left scrollable list: all 13 hybrid molly templates with the real fish
  thumbnail (`assets/ui/fish_icons/fish_01..13.png`) + label; toggle buttons in
  a ButtonGroup, selected index `add_fish_template_index`.
- Right side:
  - Age HSlider 0–60 days, default 30, step 1; label shows age, stage and
    expected length cm.
  - Stage thresholds: 0–2 fry, 3–6 juvenile, 7–11 subadult, 12+ adult.
  - Capacity preview uses live stocking load/capacity + selected stage weight
    (adult 1.0, subadult .76, juvenile .45, fry .18): shows current tank L,
    filter bio, plant health, current load/capacity/status, post-add load/cap/
    ratio and warning (comfortable / CAUTION >85% / WARNING OVERSTOCK >100%).
  - Confirm button changes text to “Add fish anyway (overstock warning)” when
    over capacity; Cancel closes.
- `TSModel.stage_for_age` and `length_for_age` added; `add_fish(record,
  template_index, sex_override, age_days=30)` now creates the fish at the chosen
  age/stage/length (not always adult). Name/age/generation etc persisted.
- Confirm calls add_fish with selected template + slider age, rebuilds world
  fish, ticks, announces “Added <type> at N days (stage). Stocking ...”, saves.

Tests: UI checks panel opens with 13 icon types, capacity preview, selecting age
5 gives juvenile label + weight .45. Lifecycle suite now 26/0 (add_fish age 5
→ juvenile length ~.39). All suites rerun; Windows/Android rebuilt and APK
installed.
