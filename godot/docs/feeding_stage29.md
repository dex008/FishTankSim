# Stage 29 — Varied food + real bite/chew feeding

Date: 2026-12-22. Follow-up to user feedback: fish eating still unrealistic and
food had no variety. Root finding: before Stage 29 pellets only sank and
vanished below the floor; fish approached them (`food_boost`) but never ate.

## Mixed pinch: 4 food types

`TSData.FOOD_ORDER` / `TSData.FOODS` define:

| Kind | Shape / colour | Sink behavior | Bites / eat time | Lifetime |
|---|---|---|---|---:|
| flake | thin orange-red box flake | floats/drifts on surface ~3.2 s, then sinks slowly | 1 / 0.36 s | 14 s |
| pellet | small brown sphere | sinks steadily | 2 / 0.64 s | 18 s |
| wafer | larger dark-green disc | sinks slowly, rests on substrate | 4 / 1.70 s | 28 s |
| bloodworm | red capsule morsel | slow sink with worm wiggle | 1 / 0.46 s | 14 s |

Each Feed press spawns a mixed pinch of **10**: 4 flakes, 3 pellets,
2 bloodworms, 1 wafer. Shapes/materials differ. Food never falls through the
floor: it rests at `fish_floor_y + 0.028`, with age-based expiry if uneaten.
UI message now names the mixed pinch.

## Fish feeding state

`TSWorld.Fish` now has `eating`, `eat_t`, `eat_duration`, `eat_bites`,
`eat_bites_done`, `eat_food_id`.

- A fish claims the nearest unclaimed food item. When within bite radius
  (~0.125; wafer 0.17) it enters eating state and latches onto that item.
- During eating it steers/lunges toward the pellet at low speed instead of
  orbiting; the food is hidden from other fish while claimed.
- Visible bite animation: nose dips in rapid pulses (`rotate local X`) with a
  slower chewing roll; pellet/wafer visibly shrinks after each bite.
- After the configured duration/bites the food is consumed, removed, and the
  fish returns to normal steering. Wafer takes 4 bites / ~1.7 s; pellet 2
  bites; flake/bloodworm one quick bite.
- Fish are not force-teleported to food; normal steering, rock collision and
  plant sway continue to apply.

## Verification

New `tools/test_feeding_behavior.gd` **12 checks**:
- Feed adds 10 mixed items with counts 4/3/2/1;
- fish enters eating state on a pellet, pellet visibly shrinks, pellet is
  fully consumed and eating state ends;
- wafer takes 4 bites, eating lasts ≥50 frames, fully consumed;
- flake floats for first second, eventually sinks, never passes below floor.

Existing UI check still sees 10 food items after Feed and a message beginning
`Fed!`. All **13 suites** green (new feeding 12/0, interaction 11/0, lighting
37/0, hybrid 552/0, molly 789/0 etc.).

Windows + Android rebuilt and APK installed via ADB. Remaining limits: mouth
is still a painted surface (no jaw mesh); bite is a whole-body nod/roll, not
lip opening; no species-specific diet preference or overfeeding animation.
