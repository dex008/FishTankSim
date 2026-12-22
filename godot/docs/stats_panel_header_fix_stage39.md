# Stage 39 — Fix WATER & FISH title bar position / make stats panel properly movable & collapsible

Root cause: `_build_stats_panel` added the header `shead` and body VBox `v` as
two direct children of PanelContainer instead of wrapping them in one root VBox.
PanelContainer expects one content child, so the header appeared mid-panel
(between CARE badge and Diet/action rows) and collapse only hid the body while
the header floated in the middle.

Fix:
- stats_panel → root VBox → header `shead` (WATER & FISH ⋮⋮ + 44×34 ▾ button)
  followed by collapsible `stats_body` VBox.
- Header is now at the top; dragging it moves the whole stats panel; ▾ collapses
  only stats_body and leaves title bar/expand button visible.
- Test UI: after collapse checks header button visible & panel height >=34;
  expands by emitting actual header button pressed; verifies header global Y is
  within top 60px of the panel.
- Desktop capture confirms header at top, setup panel docked right, no overlap.

All suites rerun; Windows + Android rebuilt and APK installed via ADB.
