# Stage 43 — Fix Add fish panel Close/header pushed off-screen

Root cause: the Add fish panel's autowrap labels (age note and capacity preview)
contributed a huge minimum height (~5302px in probe) before width was assigned,
so the PanelContainer grew far beyond the viewport and its header/Close button
sat above the visible screen.

Fix:
- Give side column fixed min height 360 and explicit minimum sizes to the
  autowrap labels (age note 230×52, capacity preview 230×170).
- Wrap the type list in a fixed 430×360 Control + ScrollContainer with
  clip_contents so all 13 rows scroll instead of expanding the panel.
- After setting panel size call `reset_size()`, compute actual size and clamp
  position to >=4px from viewport edge; panel probe now reports 718×456 min463,
  centered and fully on screen.
- Close button enlarged to 70×34 and stored as `add_fish_close_btn`.
- UI test now checks panel top>=0 and bottom<=viewport, and emits the real
  Close button pressed signal to verify panel hides. All suites rerun; rebuild
  + APK install.
