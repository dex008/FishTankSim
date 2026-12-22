# Stage 42 — Sound & visible filter water flow

Date: 2026-12-22. User priority: sound first, then onboarding/missions, then
Care XP/rewards, then Fish Card. Also requested visible water flow from filter.

## Sound (implemented first)

- `scripts/sound_manager.gd` (class `TSSound`) manages:
  - looping **ambient_aquarium.wav** (soft water noise/filter hum/bubbles)
  - SFX: `ui_click`, `feed_plop`, `water_change`, `level_up`, `fry_birth`,
    `hunger_chime`
- All 7 WAV assets are procedurally generated locally (no external downloads)
  in `godot/assets/audio/`, mono 22.05 kHz.
- `_ready` creates TSSound after loading settings; ambient plays when enabled.
- Settings overlay (Graphics button) now includes **Sound & tank ambience ON/OFF**
  and Volume slider 0–100%; values saved in `user://tanksim_graphics.cfg`
  (`audio/enabled`, `audio/volume`).
- Hooks: Feed → feed_plop; water change → water_change; level-up from Care XP →
  level_up; births in `_tick_active` → fry_birth; status becomes hungry/starving
  → hunger_chime (once until it clears); main UI buttons connected recursively
  to ui_click.

## Visible filter flow

`world._make_filter(kind)` now adds a CPUParticles3D `filter-flow` per filter:
small pale-blue droplets/bubbles emitted from the outlet in the flow direction.
Per-type outlet/current:
- HOB: outlet near (-0.95,1.45,-1.30), jet toward +X/center, 54 particles.
- HOB canister: (0.92,1.44,-1.28) jet toward center, 60 particles.
- Canister: (0.84,1.46,-1.30) strongest jet, 80 particles.
- Filter box: (1.60,1.16,-1.05) gentle seep from side grille, 38 particles.
- Fish toilet: (-1.55,1.08,-1.03) weak seep, 26 particles.
`filter_flow_nodes` stores emitters; `set_filter` / `set_filter_flow(on)` only
emit for active filter and when `sim.filter` is true. Main filter toggle calls
`set_filter_flow`, sync_from_record restores it on bind/change. Flow emitters
are separate from light effects so graphics effects toggle does not hide the
filter current. (They are CPUParticles; `set_graphics_effects` currently hides
aerator/CO₂/dust only.)

## Tests

UI suite extended: sound manager active; Sound toggle disables/enables; volume
slider updates `sound.volume`; graphics tests still pass. World test checks 5
filter flow emitters exist for every tank preset. All 14 suites rerun; Windows
+ Android rebuilt and APK installed.
