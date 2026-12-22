# Stage 37 — Fix TANK SETUP panel unable to reopen after hide

Date: 2026-12-22. Root cause found: `_build_setup_panel` set `setup_body = v`,
where `v` was the root VBox containing the header AND all fields. Collapsing set
that whole root invisible, hiding the title bar and ▸ button as well; the panel
became a blank ~16px box that could not be clicked to reopen. (Stats panel was
unaffected because its body VBox was separate from its header.)

Fix:
- `_build_setup_panel` now keeps header `shead` directly under the panel root,
  creates a separate child `body := VBoxContainer.new()`, assigns
  `setup_body = body`, and routes all fields/dimmer/Food/Water%/info label into
  `body` only.
- Collapse hides only `body`; header + 44×34 ▾/▸ button remain visible and
  clickable. `_toggle_setup_collapsed` still forces panel size recalculation.
- UI test now checks after collapse that `setup_toggle_btn.is_visible_in_tree()`
  and `setup_panel.size.y >= 34`; expands by emitting the actual header button
  `pressed` signal and verifies `setup_panel.size.y > 100`.

All suites rerun; Windows/Android rebuilt; APK installed via ADB.
