# Nano Banana prompt pack v1 — molly reference sheets

Gunakan prompt ini di Gemini (Nano Banana) untuk membuat **sheet referensi
model 3D**, bukan tekstur final. Hasil yang aku butuhkan: PNG resolusi tinggi,
satu sheet per prompt, latar polos, tanpa teks/label, tanpa watermark.

## Cara pakai

1. Buka chat Gemini baru / project Nano Banana; lampirkan 1–2 sheet molly lama
   (hasil Gemini sebelumnya) sebagai referensi gaya bila model mengizinkan:
   "use the attached molly sheets only as a style and fin-detail reference".
2. Copy satu blok prompt di bawah ini. Set aspect ratio **3:2 landscape** (atau
   paling lebar yang tersedia); minta resolusi tinggi.
3. Simpan dengan nama file yang tertera di tiap prompt.
4. Kalau muncul teks/label/ikan ganda: minta edit "remove all text and labels,
   keep the fish identical" atau generate ulang. Jangan buru-buru; utamakan
   anatomi dan konsistensi antar-panel.
5. Prioritas pertama: **NB-01 s/d NB-06** (base body, balloon, umur, sailfin).
   NB-07 s/d NB-13 penting untuk sirip, mata, dan target warna.

Referensi riset & spesifikasi: [`base_asset_spec_v1.md`](base_asset_spec_v1.md),
[`genetics_spec_v1.md`](genetics_spec_v1.md),
[`strains_catalog.json`](../data/molly/strains_catalog.json).

> **Revisi 2026-12-17 (setelah tes NB-01):** NB-01..NB-04 di bawah sudah diperketat dengan layout 6-view ketat (left/front/right + rear/top/underside), definisi rear view yang eksplisit, larangan view ganda, dan kamera ortografis. Gunakan versi ini untuk generate ulang NB-01 dan untuk NB-02..NB-04.

**Global style yang dipakai di semua prompt** (sudah diringkas di tiap blok):

> Clean semi-realistic aquarium fish reference sheet, physically plausible
> tropical molly anatomy, crisp fins, neutral studio lighting, plain light-gray
> (#f2f2f2) background, full body inside frame, same individual in every panel,
> orthographic-like views, sharp focus, no dramatic shadows, no text, no
> labels, no numbers, no watermark, no logos, no aquarium, no plants, no extra
> fish. Keep exact proportions, fin shapes and eye placement consistent across
> panels.

---

## NB-01 — Normal-body adult female (base mesh reference) — revised strict 6-view

**Output file:** `ref_NB01_normal_female.png`
**Attachment:** none for the fish itself (text-only). Do not attach the old balloon sheets — they bias the body shape. If the model absolutely needs a reference, attach a style reference and add "use only for rendering style; do not copy body shape, balloon proportions or colour".

```text
Create a professional scientific fish turnaround reference sheet (not an aquarium scene) of one adult female wild-type molly (Poecilia sphenops / velifera hybrid), normal elongated body, NOT balloon and NOT short-body.

FISH IDENTITY — must be identical in every panel:
- adult female; normal elongated molly body, roughly 2.6 times longer than tall; gently rounded abdomen but NOT swollen or gravid; no gonopodium; normal triangular female anal fin.
- wild-type neutral silver-gray colour with fine scale rows, subtle silvery sheen and very faint natural lateral shading; NO black spots, NO blotches, NO white piebald patches, NO yellow/orange/red pigment, NO blue neon; dark round eye with one small highlight.
- neutral short rounded tail fin (not lyre, not veil, not butterfly); neutral short natural dorsal fin (not sailfin, not long/veil); small neutral pale translucent pectoral, pelvic and anal fins; all fins intact with visible rays; no long flowing fins.

STRICT 6-VIEW ORTHOGRAPHIC LAYOUT — 2 rows x 3 columns, same fish, same scale, whole fish inside every panel, generous margins:
TOP ROW, left to right:
1. LEFT SIDE view — camera exactly perpendicular to the fish's side; fish horizontal, head pointing RIGHT, tail pointing LEFT.
2. FRONT view — camera directly in front of the mouth looking back along the body axis; left/right symmetric.
3. RIGHT SIDE view — camera exactly perpendicular to the other side; fish horizontal, head pointing LEFT, tail pointing RIGHT.
BOTTOM ROW, left to right:
4. REAR VIEW — camera directly behind the tail looking forward toward the head; the tail fin points to the camera and is centered/foreshortened; the body looks compact/oval with the dorsal ridge at the top and paired fins at the sides; the head is hidden behind the body. Do NOT draw a side view or a top view here.
5. TOP view — camera directly above the fish; fish vertical in frame, head at TOP, tail at BOTTOM; the dorsal fin ridge lies exactly on the centre line; both pectoral fins symmetric.
6. UNDERSIDE view — camera directly below the fish; fish vertical in frame, head at TOP, tail at BOTTOM; pale belly, paired pelvic fins and the small anal vent centered; the dorsal fin is not visible in front.

Exactly one of each view is required: one left side, one front, one right side, one rear, one top, one underside. Do NOT repeat the top view. Do NOT replace the rear view with another top view.

STYLE / CAMERA:
- exact orthographic projection, zero perspective distortion, no 3/4 angles, no tilted fish; flat side profiles; all panels aligned to an even grid; same fish length and scale in every panel (except natural foreshortening in front/rear views).
- flat, even, shadowless studio lighting; clean high-resolution natural-history / aquarium reference look.
- plain uniform very light neutral gray background exactly #f2f2f2, no gradient, no vignette, no shadows, no reflections, no floor or horizon, no tank, no plants, no decor, no extra fish.

OUTPUT: 3:2 landscape, highest available resolution, sharp eye, scales and fin rays. Absolutely no text, labels, numbers, arrows, titles, watermarks, logos, borders or measurement lines.

Do not include: balloon/short body, gonopodium, gravid belly, black spots, patches, yellow/orange/red pigment, sailfin, lyre, veil, butterfly or long flowing fins, 3/4 views, duplicate top views, a missing rear view, extra fins, extra fish, shadows, tank, plants, labels, watermark.
```

## NB-02 — Normal-body adult male (gonopodium & sexual dimorphism) — revised strict 6-view

**Output file:** `ref_NB02_normal_male.png`
**Attachment:** attach the accepted `ref_NB01_normal_female.png` **only** as a style / fish-line / rendering reference; tell the model not to copy the female body if the text conflicts with it.

```text
Use the attached adult female normal-body molly sheet ONLY as a reference for the fish line, rendering style and fin/eye detail. Generate a matching adult male from the same line, not a copy of the female.

Create a professional scientific fish turnaround reference sheet (not an aquarium scene) of one adult male wild-type molly (Poecilia sphenops / velifera hybrid), normal elongated body, NOT balloon and NOT short-body.

FISH IDENTITY — must be identical in every panel:
- adult male: slimmer than the female, no gravid belly; clearly visible gonopodium — the anal fin is modified into a rod-like intromittent organ pointing backward along the belly, visible in side, top and underside views.
- wild-type neutral silver-gray colour with fine scale rows, subtle silvery sheen and very faint natural lateral shading; NO black spots, NO blotches, NO patches, NO yellow/orange/red pigment, NO blue neon; dark round eye with one small highlight.
- neutral short rounded tail fin; neutral short natural dorsal fin, only slightly larger/taller than the female but still short-fin (not sailfin, not long/veil); small neutral pale translucent pectoral, pelvic and anal fins; all fins intact with visible rays; no long flowing fins.

STRICT 6-VIEW ORTHOGRAPHIC LAYOUT — 2 rows x 3 columns, same fish, same scale, whole fish inside every panel, generous margins:
TOP ROW, left to right:
1. LEFT SIDE view — camera exactly perpendicular to the fish's side; fish horizontal, head pointing RIGHT, tail pointing LEFT.
2. FRONT view — camera directly in front of the mouth looking back along the body axis; left/right symmetric.
3. RIGHT SIDE view — camera exactly perpendicular to the other side; fish horizontal, head pointing LEFT, tail pointing RIGHT.
BOTTOM ROW, left to right:
4. REAR VIEW — camera directly behind the tail looking forward toward the head; the tail fin points to the camera and is centered/foreshortened; the body looks compact/oval with the dorsal ridge at the top and paired fins at the sides; the head is hidden behind the body. Do NOT draw a side view or a top view here.
5. TOP view — camera directly above the fish; fish vertical in frame, head at TOP, tail at BOTTOM; the dorsal fin ridge lies exactly on the centre line; both pectoral fins symmetric; the gonopodium should be visible as a slender rod along the belly edge.
6. UNDERSIDE view — camera directly below the fish; fish vertical in frame, head at TOP, tail at BOTTOM; pale belly, paired pelvic fins, the gonopodium and the small anal vent centered; the dorsal fin is not visible in front.

Exactly one of each view is required: one left side, one front, one right side, one rear, one top, one underside. Do NOT repeat the top view. Do NOT replace the rear view with another top view.

STYLE / CAMERA:
- exact orthographic projection, zero perspective distortion, no 3/4 angles, no tilted fish; flat side profiles; all panels aligned to an even grid; same fish length and scale in every panel (except natural foreshortening in front/rear views).
- flat, even, shadowless studio lighting; clean high-resolution natural-history / aquarium reference look.
- plain uniform very light neutral gray background exactly #f2f2f2, no gradient, no vignette, no shadows, no reflections, no floor or horizon, no tank, no plants, no decor, no extra fish.

OUTPUT: 3:2 landscape, highest available resolution, sharp eye, scales and fin rays. Absolutely no text, labels, numbers, arrows, titles, watermarks, logos, borders or measurement lines.

Do not include: balloon/short body, female body with gravid belly, missing or unclear gonopodium, black spots, patches, yellow/orange/red pigment, sailfin, lyre, veil, butterfly or long flowing fins, 3/4 views, duplicate top views, a missing rear view, extra fins, extra fish, shadows, tank, plants, labels, watermark.
```

## NB-03 — Balloon/short-body adult female — revised strict 6-view

**Output file:** `ref_NB03_balloon_female.png`
**Attachment:** attach `style_lemonhead_round.jpeg` **only** as a reference for the balloon/short-body proportions and rendering style; explicitly ignore its yellow colour, pattern and fin details if they conflict with this prompt. Do not attach the normal-body female sheet for body shape.

```text
Use the attached lemonhead balloon molly sheet ONLY as a reference for balloon/short-body proportions, six-view rendering style and scale detail. Ignore its yellow colour and any conflicting pattern; follow the identity and colours in this prompt.

Create a professional scientific fish turnaround reference sheet (not an aquarium scene) of one adult female balloon / short-body molly.

FISH IDENTITY — must be identical in every panel:
- adult female balloon / short-body morph: shortened spine and compressed torso with a deep rounded belly, appearing noticeably shorter and rounder than a normal molly; keep the head, mouth, dark round eye, gill cover and fins clearly molly-like (NOT a pufferfish, NOT a disc fish, NOT a frog).
- no gonopodium; normal female anal fin; no gravid belly beyond the natural balloon roundness.
- wild-type neutral silver-gray colour with fine scale rows and subtle silvery sheen; NO black spots, NO patches, NO yellow/orange/red pigment, NO blue neon; dark round eye with one small highlight.
- neutral short rounded tail fin (not lyre, not veil, not butterfly); neutral short dorsal fin (not sailfin, not long/veil); small neutral pale translucent pectoral, pelvic and anal fins; all fins intact with visible rays; no long flowing fins.

STRICT 6-VIEW ORTHOGRAPHIC LAYOUT — 2 rows x 3 columns, same fish, same scale, whole fish inside every panel, generous margins:
TOP ROW, left to right:
1. LEFT SIDE view — camera exactly perpendicular to the fish's side; fish horizontal, head pointing RIGHT, tail pointing LEFT.
2. FRONT view — camera directly in front of the mouth looking back along the body axis; left/right symmetric.
3. RIGHT SIDE view — camera exactly perpendicular to the other side; fish horizontal, head pointing LEFT, tail pointing RIGHT.
BOTTOM ROW, left to right:
4. REAR VIEW — camera directly behind the tail looking forward toward the head; the tail fin points to the camera and is centered/foreshortened; the body looks compact/oval with the dorsal ridge at the top and paired fins at the sides; the head is hidden behind the body. Do NOT draw a side view or a top view here.
5. TOP view — camera directly above the fish; fish vertical in frame, head at TOP, tail at BOTTOM; the dorsal fin ridge lies exactly on the centre line; both pectoral fins symmetric.
6. UNDERSIDE view — camera directly below the fish; fish vertical in frame, head at TOP, tail at BOTTOM; pale belly, paired pelvic fins and the small anal vent centered; the dorsal fin is not visible in front.

Exactly one of each view is required: one left side, one front, one right side, one rear, one top, one underside. Do NOT repeat the top view. Do NOT replace the rear view with another top view.

STYLE / CAMERA:
- exact orthographic projection, zero perspective distortion, no 3/4 angles, no tilted fish; flat side profiles; all panels aligned to an even grid; same fish length and scale in every panel (except natural foreshortening in front/rear views).
- flat, even, shadowless studio lighting; clean high-resolution natural-history / aquarium reference look.
- plain uniform very light neutral gray background exactly #f2f2f2, no gradient, no vignette, no shadows, no reflections, no floor or horizon, no tank, no plants, no decor, no extra fish.

OUTPUT: 3:2 landscape, highest available resolution, sharp eye, scales and fin rays. Absolutely no text, labels, numbers, arrows, titles, watermarks, logos, borders or measurement lines.

Do not include: normal elongated body, gonopodium, gravid belly, black spots, patches, yellow/orange/red pigment, sailfin, lyre, veil, butterfly or long flowing fins, pufferfish/disc-fish anatomy, missing eyes, 3/4 views, duplicate top views, a missing rear view, extra fins, extra fish, shadows, tank, plants, labels, watermark.
```

## NB-04 — Balloon/short-body adult male — revised strict 6-view

**Output file:** `ref_NB04_balloon_male.png`
**Attachment:** attach `style_lemonhead_round.jpeg` **only** as a reference for balloon/short-body proportions and rendering style; ignore its yellow colour and pattern. If available, also attach `ref_NB03_balloon_female.png` only for the same balloon fish line; do not copy the female anatomy.

```text
Use the attached balloon molly sheet ONLY as a reference for balloon/short-body proportions and rendering style. Ignore its yellow colour and conflicting details; follow the identity and colours in this prompt. If a female balloon reference is also attached, use it only to match the same fish line, not to copy female anatomy.

Create a professional scientific fish turnaround reference sheet (not an aquarium scene) of one adult male balloon / short-body molly.

FISH IDENTITY — must be identical in every panel:
- adult male balloon / short-body morph: shortened spine and compressed rounded torso with a deep belly, slimmer upper body than the female balloon molly; keep the head, mouth, dark round eye, gill cover and fins clearly molly-like (NOT a pufferfish, NOT a disc fish, NOT a frog).
- clearly visible gonopodium: the anal fin is modified into a rod-like intromittent organ pointing backward along the belly, visible in side, top and underside views.
- wild-type neutral silver-gray colour with fine scale rows and subtle silvery sheen; NO black spots, NO patches, NO yellow/orange/red pigment, NO blue neon; dark round eye with one small highlight.
- neutral short rounded tail fin; neutral short dorsal fin, only slightly larger/taller than the female balloon molly but still short-fin (not sailfin, not long/veil); small neutral pale translucent pectoral, pelvic and anal fins; all fins intact with visible rays; no long flowing fins.

STRICT 6-VIEW ORTHOGRAPHIC LAYOUT — 2 rows x 3 columns, same fish, same scale, whole fish inside every panel, generous margins:
TOP ROW, left to right:
1. LEFT SIDE view — camera exactly perpendicular to the fish's side; fish horizontal, head pointing RIGHT, tail pointing LEFT.
2. FRONT view — camera directly in front of the mouth looking back along the body axis; left/right symmetric.
3. RIGHT SIDE view — camera exactly perpendicular to the other side; fish horizontal, head pointing LEFT, tail pointing RIGHT.
BOTTOM ROW, left to right:
4. REAR VIEW — camera directly behind the tail looking forward toward the head; the tail fin points to the camera and is centered/foreshortened; the body looks compact/oval with the dorsal ridge at the top and paired fins at the sides; the head is hidden behind the body. Do NOT draw a side view or a top view here.
5. TOP view — camera directly above the fish; fish vertical in frame, head at TOP, tail at BOTTOM; the dorsal fin ridge lies exactly on the centre line; both pectoral fins symmetric; the gonopodium should be visible as a slender rod along the belly edge.
6. UNDERSIDE view — camera directly below the fish; fish vertical in frame, head at TOP, tail at BOTTOM; pale belly, paired pelvic fins, the gonopodium and the small anal vent centered; the dorsal fin is not visible in front.

Exactly one of each view is required: one left side, one front, one right side, one rear, one top, one underside. Do NOT repeat the top view. Do NOT replace the rear view with another top view.

STYLE / CAMERA:
- exact orthographic projection, zero perspective distortion, no 3/4 angles, no tilted fish; flat side profiles; all panels aligned to an even grid; same fish length and scale in every panel (except natural foreshortening in front/rear views).
- flat, even, shadowless studio lighting; clean high-resolution natural-history / aquarium reference look.
- plain uniform very light neutral gray background exactly #f2f2f2, no gradient, no vignette, no shadows, no reflections, no floor or horizon, no tank, no plants, no decor, no extra fish.

OUTPUT: 3:2 landscape, highest available resolution, sharp eye, scales and fin rays. Absolutely no text, labels, numbers, arrows, titles, watermarks, logos, borders or measurement lines.

Do not include: normal elongated body, female balloon body, missing or unclear gonopodium, black spots, patches, yellow/orange/red pigment, sailfin, lyre, veil, butterfly or long flowing fins, pufferfish/disc-fish anatomy, missing eyes, 3/4 views, duplicate top views, a missing rear view, extra fins, extra fish, shadows, tank, plants, labels, watermark.
```

## NB-05 — Age stages: fry, juvenile, subadult, adult

**Output file:** `ref_NB05_age_stages.png`

```text
Use the attached molly reference sheets only as style/fin-detail reference. Create an age-stage reference sheet for the same wild-type silver-gray normal-body molly line. Show four stages in four columns: (1) fry about 4 days old — tiny, mostly translucent pale body, large head and very large dark eye, no body pigment or pattern yet, tiny fins, short tail; (2) juvenile about 14 days — pale silver body, faint color starting, larger fins, still short-bodied proportions; (3) subadult about 24 days — silver body, fins nearly full shape, coloration still incomplete/paler; (4) adult about 45 days — full silver-gray color, mature fins and body proportions. In each column show a large side view facing right, plus a small front view above and a small top view below. All stages same logical design, same lighting, plain light-gray background (#f2f2f2). No text, no labels, no numbers, no watermark, no extra fish, no aquarium, no plants, no shadows.
```

## NB-06 — Sailfin/high dorsal study (normal + balloon, male + female)

**Output file:** `ref_NB06_sailfin_dorsal.png`

```text
Use the attached molly reference sheets only as style/fin-detail reference. Create a fin study sheet of adult sailfin/high-fin mollies with neutral silver-gray plain bodies, NO black spots, dark eye. Show a 2x4 grid: top row = normal-body male with tall dorsal fin erected into a large high sail (1), the same normal-body male with dorsal folded down (2), normal-body female side view with natural smaller sailfin dorsal (3), front view of normal-body male with dorsal raised (4). Bottom row = balloon short-body male with tall dorsal fin erected (5), same balloon male with dorsal folded (6), balloon female side view with natural smaller dorsal (7), top view of balloon male showing the dorsal fin width and attachment along the back (8). Show clearly how the sailfin attaches along the back ridge, long fin rays, and the difference between male and female expression. Plain light-gray background (#f2f2f2), soft even light, crisp fins, high resolution. No text, no labels, no numbers, no watermark, no extra fish, no aquarium, no plants.
```

## NB-07 — Tail shapes: round, lyre, veil, butterfly

**Output file:** `ref_NB07_tail_shapes.png`

```text
Use the attached molly reference sheets only as style/fin-detail reference. Create a tail fin reference sheet with four adult male normal-body neutral silver-gray mollies, plain body with NO spots, dark eye, neutral short dorsal fin, same pose and scale, arranged in a 2x2 grid of side views facing right: (1) round tail — short rounded fan; (2) lyre tail — upper and lower caudal rays elongated into a forked lyre shape; (3) veil tail — very large wide flowing veiltail like a veil guppy, long draping fin; (4) butterfly tail — wide symmetrical fan spread like butterfly wings with slightly pointed/trailing lobes. Under each side view add a small top-down view showing the spread of that tail. Plain light-gray background (#f2f2f2), soft even studio light, crisp fin rays, same fish anatomy across panels. No text, no labels, no numbers, no watermark, no extra fish, no aquarium, no plants, no shadows.
```

## NB-08 — Longfin / butterfly pectoral fins (sirip dada)

**Output file:** `ref_NB08_pectoral_longfin.png`

```text
Use the attached molly reference sheets only as style/fin-detail reference. Create a fin study sheet showing adult mollies with long, wide, flowing pectoral fins that spread like fans or butterfly wings, originating just behind the gill cover. Neutral silver-gray plain bodies, NO spots, dark eye, neutral short round tail and short dorsal. 2x3 grid: top row = normal-body adult male in side view with large pectoral fins spread wide and flowing (1), the same fish with pectoral fins folded back (2), front view with both pectoral fins spread like small wings (3); bottom row = balloon short-body adult male in side view with large pectoral fins spread wide (4), same balloon male with pectoral fins folded (5), top view showing both pectoral fins extending outward (6). Emphasize the fin attachment position behind the gill cover, long rays, fan/butterfly shape, and that the body remains a molly. Plain light-gray background (#f2f2f2), soft even studio light, high resolution. No text, no labels, no numbers, no watermark, no extra fish, no aquarium, no plants, no shadows.
```

## NB-09 — Eye colour close-ups

**Output file:** `ref_NB09_eye_colours.png`

```text
Create a reference sheet of four close-up side views of mollies heads (from gill cover forward) showing eye colour variants, one row of four panels, same neutral silver-gray fish, same pose and size: (1) normal dark eye — near-black iris with small glossy highlight; (2) ruby/red albino-type eye — deep pink-red iris, no black body pigment on a pale golden-white fish; (3) amber/gold eye — warm golden-amber iris on a neutral silver-gray fish; (4) blue diamond eye — bright iridescent blue iris with faceted/diamond-like gradient and dark pupil, on a neutral silver-gray fish. Show eye placement, mouth, gill cover and head scales clearly. Plain light-gray background (#f2f2f2), sharp macro focus, soft even light. No text, no labels, no numbers, no watermark, no extra fish, no plants, no shadows.
```

## NB-10 — Colour sheet 1: classic colour lines

**Output file:** `ref_NB10_colours_classic.png`

```text
Create a clean colour reference sheet with six adult balloon / short-body mollies, same short-body silhouette, neutral short round tail and short dorsal fin, same side-view pose facing right, same scale, arranged in 2 rows x 3 columns, plain light-gray background (#f2f2f2), no labels. Top row left to right: (1) Silver Balloon — clean metallic silver-gray body, dark eye, no spots; (2) Platinum Balloon — bright satin white-silver body, very clean, dark eye; (3) Black Balloon — solid jet-black body, dark eye. Bottom row left to right: (4) Golden Balloon — rich golden-yellow body, dark eye; (5) Sunkist Balloon — bright orange-gold body, dark eye; (6) Lemon Head Balloon — lemon-yellow body with a deeper yellow-orange head/face, dark eye. Clean semi-realistic fish anatomy, visible scales and fin rays, soft studio light, no text, no labels, no numbers, no watermark, no extra fish, no aquarium, no plants, no shadows.
```

## NB-11 — Colour sheet 2: dalmatian / marble / calico / tiger / leopard / zebra

**Output file:** `ref_NB11_colours_patterns.png`

```text
Create a clean pattern reference sheet with six adult balloon / short-body mollies, same short-body silhouette, neutral short round tail and short dorsal fin, same side-view pose facing right, same scale, 2 rows x 3 columns, plain light-gray background (#f2f2f2), no labels. Top row left to right: (1) Dalmatian Balloon — silver-gray body with scattered irregular black spots; (2) Marble Balloon — silver-gray body heavily covered by large black blotches, darker than dalmatian; (3) Calico Balloon — white patches + black spots + yellow-orange patches on the body. Bottom row left to right: (4) Calico Tiger Balloon — calico colours with black tiger-like streaks/bars; (5) Leopard Balloon — golden-silver body with dark leopard-like spots and patches; (6) Zebra Balloon — silver-gray body with clear dark vertical bars. All six share the same neutral short fins, no long tails. Clean semi-realistic fish anatomy, crisp scale/spot edges, soft studio light, no text, no labels, no numbers, no watermark, no extra fish, no aquarium, no plants, no shadows.
```

## NB-12 — Colour sheet 3: special colour lines

**Output file:** `ref_NB12_colours_special.png`

```text
Create a clean colour reference sheet with six adult balloon / short-body mollies, same short-body silhouette, neutral short round tail and short dorsal fin, same side-view pose facing right, same scale, 2 rows x 3 columns, plain light-gray background (#f2f2f2), no labels. Top row left to right: (1) Sakura Balloon — white/silver body with soft orange-red/pink blush patches, no heavy black; (2) Golden Panda Balloon — white/black bold patches with golden-yellow areas; (3) Ninja Balloon — deep black-blue/charcoal body with a subtle blue sheen, dark eye. Bottom row left to right: (4) Blue Electric Balloon — bright electric blue/silver metallic body with a blue sheen, no black spots, dark eye; (5) Albino Balloon — pale golden-white body, ruby-red eye, no black pigment; (6) Creamsicle Balloon — cream-white body with bright orange patches. Keep all six the same neutral short fins, crisp anatomy and fin rays, soft studio lighting. No text, no labels, no numbers, no watermark, no extra fish, no aquarium, no plants, no shadows.
```

## NB-13 — Colour + fin/eye combinations

**Output file:** `ref_NB13_colours_fins_eyes.png`

```text
Create a clean reference sheet of six adult balloon / short-body mollies showing colour + fin/eye combinations, same body proportions and side-view pose facing right, same scale, 2 rows x 3 columns, plain light-gray background (#f2f2f2), no labels. Top row left to right: (1) Red Eye Platinum Balloon Roundtail — bright white-silver body, ruby-red eyes, round tail; (2) Blue Eyes Platinum Balloon Lyretail — bright white-silver body, vivid blue diamond eyes, forked lyretail; (3) Sakura Blue Diamond Eye Balloon Lyretail — white-silver body with soft orange-red blush patches, blue diamond eyes, lyretail. Bottom row left to right: (4) Dalmatian Balloon Lyretail — silver body with scattered black spots, lyretail; (5) Golden Panda Balloon Lyretail — white/black/gold patches, lyretail; (6) Blue Electric Balloon Lyretail — electric blue-silver metallic body, dark eye, lyretail. Crisp fins and rays, clear eyes, soft studio light, clean semi-realistic anatomy. No text, no labels, no numbers, no watermark, no extra fish, no aquarium, no plants, no shadows.
```

## Setelah gambar diterima

Kirim file PNG dengan nama di atas (atau nama apa pun, sebutkan nomornya).
Aku akan memakainya untuk:

- NB-01..NB-04 → proporsi body normal/balloon, posisi mata, mulut, gonopodium;
- NB-05 → proporsi `age_fry`, `age_juvenile`, `age_subadult`, pigment maturity;
- NB-06..NB-08 → siluet dan attachment point serta vertex weights sirip;
- NB-09 → warna iris dan shader mata;
- NB-10..NB-13 → target palette/pattern untuk validasi shader dan katalog strain.

Kalau ada sheet yang hasilnya meleset anatomi (sirip ganda, mata salah, body
terlalu ekstrem), generate ulang dengan menambahkan kalimat:
"regenerate, keep molly anatomy, remove all text and labels, correct fin
attachment".
