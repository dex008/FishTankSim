# TankSim v0.3 — Molly Breeding Mode (plan)

Status: **approved direction, design phase** (2026-12-17). No gameplay code has been
changed yet. The current Godot build remains the v0.2.3 full simulator.

## Decisions locked with Eddy

- **Godot-only development** from here on. The web/Three.js app is frozen as a
  reference implementation; new features are implemented in `godot/` only.
- **Base molly supports normal body and balloon/short body.** Balloon is a
  skeletal short-body mutation, not a separate asset; see
  [`genetics_spec_v1.md`](genetics_spec_v1.md).
- **Dynamic fins and colours** are driven by inheritance, not of separate GLBs
  per strain. Colour and finnage are inherited independently (all colours can
  be combined with all fin shapes).
- **Visual style:** start at the current semi-realistic procedural level, but
  build the base kit so higher-fidelity meshes/materials can replace it later
  without changing genetics, saves or UI.
- **Free breeding:** any strain in the catalog can be used to stock a new tank;
  there is no economy/lab gate in the first breeding milestone. A DNA-test toggle
  can reveal genotypes for free during this sandbox phase.
- **Dynamic molly kit:** normal + balloon body, fry/juvenile/subadult/adult,
  male/female (gonopodium, gravid spot), modular tails (round, lyre, veil,
  butterfly), dorsal (short, sail, veil), pectoral longfin/butterfly, and
  sheen/pigment shader driven by an appearance recipe derived from the genome.
- **Nano Banana / Gemini** generates reference sheets for modelling; the image
  prompts are in [`nano_banana_prompts_v1.md`](nano_banana_prompts_v1.md).
- **Mutations** follow germline/somatic biology: some are inherited, some are
  not, and adult colour can also change through normal maturation, diet,
  hormones, stress or a late-expressed allele.
- **Post-genotype potential:** phenotype is genotype + environment. Good
  nutrition/water quality lets a genetically large fish (including a balloon
  morph) reach its full show size (7 cm+); poor early care can stunt growth, and
  condition-dependent colour/fins can be suppressed or brought out. See
  [`genetics_spec_v1.md`](genetics_spec_v1.md) §4.4.

## Documents in this package

| Document | Purpose |
|---|---|
| [`genetics_spec_v1.md`](genetics_spec_v1.md) | Gene/QTL tables, phenotype formulas, growth/adult size and environment, age/sex/condition expression, inheritance, mutations, inbreeding, strain-locking rules |
| [`base_asset_spec_v1.md`](base_asset_spec_v1.md) | Required Blender/GLB base kit: body blend shapes, modular fins, eyes, masks, shader appearance recipe, budgets, Godot runtime |
| [`nano_banana_prompts_v1.md`](nano_banana_prompts_v1.md) | 13 copy-paste prompts for Gemini/Nano Banana reference sheets |
| [`strains_catalog.json`](../data/molly/strains_catalog.json) | Draft canonical strain catalog (26 colour/pattern families) with aliases, legacy asset ids and draft genotype/QTL templates |

## Core gameplay loop (v0.3)

1. Create a tank; pick a strain from the catalog and choose a starter group
   (e.g. 2–3 females + 1 male, or a sexed trio) and its fin form/body form.
2. Fish live as individuals: each has a genome, sex, age stage, phenotype,
   health, parent ids and an appearance seed.
3. Feed / water-quality / plants affect growth, colour expression, fry survival
   and fertility (reusing the existing water-chemistry and plant systems).
4. Breed selected parents; livebearer pregnancy; fry are born with a new
   genotype, stage 1 pigmentation, and age progression through fry → juvenile →
   subadult → adult.
5. Inspect phenotype and (free sandbox) genotype, line pedigree, predicted
   phenotypes/ratios, and inbreeding warnings.
6. When a line breeds true consistently, **lock the strain** and register it;
   registered strains can be selected for new tanks.
7. Rare germline/somatic mutations and adult-onset changes create surprises;
   somatic changes are visible but not inherited.

## Planned milestones (v0.3)

| Milestone | Content | Exit criteria |
|---|---|---|
| **B1 — Base molly kit** | Blender base body (normal + balloon blend shapes, age/sex/gravid shapes), modular fins, eyes, `COLOR_0` masks; Godot `MollyVisual` scene; procedural pattern shader; 3–5 test genomes | Normal + balloon, adult male/female, fry/juvenile/adult, round/lyre/veil/butterfly, sailfin, longfin pectoral, eye colours render in Godot; phone FPS stays acceptable |
| **B2 — Genetics core** | Major loci + QTL, phenotype evaluator, growth/size and care expression, deterministic appearance recipe, inheritance, mutation classes, inbreeding, unit tests | Cross ratios match spec; catalogue templates produce distinct phenotypes; high body_size + good care reaches show size (7 cm+ balloon), poor care stunts; 10-generation simulation stable |
| **B3 — Individuals & UI** | Per-fish records, inspector, pedigree, DNA/genotype view, strain picker in new-tank wizard, strain book | Old tank records migrate to synthetic individuals; new tanks can be stocked from a chosen strain |
| **B4 — Breeding loop** | Sexing, gestation, fry, growth stages and care-based growth/stunting, bioload coupling, fry survival, population control, time controls | Breeding produces viable, correctly staged fry; growth/size responds to care; backup/restore roundtrips individuals |
| **B5 — Lock strain** | Fixation metrics, test-cross, strain registration, hidden-recessive handling | A player can stabilise and register a line; catalogue/aliases still resolve |

## Data flow and compatibility

- **Genome → phenotype (CPU)**: pure functions produce trait values and an
  `AppearanceRecipe` (colours, pattern primitives, fin scales/types, eye iris,
  mosaic overlays). The recipe is deterministic from genome + `appearance_seed`
  + stage/sex/condition.
- **Appearance recipe → renderer (Godot)**: `MollyVisual` picks fin meshes,
  sets body blend shapes, toggles anal male/female mesh, and sends the recipe to
  the fish/eye shaders. No per-fish textures in v1.
- **Hybrid runtime fin coverage (2026-12-19):** the recipe keys
  `fins.tail = round|lyre|veil|butterfly`, `fins.dorsal = short|sail|veil`,
  `fins.pectoral = normal|longfin|butterfly` now all render in the hybrid
  runtime, and each fin kind has its own swim flex/lag profile (`uFinFlex`).
  The future B2 genotype→recipe compiler can therefore map Tail/Dorsal/Pectoral
  loci (including Pectoral `PcL` dosage) directly to these keys and inherit
  both the shape and appropriate motion; the compiler itself is not yet built.
- **Legacy fallback:** the 11 GLBs remain available as a fallback rendering path
  until B1–B2 are verified. Existing tank records/backups keep working; they are
  migrated to individual fish using synthetic genomes derived from the legacy
  variants.
- **Saves/backups:** tank records gain a `fish_individuals` array plus
  `breeding`/`strain_registry` data. Backed-up custom strains are stored as
  genome/recipe data, not GLB files.

## Dependencies / open tuning items

- Base mesh and shader must be authored and tested before the breeding UI is
  built; the base asset is the main schedule risk.
- Game clock speed, gestation/maturity durations, tank bioload and population
  caps are gameplay-balance values; defaults are proposed in
  [`genetics_spec_v1.md`](genetics_spec_v1.md) and can be tuned.
- Exact QTL ranges and pigment/pattern look are draft targets; they will be tuned
  after the Blender kit and shader exist. The catalog JSON marks this explicitly.
- Breeder-selected traits (`butterfly` tail, longfin/broadfin pectoral) are
  explicitly labelled as designer morphs, not established lab mutations.
- Reference images from market pages are used as visual research only; generated
  Nano Banana sheets and our own renders are used for the asset work.

## Immediate next step

1. Eddy runs the prompts in [`nano_banana_prompts_v1.md`](nano_banana_prompts_v1.md)
   and returns the generated PNG sheets (highest priority: NB-01 to NB-06).
2. Meanwhile, author the Blender blockout of the body (normal + balloon blend
   shapes), tail variants, dorsal variants and pectoral longfin/butterfly fins
   using the existing 11 molly sheets as proportion reference.
3. Bring up the Godot `MollyVisual` test scene with a few fixed genomes
   (wild-type normal, silver balloon, dalmatian veil, lyre balloon, albino).
4. Only after B1/B2 acceptance, implement the B3/B4 breeding UI and loop.
