# Stage 31 — Individuals, Add fish capacity, overstock consequences, time/lifecycle, habitat chemistry

Date: 2026-12-22. Vertical slice of the requested breeding/time/capacity loop.

## Individuals persisted per tank

`record["individuals"]` is now the source of truth for resident fish. Each entry:
`id, template, name, sex, stage, age_days, length, adult_length, health, alive,
parents, generation, gravid_days, gravid_sire, breed_cooldown, lifespan_days`.
`fish_count(record)` counts alive individuals (legacy records without individuals
migrate by synthesizing starter individuals from the old fish counts).
World `_spawn_fish()` builds hybrid fish from each individual (stage/sex/length/
maturity override the template); `sync_individuals()` updates growth scale and
rebuilds nodes after births/deaths/stage changes.

Starter records have 13 individuals matching the prior roster (6 adults,
2 subadults, 3 juveniles, 2 fry). Templates remain the current hybrid recipes.

## Add fish + capacity warning

New **Add fish** button in the action grid. It opens a ConfirmationDialog showing:
water litres, filter bio, plant health %, current load/capacity, and the
post-add ratio. Wording:
- comfortable → normal message;
- >85% → CAUTION nearing capacity;
- >100% → WARNING overstock, ammonia climbs, water fouls, fish can die—but
  **Add fish anyway** is still allowed (user override).

`TSModel.add_fish()` adds one adult individual (random adult template/sex;
tests pass explicit template/sex).

Capacity formula (draft tuning):
`capacity = water_l * 0.32 * (0.72 + 0.58*filter.bio) * (0.86 + 0.28*avgPlantHealth)`.
Load weights: adult 1.0, subadult .76, juvenile .45, fry .18. Example
standard40 starter: load 9.2 / capacity 13.1 → adding 4 adults crosses 1.0.

## Time, growth, breeding, death

New **Time: 1×** button cycles **1× → 8× → 32×**. Base clock: 0.25 simulated
days per real second at 1× (6 h/s). `_tick_active` calls
`TSModel.advance_life(record, 0.25*time_scale)` each second and syncs world fish.

- Age/stage thresholds: fry <3 d, juvenile <7 d, subadult <12 d, adult >=12 d.
- Length interpolates by age toward `adult_length` (~0.62).
- Adults with health >0.55 and an adult male present become gravid automatically;
  gestation **3 simulated days**; litter 1–7 fry depending health/overstock.
- Newborn fry: stage fry, age 0, length .165, two parent ids, generation+1;
  template chosen 50/50 from mother/sire (vertical-slice placeholder for the
  full Mendelian/QTL genetics spec). Sex hash-derived.
- Lifespan ~80–100 simulated days; after lifespan health declines and fish die.
- Events return births/deaths/stage-ups; UI message announces births/deaths.

## Overstocking consequences

`stocking_status` ratio = load/capacity. Above 1.0:
- every chemistry tick adds extra NH3/NO3; fish status becomes
  **“overstocked — water fouling”**;
- `advance_life` drains health by `days*(0.05+0.35*over)` (juveniles/fry 1.25×);
  health reaching 0 marks the fish dead, removes it from alive count and world.
Slight overstock is a slow chronic decline; heavy overstock kills quickly.
Reducing fish/rehoming or improving filtration/plants brings load back down.

## Habitat chemistry added to tick_sim

- Substrate: natural sand neutral; white sand raises pH; black sand slightly
  acidic; **aqua soil** acidifies, leaches NH3/NO3 and raises TDS; gravel mildly
  alkaline. `TSData.SUBSTRATES` carries ph/nh3/no3/tds drafts.
- Hardscape style: **Seiryu Iwagumi raises pH/KH**; Jungle/biotope wood tannins
  lower pH and shed small ammonia/NO3; classic mixed small tannin; Dutch minimal.
  `TSData.AQUASCAPE_CHEMISTRY`.
- Plants: with light, photosynthesis consumes CO2 and NO3, produces O2 (scaled
  by light intensity × average plant health); at night respiration adds CO2;
  low plant health adds decay NH3/NO3. Existing lighting/dimmer/filter bio/flow
  and aeration continue to drive O2/CO2/pH/NOx.
- Overstock adds extra ammonia/nitrate; filter bio still removes NH3/NO2.

## Tests

New `test_lifecycle.gd` **15/0**:
13 individuals; load 9.2/cap13.1 comfortable; Seiryu pH > Jungle pH; soil
leaches more NO3 and is more acidic than white sand; adding 4 adults crosses
capacity; OVERSTOCKED status; dirty water; sustained overstock kills and reduces
alive count; automatic livebearer births (30 fry in test); newborn has two
parents; single fry grows to adult (0.62); old adult dies; individuals/births
survive normalization.

Core numeric water tests updated for new plant/habitat chemistry; hybrid roster
test passes with 8 balloon of 13 starter individuals. **All 14 suites green.**
Windows + Android rebuilt; APK installed via ADB.

## Limits / next

- Breeding genetics is still a template inheritance placeholder (50/50 parent
  template, hash sex), NOT the full loci/QTL genotype system from the spec.
- No manual pair selection / pedigree/DNA UI yet; breeding is automatic when
  conditions are met.
- No rehome/remove-fish button yet; only Add fish. Capacity tuning is draft.
- KH/TDS values exist in data but are not displayed as separate UI rows yet.
- Fast-forward advances life more than water chemistry sub-steps; water values
  are still updated once per real second tick, so long fast-forward runs are
  approximate.
