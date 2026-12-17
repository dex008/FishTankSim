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

**Global style yang dipakai di semua prompt** (sudah diringkas di tiap blok):

> Clean semi-realistic aquarium fish reference sheet, physically plausible
> tropical molly anatomy, crisp fins, neutral studio lighting, plain light-gray
> (#f2f2f2) background, full body inside frame, same individual in every panel,
> orthographic-like views, sharp focus, no dramatic shadows, no text, no
> labels, no numbers, no watermark, no logos, no aquarium, no plants, no extra
> fish. Keep exact proportions, fin shapes and eye placement consistent across
> panels.

---

## NB-01 — Normal-body adult female (base mesh reference)

**Output file:** `ref_NB01_normal_female.png`

```text
Use the attached molly reference sheets only as style/fin-detail reference. Create a clean professional 6-view orthographic character reference sheet of one adult female normal-body molly (Poecilia sphenops / velifera hybrid). Wild-type silver-gray body, plain coloration with NO black spots, NO patches, dark eye, neutral short rounded tail fin, neutral short dorsal fin, no long fins. Layout: 2 rows x 3 columns at identical scale — top row: left side view (head pointing right), front view, right side view; bottom row: back view, top view, bottom view. Same fish and same fin shapes in every panel, whole fish fully inside frame. Clean semi-realistic anatomy, visible gill cover, lips, eye, fin rays. Plain light-gray background (#f2f2f2), even soft studio lighting, sharp focus, high resolution. No text, no labels, no numbers, no watermark, no extra fish, no aquarium, no plants, no shadows.
```

## NB-02 — Normal-body adult male (gonopodium & sexual dimorphism)

**Output file:** `ref_NB02_normal_male.png`

```text
Use the attached molly reference sheets only as style/fin-detail reference. Create a clean professional 6-view orthographic character reference sheet of one adult male normal-body molly (Poecilia sphenops / velifera hybrid). Slimmer body than the female, wild-type silver-gray body, NO spots, NO patches, dark eye. Clearly show the male gonopodium: the anal fin is modified into a rod-like intromittent organ pointing backward along the belly. Neutral short dorsal fin (slightly taller than female but still shortfin), neutral short rounded tail. Layout: 2 rows x 3 columns at identical scale — top row: left side view (head pointing right), front view, right side view; bottom row: back view, top view, bottom view. Same fish in every panel, whole body inside frame, crisp fin rays, visible gill cover and eye. Plain light-gray background (#f2f2f2), soft even studio lighting, sharp focus, high resolution. No text, no labels, no numbers, no watermark, no extra fish, no aquarium, no plants, no shadows.
```

## NB-03 — Balloon/short-body adult female

**Output file:** `ref_NB03_balloon_female.png`

```text
Use the attached molly reference sheets only as style/fin-detail reference. Create a clean professional 6-view orthographic character reference sheet of one adult female balloon / short-body molly. Short body with a shortened spine and deep rounded belly — clearly a compressed, balloon-like molly rather than a pufferfish or a disc fish; keep the head, eye, mouth and fins of a molly. Wild-type silver-gray plain coloration, NO spots, NO patches, dark eye, neutral short rounded tail, short dorsal fin, neutral short fins. Layout: 2 rows x 3 columns at identical scale — top row: left side view (head pointing right), front view, right side view; bottom row: back view, top view, bottom view. Same fish in every panel, whole body inside frame. Plain light-gray background (#f2f2f2), soft even studio lighting, crisp fin rays, high resolution. No text, no labels, no numbers, no watermark, no extra fish, no aquarium, no plants, no shadows.
```

## NB-04 — Balloon/short-body adult male

**Output file:** `ref_NB04_balloon_male.png`

```text
Use the attached molly reference sheets only as style/fin-detail reference. Create a clean professional 6-view orthographic character reference sheet of one adult male balloon / short-body molly. Short body with shortened spine and rounded belly, slimmer upper body than the female balloon molly, clearly showing the rod-like gonopodium (modified anal fin) pointing backward along the belly. Silver-gray plain body, NO spots, NO patches, dark eye, neutral short rounded tail, slightly larger neutral short dorsal fin. Layout: 2 rows x 3 columns at identical scale — top row: left side view (head pointing right), front view, right side view; bottom row: back view, top view, bottom view. Same fish in every panel, whole body inside frame, crisp fin rays. Plain light-gray background (#f2f2f2), soft even studio lighting, high resolution. No text, no labels, no numbers, no watermark, no extra fish, no aquarium, no plants, no shadows.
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
