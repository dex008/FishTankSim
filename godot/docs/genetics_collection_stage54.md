# Stage 54 — Genetics v1 + Strain Collection Book + starter roster migration/reset

Date: 2026-12-22.

## Genetics v1 (two-allele inheritance)
- Each individual now has `genome: {alleles: [a, b]}` (two template alleles).
  `template` remains the expressed phenotype used by world visuals.
- Default starter pairs are heterozygous carriers:
  - Molly 01 F template0 [0,5] (platinum / sakura)
  - Molly 02 M template1 [1,4] (blue-electric / gold)
  - Molly 03 M template4 [4,3] (gold / dalmatian veil+sail)
  - Molly 04 F template2 [2,6] (sunkist / calico)
- `add_fish` creates homozygous [template,template] by default.
- Sanitize/normalize ensures old individuals without genome get
  `[template,template]`, and clamps allele values 0..12.
- Child creation in `advance_life`: picks one random allele from sire's pair and
  one from dam's pair (hash-based), expresses one of those two as `template`;
  stores both inherited alleles in child genome. Hidden/carrier alleles from
  grandparents can reappear in later broods.
- Fish Card now shows `Genome: allele A / allele B (expressed: ...)` plus
  template labels.
- Breed forecast now lists possible expressed fry types from both parents'
  allele sets (e.g. up to 4 types) and explains one allele from each parent +
  sex 50/50.

## Strain Collection Book
- Discoveries persist per tank in `sim.discovered` (template index → true).
  `TSModel.update_discoveries` is called after births/create/reset and lazily
  when opening Breeder UI.
- Breed panel `Collection book` button opens a 2-column grid of all 13 hybrid
  templates with real thumbnails: discovered entries show `DISCOVERED ✓`;
  undiscovered entries are dimmed and say `Undiscovered — breed to reveal`.
  Header summary shows `Discovered N / 13 strains`.
- Breed log strain summary uses persistent discovered set (not just living).

## Existing saved tank roster reset (user feedback: still too many initial fish)
- New tanks already start with 4 adults (2M+2F).
- `sim.rosterVersion=2` set on create/reset. On startup
  `TSModel.migrate_starter_rosters(library)` runs once: any old tank with
  rosterVersion < 2 and more than 4 fish is reset to the default 2 pairs
  (clears breedPair/breedingLog/discovered, births/deaths=0), then saves.
- My Tanks per-tank action row also gains **Reset fish** button calling
  `reset_starter_roster` (works even for already-migrated tanks).

Tests: lifecycle 30/0 (child inherits one allele from sire and one from dam;
discoveries persist), UI checks Fish Card genome, forecast Genetics text,
Collection book 13 entries/discovered summary. All 14 suites rerun; Windows/
Android rebuilt; APK installed.
