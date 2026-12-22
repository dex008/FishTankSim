# Stage 50 — Compact Fish Card sized to its content

- Fish card requested width reduced 500 → 360; no forced 560px height. It now
  sizes from `get_combined_minimum_size()` after layout (probe: 328×308).
- Thumbnail 130×88 → 96×64; title 17→15; info 12→11; name edit/rename/close
  buttons 34→28; hint shortened and split into two lines; spacing tightened.
- Autowrap labels caused a 1448px min-height explosion (same Godot autowrap
  min-size issue as Add fish). Info is now manually word-wrapped at 46 chars
  (`_wrap_card_text`) with autowrap OFF, so card fits exactly its content.
- UI test asserts card width ≤380 and height ≤430; all UI tests green.
- Windows/Android rebuilt; APK installed via ADB.
