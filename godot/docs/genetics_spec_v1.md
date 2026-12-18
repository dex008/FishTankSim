# Molly genetics specification v1

Status: **draft for tuning** (2026-12-17). Scope: Godot v0.3 Molly Breeding mode.
This is a game model inspired by molly biology, not a laboratory-accurate
genetic map. The game will explain the simplifications in an in-game "How
genetics works" page.

## 0. Evidence and design consequences

- **Mollies are a hybrid complex** of *Poecilia sphenops*, *P. latipinna*,
  *P. velifera* (and possibly *P. petenensis/mexicana*). Colour and fin traits
  were moved between species by hybridisation and selection. See
  [TFH — Magnificent Mollies](https://www.tfhmagazine.com/articles/saltwater/magnificent-mollies-full-article)
  and [Glaser — Dalmatian, Marble and Calico mollies](https://www.aquariumglaser.de/en/18-toothcarps-killis-and-livebearers/dalmatian-marble-and-calico-mollies/).
- **Balloon/short body is a skeletal short-body mutation** (shortened spine,
  lordosis, organ crowding, health/fertility risks). Hobby accounts disagree on
  simple dominance, and breeding records show normal-looking parents can throw
  short-body/dwarf offspring, while balloon × balloon gives more balloon
  offspring. A closed-lineage study found recurrent dwarf morphotypes and
  structural anomalies, and a GWAS in sailfin mollies found multiple loci
  associated with dwarfism.
  Sources: [Molly Jaya — breeding rare balloon mollies](https://mollyjaya.id/ikan-molly-balon-langka/),
  [Zenodo — phenotypic divergence/dwarf morphotypes in a closed Poecilia sphenops lineage](https://zenodo.org/records/20327287),
  [PMC — GWAS of dwarfism in white sailfin molly](https://pmc.ncbi.nlm.nih.gov/articles/PMC6628085/).
- **Fins:** sailfin is a natural trait of sailfin species and is expressed
  mainly in adult males, with "sneaky" males sometimes not developing the tall
  dorsal. Shortfin is the other group. Lyretail is a **dominant** caudal-ray
  mutation; veiltail is a separate large/wide tail type ("guppytail" is an
  uncertain synonym). **Butterfly** and **longfin/broadfin pectoral** are not
  documented as standard single-gene molly mutations in the sources reviewed;
  they are supported as **designer/breeder-selected morphs**.
  Sources: [TFH — Magnificent Mollies](https://www.tfhmagazine.com/articles/saltwater/magnificent-mollies-full-article),
  [TFH July 2013 — Lyretail Mollies](https://www.tfhdigital.com/tfh/july_2013?linkImageSrc=undefined/pm=2&u1=texterity&pg=31#pg31#1).
- **Colour and finnage are inherited separately**, so any colour/pattern can be
  combined with any fin morph. Albino fish lack melanin but retain xanthophores
  and iridophores; true albino eyes are pink/red. See
  [TFH — Magnificent Mollies](https://www.tfhmagazine.com/articles/saltwater/magnificent-mollies-full-article).
- **Not every colour change is a mutation:** fish pigmentation is plastic
  (diet, stress, hormones, age). True albino medaka can regain black patches via
  somatic transposon excision (not inherited); fish pigmentation has epigenetic
  plasticity; thyroid hormone alters adult melanogenesis reversibly.
  Sources: [PubMed — somatic colour reversion in albino medaka](https://pubmed.ncbi.nlm.nih.gov/16704459/),
  [Wiley — epigenetic plasticity of fish pigmentation](https://onlinelibrary.wiley.com/doi/abs/10.1111/raq.70179),
  [PLOS ONE — thyroid hormones and melanogenesis](https://journals.plos.org/plosone/article?id=10.1371/journal.pone.0166152).

## 1. Genome representation

- Diploid fish; two alleles per autosomal locus, stored as `loci[locus] = [a1, a2]`.
- Sex: **XY** (male XY, female XX). v1 has no colour loci on X/Y; sex effects are
  expressed through sex-limited modifiers. Every birth has a 50/50 sex chance
  (tunable).
- QTL groups are additive diallelic loci with allele effects `0` or `1`.
  A QTL genotype stores two alleles per locus; the group score is the sum of
  all allele effects (range `0..2*n_loci`).
- Each fish also stores:
  - `appearance_seed` (uint32): determines spot/patch placement only;
  - `sex`, `stage`, `age_days`, health/condition, parent ids, generation,
    `inbreeding` coefficient, pregnancy state, mutation log.
- `appearance_seed` NEVER decides whether a trait exists. Presence/intensity
  comes from the genotype, QTL, stage/sex/condition and environment.

Loci and allele symbols are case-sensitive and used in saves, catalog JSON and
UI.

## 2. Major loci

| Locus | Alleles | Inheritance / expression | Notes |
|---|---|---|---|
| **A** — melanin synthesis | `A` (functional), `a` (no melanin) | `A` dominant; `aa` = no melanin in skin/retina | Epistatic over `D`, `Pat`, and eye pigment: no black spots; eyes ruby/red |
| **D** — melanin pattern | `D` (spotting), `d` (none) | `D` dominant with dosage (`DD > Dd`); requires `A_` | Amount of black markings is scaled by `D` dose, `spot_load`, `Pat`, and piebald cover |
| **W** — piebald / white patches | `W` (piebald), `w` (none) | `W` dominant with dosage (`WW > Ww`) | White leucophore patches that suppress pigment beneath them |
| **X** — xanthophore | `X` (yellow/orange/red enabled), `x` (none) | `X` dominant | Intensity/hue from `xantho_load` and dietary carotenoids; works with `aa` (golden albino) |
| **Eye** — iris colour modifier | `Eb` (blue diamond), `E+` (dark), `Ea` (amber) | Dominance `Eb > E+ > Ea`; `aa` epistatic → ruby/red | `A_` + `Eb` = blue diamond iris; `A_ E+E+` = dark; `A_ EaEa` = amber; `A_ E+Ea` = dark carrier |
| **Sb** — short body / balloon | `Sb` (short-body liability), `S+` (normal) | Incomplete dominance/dosage + QTL + threshold; incomplete penetrance | `Sb/Sb` strong; `Sb/S+` variable/normal-looking carrier; `S+/S+` normal unless high QTL/mutation. Not lethal in-game; health cost |
| **Tail** — caudal shape | `Tb` (butterfly), `Tl` (lyre), `Tv` (veil), `T+` (round, wild type) | Dominance hierarchy `Tb > Tl > Tv > T+`; expressivity scaled by `tail_drape` | `T+/T+` always round; heterozygotes express dominant shape; two carriers can produce 25% normal round |
| **Dorsal** — sailfin potential | `F` (sailfin), `f` (shortfin) | `F` dominant/incomplete, sex-limited and condition-dependent | `ff` shortfin always; `F_` males may show tall sail if condition permits; low-condition males can be "sneaky low-fin" |
| **Pectoral** — pectoral fin enlargement | `PcL` (longfin/fan/butterfly), `Pc+` (normal) | `PcL` incomplete dominant (dosage); sex/age/condition modified | `Pc+/Pc+` normal; longfin/butterfly is a breeder-selected morph |
| **Pat** — pattern layout | `Ps` (spots/blotches, wild-type), `Pb` (bars), `Pt` (tiger streaks; calico-tiger type) | `Pb`/`Pt` incomplete dominant over `Ps`; heterozygotes blend | Only visible when melanin pattern is expressed (`A_`, `D_`) |

### Fin defaults for the catalog

`Tail: [T+, T+]`, `Dorsal: [f, f]`, `Pectoral: [Pc+, Pc+]` unless a fin option
is chosen at tank creation. Fin loci are independent from pigment loci.

## 3. Polygenic QTL groups

Each QTL locus is diallelic with allele effects 0 or 1; the score is the sum of
both alleles across the group.

| Group | Loci | Score range | Controls |
|---|---:|---:|---|
| `short_mod` | 4 | 0–8 | short-body/balloon severity, body roundness |
| `spot_load` | 4 | 0–8 | number, size and coverage of `D` markings |
| `patch_load` | 4 | 0–8 | extent of `W` piebald/white patches |
| `xantho_load` | 4 | 0–8 | yellow → orange → red intensity/hue |
| `silver_load` | 3 | 0–6 | silver/blue iridophore sheen (platinum/blue-electric look) |
| `dorsal_height` | 3 | 0–6 | sailfin height/expression when `F` present |
| `tail_drape` | 3 | 0–6 | tail length, width, drape, spread |
| `pectoral_scale` | 3 | 0–6 | pectoral fin length/fan width |
| `body_size` | 3 | 0–6 | adult body length/growth rate |
| `head_load` | 3 | 0–6 | concentrated xanthophore/colour on head (lemonhead/red head/sakura) |

QTL are inherited like normal diallelic loci: each parent transmits one random
allele per locus. No linkage/recombination in v1.

## 4. Phenotype evaluation

All formulas below are **initial tuning targets**. Implement them as named
constants/functions, then tune after the base model and shader exist.

### 4.1 Short body / balloon

```
sb_dose    = count("Sb")                                  # 0, 1, 2
liability  = 2.5 * sb_dose + 0.5 * (short_mod - 4.0)      # draft
class      = "normal"    if liability < 1.2
             "short"     if 1.2 <= liability <= 2.8
             "balloon"   if liability > 2.8
```

- `Sb/S+` + high `short_mod` (5–7) normally renders as balloon; `Sb/Sb` is
  stronger. `S+/S+` is normal at low QTL and can only be short at very high QTL
  or with mutation; normal-looking carriers can produce `Sb/Sb` offspring.
- Displayed body morph blend (0..1) = `clamp((liability - 1.2)/1.8, 0, 1) * stage_body_scale`.
  It is deliberately reduced in fry/juvenile stages (short body becomes more
  obvious as the fish grows).
- Health/fitness cost (draft):
  `health_penalty = clamp(0.10 * (liability - 1.2), 0, 0.45)`; applies to
  fertility, fry survival and stress sensitivity. Inbreeding adds its own
  penalty. High-liability fish are not automatically dead; they are harder to
  keep/breed well. This penalty is **sublethal and does not cap adult size**;
  excellent care can produce a large, well-filled balloon fish (see §4.4).

### 4.2 Tail, dorsal, pectoral

```
tail_type = highest-priority allele present in Tail: Tb > Tl > Tv > T+
tail_type = "round" if genotype is T+/T+
tail_scale = clamp((0.85 + 0.06 * tail_drape) * stage_fin_scale * sex_fin_scale, 0.7, 1.4)
```

- The base tail mesh is selected by `tail_type`; `tail_scale` and shader
  `tail_drape`/`spread` parameters adjust length, width and fanning.
- `Tb` (butterfly) and `Tl` (lyre) are dominant phenotypes; two heterozygotes
  can still produce `T+/T+` normal round offspring.

```
F_dose        = count("F")                         # 0,1,2
sail          = (0.4 + 0.1 * dorsal_height) * (0.5 + 0.25 * F_dose) * sex_sail * condition_sail
                if F_dose > 0 else 0
```

- `sex_sail`: adult male 1.0, adult female 0.5, juvenile 0.3 (draft).
- `condition_sail`: 0.6–1.05 from health/nutrition/stress. An adult male with
  `F_` and low `sail` is labelled **sneaky low-fin**; his genotype still carries
  sailfin. `ff` is always shortfin.
- `PcL` works with the same incomplete-dominance + sex/age/condition idea for
  pectoral fans (`PcL/PcL > PcL/Pc+`); `Pc+/Pc+` is normal.

### 4.3 Pigment layers

```
melanin_on      = (A genotype is not aa)
D_dose          = count("D")
W_dose          = count("W")
maturity        = stage_pigment_maturity        # see section 5
diet_x          = 0.75..1.15                     # carotenoid-rich food
stress_colour   = 0.70..1.00                     # health/water quality

piebald_cover   = W_dose > 0 ? clamp(0.20 * W_dose + 0.60 * patch_load / 8, 0, 0.95) : 0
spot_density    = 0.15 + 0.85 * spot_load / 8
D_dose_factor   = 0 if D_dose == 0 else (0.5 if D_dose == 1 else 1.0)
melanin_cover   = melanin_on ? clamp(D_dose_factor * spot_density * (1 - 0.65 * piebald_cover), 0, 1) : 0

xantho_present  = (X genotype contains X)
xantho_intensity = xantho_present
    ? clamp((0.15 + 0.95 * xantho_load / 8) * diet_x, 0, 1.2) : 0
head_boost      = 0.75 + 0.25 * head_load / 6       # applied in head region
silver_intensity = clamp(silver_load / 6, 0, 1)
```

Approximate visual classes (final palette is in the shader spec):

| Signal | Rough classes |
|---|---|
| `melanin_cover` | `0` none; `< 0.18` sparse speckles; `0.18–0.45` dalmatian; `0.45–0.78` marble; `> 0.78` black/melanic (tune thresholds) |
| `xantho_intensity` | `0` none; `0–0.35` pale yellow; `0.35–0.6` gold; `0.6–0.85` orange-gold; `> 0.85` orange/red |
| `piebald_cover` | white patches proportional; combined with `X` and `D` gives calico/creamsicle/golden panda patterns |
| `silver_intensity` | low = matte/grey; high = silver/platinum; high silver + low xantho + low melanin maps to blue-silver "Blue Electric" type in the renderer |
| `aa` | no melanin (no black/dalmatian); xanthophore/iridophore colours remain; eye ruby/red |

- `Pat` controls **layout**, not pigment amount:
  - `Ps` = rounded spots/blotches;
  - `Pb` = bold vertical bars (zebra-type);
  - `Pt` = tiger streaks (calico-tiger type);
  - `Pb`/`Pt` above `Ps`; heterozygotes blend layouts.
- **Leopard correction (2026-12-18):** real leopard mollies are golden-orange
  fish with **irregular solid black blotches/spots**, not fine ringed rosettes
  and not a separate leopard-streak locus. Model "Leopard" as a
  `D`-melanin/`spot_load` pattern on a xanthophore (gold/orange) base with
  `Pat: Ps/Ps`; do not use `Pt` for it. Sources:
  [Garnelio — Leopard molly](https://www.garnelio.de/en/molly-leopard-poecilia-sphenops),
  [Leopard Aquatic — mollies](https://www.leopardaquatic.com/molly/1/).
- **Zebra correction (2026-12-18):** real zebra mollies show **bold, irregular
  black vertical bars/bands** on a white-silver base, not thin evenly spaced
  guppy stripes. Model it with `Pb/Pb` + `D` melanin + high `silver_load` and no
  xanthophore; bars are allowed to break or merge. Sources:
  [Molly Jaya — Molly Balon Zebra](https://mollyjaya.id/product/molly-balon-zebra-lyretail-ekor-cawang/),
  [Superkoin — Molly Zebra Balon](https://blog.superkoinusantara.com/jual-ikan-molly-zebra-balon/).
- `appearance_seed` generates the exact blob positions/sizes/shapes from these
  statistics; changing the seed changes placement, not presence.
- Saturation and visibility are multiplied by `maturity`, `stress_colour` and
  stage/sex factors. `head_boost` applies to the head/face mask (weight G in
  body COLOR_0 or an object-space head region).
- Eye colour:
  - `aa` → ruby/red (no iris melanin);
  - otherwise `Eb` present → blue diamond;
  - otherwise `Ea/Ea` → amber; `E+/Ea` → dark (carrier);
  - otherwise dark.
- Special catalogue targets (`Sakura`, `Lemon Head`, `Sunkist`, `Red Head`,
  `Blue Electric`, `Ninja`, etc.) are produced from combinations above plus
  QTL ranges — see `strains_catalog.json`. Tuning these is expected.

### 4.4 Growth, adult size and environmental expression

**Size is separate from shape.** `Sb` + `short_mod` decide how short/round the
body is; the `body_size` QTL and the environment decide how large the fish
actually grows. A show-quality balloon molly is therefore short and deep but can
still be long overall: high `short_mod` with high `body_size` and good care can
reach 7 cm standard length or slightly more.

Draft growth model (tune after implementation):

```
base_SL_cm      = 6.0 for a female, 5.4 for a male (with body_size = 0)
size_factor     = 0.85 + 0.08 * body_size          # score 0..6 -> 0.85..1.33
max_SL_cm       = base_SL_cm * size_factor
care_growth     = 0.75 .. 1.00                     # from daily care index below
realized_SL_cm  = max_SL_cm * care_growth
```

- `care_index` is a 0..1 weighted blend of daily tank observations: nutrition /
  food quality 0.30, water quality and oxygen 0.25, temperature fit 0.15,
  space / stocking density 0.15, health and stress 0.15 (draft weights).
- Growth is fastest in fry/juvenile stages. Sustained low care during the growth
  window causes **stunting**: a persistent penalty up to ~20% on `max_SL_cm`.
  Improved care can recover part of the lost growth before adulthood, but a
  prolonged bad start is not fully reversible. Once adult, length is fixed.
- High `body_size` (5–6) + `care_growth` ≥ 0.9 gives the large show-size fish;
  low `body_size` or poor care gives a small fish regardless of morph.
- **Environmental expression:** good care cannot create alleles, but it removes
  suppression. It raises `condition_sail`/`condition`, colour saturation,
  carotenoid colour, fin extension and realized size within the genetic
  potential. Bad care (stress, poor diet, bad water) can suppress those traits
  in a genetically capable fish — a reversible phenotypic effect, not a
  mutation.
- The balloon **shape** is genetic and is not "cured" or created by care; good
  care produces a large, full, wide short-body balloon, poor care a small
  stunted one.
- `body_size` is independent of colour/fin loci, so large size can be selected
  into any colour/fin strain. The strain registry (§7) may include a size target
  band.
- UI should show standard length in cm, a growth/care indicator, and a
  "stunted" marker when the growth window was poor.

### 4.5 Pattern and colour recipe handoff

The genotype/QTL/stage evaluator outputs an **AppearanceRecipe** consumed by the
shader/renderer. The renderer must not run its own random genetics. Recipe
fields and pattern primitive limits are specified in
[`base_asset_spec_v1.md`](base_asset_spec_v1.md).

## 5. Age, sex and condition

Provisional game-time defaults (tunable; game clock is paused when not playing):

| Stage | Age (game days) | Pigment maturity | Fin/body display |
|---|---:|---:|---|
| `fry` | 0–4 | 0.00 (transparent/no pattern) | body 0.25, fins 0.35 |
| `juvenile` | 5–12 | 0.30 | body 0.50, fins 0.55 |
| `subadult` | 13–20 | 0.70 | body 0.80, fins 0.80 |
| `adult` | 21+ | 1.00 | body 1.00, fins 1.00 |

- Gestation: 14–20 game days; brood size depends on female size/health/age
  (defaults to tune). Suggested clock: 1 game day = 60 real seconds at ×1 speed,
  with ×1/×3/×10 controls (provisional).
- **Male/female:**
  - adult male: slimmer body (`0.96` scale), larger dorsal/tail/pectoral
    expression (`sex_fin = 1.0`), gonopodium (modified anal fin);
  - adult female: fuller body (`1.08` scale), smaller fin expression
    (`sex_fin = 0.65`), gravid spot when pregnant, belly morph `gravid`;
  - fry/juvenile/subadult: sex not visually distinguishable until near maturity
    (genotype can be revealed by the free DNA-test view in sandbox).
- **Sneaky low-fin males:** `F_` adult males with low `condition_sail` render a
  shorter dorsal and are flagged as sneaky; this is conditional expression, not
  a different genotype.
- **Gravid:** belly depth blend increases in pregnancy; gravid spot darkens in
  the vent region. Fins/colour otherwise unchanged.
- **Growth/condition:** `condition` (0..1) is built from the tank's nutrition,
  water quality, temperature, space and health/stress. It drives growth rate and
  condition-dependent trait expression as described in §4.4; the typical adult
  standard length is shown in cm and is fixed once adult.

## 6. Inheritance, sex, mutation and inbreeding

### 6.1 Gametes and offspring

- Autosomal major loci: each parent transmits a random one of its two alleles.
- QTL loci: each parent transmits a random allele (effect 0/1) at every locus.
- Sex: mother gives X; father gives X (female) or Y (male), 50/50.
- No linkage/recombination in v1. **Deferred to v2:** linked loci, Y-linked
  colour modifiers, gonadal mosaicism, sex reversal.
- Mutation is applied during gamete formation before the offspring genotype is
  stored.

### 6.2 Mutation rates and classes

| Event | Timing | Default rate | Inherited? | Game representation |
|---|---|---|---|---|
| **Major-locus germline mutation** | gamete formation | `0.001` per locus per gamete | **Yes** | Allele changes (`A↔a`, `D↔d`, `W↔w`, `X↔x`, `Sb↔S+`, `F↔f`, `PcL↔Pc+`, `Eye`/`Tail`/`Pat` to another allowed allele with lower weights); log origin `germline` |
| **QTL germline mutation** | gamete formation | `0.0005` per QTL locus per gamete | **Yes** | Effect flips `0↔1`; log origin `germline` |
| **Somatic mutation** | once at subadult→adult or in adult life | `0.0005` per fish per check | **No** | Adds a visible mosaic overlay (asymmetric colour patch/small eye or fin asymmetry); log origin `somatic`, `heritable=false`; does not alter stored germline genotype |
| **Adult-onset expression** | adulthood | phenotype rule, not random by default | Via gene if germline | Pigmentation maturity reveals alleles that were invisible in fry/juvenile; no separate locus in v1 |
| **Environmental colour shift** | any stage | always possible | **No** | Diet carotenoids, stress/health, hormones; reversible; not a mutation |

- Somatic mutation never shows in the DNA-test germline readout; it is visible
  only in the phenotype and mutation log.
- Rates are settings; a "no mutation" mode sets germline/somatic rates to 0,
  while environmental colour changes remain.
- An adult fish can change colour because (a) normal maturation, (b) germline
  mutation now expressed at adult stage, (c) adult-onset inherited allele
  (future explicit locus), (d) somatic mosaic, or (e) diet/stress/hormones. UI
  labels the cause where known.

### 6.3 Inbreeding

- `F` = inbreeding coefficient from the pedigree (up to 5 generations back).
- Penalties (draft): fertility/hatch/fry survival multiplier `1 - 0.9*F`
  (clamped at 0.55), plus health/stress sensitivity; combined with balloon
  `health_penalty`. No direct deterministic colour effect.
- Inbreeding does **not** create mutations in the model; it increases the chance
  of expressing existing recessive alleles.

## 7. Strain locking ("kunci galur")

A strain can be registered when a line is stably breeding true for the chosen
target profile:

1. **Major loci fixed** to the target genotype/acceptable alternatives (or
   knowingly carrying a documented hidden recessive after test-cross);
2. **QTL target band**: for each relevant QTL group, the mean of the last
   generation is inside the strain's target range and variance is below the
   threshold (`max_score_range <= 2` draft);
3. **Phenotype consistency**: at least `N = 20` fry over at least two broods
   match the target phenotype classes with no unexplained off-types;
4. **Test cross** (optional but recommended): cross to a known tester line; the
   expected absence/presence of off-types matches the record;
5. The strain gets a persistent registry entry with name, canonical id, genome
   recipe, QTL target, appearance recipe policy, verification level, creation
   date and parent line ids.

Hidden recessive carriers remain possible if the player skips test crosses;
the registry shows `verified` vs `provisional`. Locking a strain does not make
it immune to mutation or inbreeding.

## 8. Cross-ratio examples (for unit tests)

Assuming `A_` and normal QTL unless stated:

| Cross | Expected |
|---|---|
| `A/a × A/a` | 25% `aa` (no melanin, ruby eyes), 75% `A_` melanin present |
| `D/d × D/d`, `A_` | 25% `dd` no black pattern, 75% `D_` (dose-dependent coverage) |
| `W/w × W/w` | 25% `ww` no piebald, 75% `W_` (WW stronger) |
| `X/x × X/x` | 25% `xx` no xanthophore, 75% `X_` (intensity varies) |
| `Tv/T+ × Tv/T+` | 25% `T+/T+` round, 50% `Tv/T+` veil, 25% `Tv/Tv` veil |
| `Ff × Ff` | 25% `ff` shortfin, 75% `F_` sailfin potential (expression depends on sex/condition) |
| `PcL/Pc+ × Pc+/Pc+` | 50% `PcL/Pc+` longfin potential, 50% `Pc+/Pc+` normal |
| `Sb/S+ × Sb/S+` (short QTL 5–7) | 25% `Sb/Sb`, 50% `Sb/S+`, 25% `S+/S+`; liability decides balloon/short/normal; normal-looking carriers can exist |
| `E+/Ea × E+/Ea`, `A_` | 25% `Ea/Ea` amber, 75% dark (carrier) |
| `Eb/E+ × E+/E+`, `A_` | 50% blue diamond, 50% dark |
| `aa × A_` | all `A_`/`A/a` normals (carriers if other parent `aa`), no albino unless both carry `a` |

Monte Carlo tests should run e.g. 20,000 offspring per cross and check
frequencies within statistical tolerance.

Additional unit scenarios for growth and environment:

- high `body_size`, excellent care → adult female reaches ~7–8 cm, including a
  balloon morph at 7 cm+ (wide, short but large);
- same genotype, poor care during fry/juvenile → stunted adult (~15–25% shorter)
  with partial recovery after care improves before adulthood;
- genetically capable sailfin/colour fish under poor care → suppressed fin or
  colour; improved care restores expression (phenotype, not genotype);
- `health_penalty` from balloon liability must not change `max_SL_cm`.

## 9. UI / data rules

- Fish always show phenotype: stage, sex (once mature), colour/pattern class,
  fins, health, pregnancy, standard length in cm and a care/growth indicator.
- **DNA test in v1 sandbox is free** and shows the germline genotype of major
  loci and the QTL scores; somatic mutations are listed separately as
  "not inherited".
- Predicted offspring panel (optional in B3) uses known parent genotypes to
  show probability tables/ratios; if parent genotype is unknown, show
  phenotype-based ranges.
- The catalog JSON is a draft; canonical ids represent colour/pattern families,
  fin morphs are selected separately. Trade aliases are stored on the family.

## 10. Deferred to v2 (explicitly out of scope for v1)

- Linkage maps/recombination; sex-linked colour loci; explicit gonadal
  mosaicism; dedicated **adult-onset colour-switch locus** (`LateShift`);
  Brown/Chocolate pigment locus (`Br`); multi-species ancestry; temperature/
  pH-driven sex determination; plant/health-driven epigenetics; test-cross
  economics/lab.
- Butterfly tail and longfin/butterfly pectoral remain labeled designer morphs
  until stronger literature/breeder documentation is found.
