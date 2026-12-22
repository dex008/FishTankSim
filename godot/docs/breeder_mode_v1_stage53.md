# Stage 53 — Breeder Mode v1: pair selection, forecast, log, strain collection, pedigree

Date: 2026-12-22. Next priority after onboarding/rewards/Fish Card.

## Model
- New `TSModel.set_breed_pair(record, sire_id, dam_id)` validates living adult
  M/F and health (sire >.45, dam >.55), stores `sim.breedPair = {sire, dam}`,
  and if dam is not gravid/not cooldown starts her gravid at .001 with that sire.
- `TSModel.clear_breed_pair(record)` removes pair; automatic community pairing
  resumes.
- `advance_life` changes:
  - Events now include `birth_details` [{dam,sire,litter}].
  - Birth sire now resolves from recorded `gravid_sire` first (previously hash
    random male); falls back to selected pair sire or hash only if invalid.
  - If an explicit breed pair exists, only that chosen dam/sire auto-pair;
    other females do not auto-pair while a pair is active.
  - Each litter appends to `sim.breedingLog` (day, dam/sire names+ids, litter,
    generation; capped 20).
- Save/backup persists pair/log inside sim dictionary.

## UI
- Title-bar **Breed** button opens draggable **BREEDER MODE — choose a pair**
  panel:
  - Active pair line: `Active pair: <sire> (M) × <dam> (F) · fry due ~X days`
    or `NONE — select...`.
  - Two scrollable toggle lists (MALE — sire / FEMALE — dam) with real fish
    thumbnails and each row: name, health%, satiety%, gen, GRAVID due/resting.
  - Forecast (manual-wrapped): expected litter ~N (1–7), dam status/due,
    colour/fin placeholder 50/50 between parent template labels, sex 50/50,
    balloon/fin mix, health/satiety, overstock survival warning.
  - **Pair these fish / Replace active pair**, **Clear pair**, **Close**.
  - **BREEDING LOG (latest 5)**: `Day X · dam × sire → N fry (gen G)` or no
    births yet.
  - **STRAIN COLLECTION: N / 13 discovered — names** based on templates among
    living fish.
- Fish Card now has **Pedigree** button → draggable PEDIGREE panel showing the
  fish identity, parents (name/sex/stage/gen), grandparents or “starter line”,
  and recorded siblings.
- Lifecycle message on births now names parents: `N fry born — dam × sire`.

Tests: lifecycle suite now 28/0 (explicit pair starts; advance 3.1 days gives
fry; breeding log sire_id/dam_id match selected pair). UI checks Breed panel
lists, forecast/log/strain labels, confirm saves active pair, Pedigree opens
parent tree. All 14 suites rerun; Windows/Android rebuilt; APK installed.
