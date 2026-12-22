# Stage 49 — Fish Card, naming, and mood bubbles (No. 3)

Date: 2026-12-22.

## Tap fish → Fish Card
- `_unhandled_input` now distinguishes a click/tap from orbit drag:
  - mouse: press position + movement threshold 8px; on release without drag calls
    `_pick_fish_at(screen_pos)`.
  - touch: same with 10px threshold and single-touch only.
- `_pick_fish_at` projects each live fish node via `camera.unproject_position`,
  skips behind-camera fish, picks nearest within max(30px, 5.5% short viewport
  side), and opens that individual's card.
- Draggable `fish_card` PanelContainer (500×560 requested, reset/clamped inside
  viewport) with:
  - header “FISH CARD · name” drag handle + Close
  - real hybrid-molly thumbnail from fish icon set
  - LineEdit name + **Rename fish** button / Enter submits (28 chars, non-empty,
    persisted, refreshes missions and chooser)
  - info: sex/stage/template/age/length, health %, satiety %, generation,
    diet colour boost %, growth boost %, parents names, Mood / breeding text
    (STARVING / hungry / sick / GRAVID with due days+sire / crowded / content /
    growing / peckish), individual ID.
- Card refreshes live in `_tick_active`; open via `_open_fish_card(ind_id)`;
  `_close_fish_card` clears id/hides.

## Mood bubbles above fish
- Each hybrid Fish gets a `Label3D` MoodBubble child (billboard, font 40,
  pixel_size .0017, outline 10, no_depth_test, gold modulate) positioned above
  the fish. Fish struct has `mood_label`.
- World `_update_fish_mood_bubbles()` runs every .35s: maps individual id to
  record individual and shows:
  - STARVING (red) satiety < .25
  - hungry (amber) satiety < .50
  - sick (red) health < .45
  - GRAVID (pink) adult female gravid_days > 0
  - crowded (amber) overstock
  - otherwise hidden.
- Mood text also feeds Fish Card via `_mood_for_ind`.

Tests: UI opens fish card, checks profile contains Satiety and Mood / breeding,
checks fish 3D mood label exists, renames fish to “Molly Test” and verifies
individual name changed, closes card. All 14 suites rerun; Windows/Android
rebuilt; APK installed via ADB.
