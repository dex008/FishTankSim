# Stage 38 — Visible TIME ratio button

The time control was previously icon-only (clock) in the 4-column icon toolbar,
so it was hard to find on phone. It is now a visible labelled button in the
same third slot of the action toolbar: `TIME` on the first line and current
ratio on the second, e.g. `1m=1d`. `_on_time_pressed` updates both text and
tooltip when cycling 1m=1d / 1s=1h / 1s=6h / 1s=1d / 1s=8d. Other actions remain
icon-only. UI test checks the button visibly contains TIME and 1m=1d after
cycling back to default. All suites green; Windows/Android rebuilt and APK
installed via ADB.
