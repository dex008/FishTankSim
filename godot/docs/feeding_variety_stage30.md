# Stage 30 — Eight fish-food varieties + Food selector

Date: 2026-12-22. Follow-up to Stage 29: user asked Feed to show more variety
such as bloodworm, worm, mosquito larvae, daphnia, etc.

## Catalog (8 foods)

`TSData.FOOD_ORDER` / `FOODS` now contain:

| Kind | Label | Visual / behavior |
|---|---|---|
| flake | Tropical flakes | thin orange-red flakes; float/drift then waterlog and sink |
| pellet | Sinking pellets | brown spheres; 2 bites |
| wafer | Algae wafer | larger dark-green disc; 4 bites over 1.7 s |
| bloodworm | Bloodworms | red capsule morsels; wiggle while sinking |
| earthworm | Chopped earthworm | longer thicker pink-brown pieces; 2 bites, slow sink |
| mosquito | Mosquito larvae | tiny dark slender capsules; rapid wiggle |
| daphnia | Daphnia | small amber round zooplankton; twitchy spin |
| brine_shrimp | Brine shrimp | tiny pale-orange capsule; wiggle |

## Feed selector

New **Food** OptionButton in TANK SETUP (under Dimmer):

- `Mixed variety` (default) → each Feed spawns 10 pieces containing **all 8
  foods**: 2 flakes, 2 pellets, 1 wafer, 1 bloodworm, 1 earthworm, 1 mosquito
  larva, 1 daphnia, 1 brine shrimp.
- Selecting a specific food → Feed spawns 10 pieces of that single kind
  (e.g. 10 daphnia or 10 mosquito larvae).
- UI message now names the selected food/mixed variety and keeps the `Fed!`
  prefix. Food selector is a session UI choice, not yet persisted per tank.

All kinds feed into the Stage-29 eating system (claim, lunge, bite/chew,
shrink, consume) with kind-specific bite count/time/sink speed/life.

## Verification

- `test_feeding_behavior.gd` **13/0**: mixed pinch has all 8 with exact counts;
  single-food `add_food("daphnia")` gives 10 daphnia; existing pellet/wafer
  bite/shrink/consume and flake float-then-sink checks pass.
- `test_ui.gd`: selector lists Mixed variety + 8 foods; selecting index 7
  sets daphnia; index 0 returns to mixed.
- `test_core.gd`: FOOD_ORDER/FOODS size 8.
- Full **13-suite regression** green; Windows + Android rebuilt and APK
  installed via ADB.
