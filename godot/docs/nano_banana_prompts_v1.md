# Nano Banana prompt pack v1.1 — molly reference sheets (strict pack)

Status: updated 2026-12-17 after the first NB-01 test. All 13 prompts below
replace the earlier versions with a strict orthographic layout, explicit panel
roles, attachment rules and negative lists. These images are **references for
modelling/shader targets**, not final textures.

## How to use

1. Open a fresh Gemini / Nano Banana conversation (or project) for each prompt.
2. Set the aspect ratio to **3:2 landscape** and ask for the highest resolution.
3. Copy the whole prompt block (English, as written) and generate one sheet at a time.
4. Attach only the files listed in the "Attachment" line. Never attach the old
   balloon sheets for normal-body prompts unless the line says "style only".
5. Save with the listed output filename (or tell me the NB number when you send
   the PNG back).
6. If the model adds text/labels, duplicates a top view, misses the rear view,
   or turns the body into a pufferfish: use the generic repair prompts at the end
   before regenerating from scratch.
7. Priority order: **NB-01 → NB-02 → NB-03 → NB-04 → NB-05 → NB-06 → NB-07 → NB-08 → NB-09 → NB-10..13**.
   NB-01..05 are required before Blender base modelling starts; the rest can
   follow while I work on the body.

## Output checklist

| Prompt | Output file | Attachment |
|---|---|---|
| NB-01 normal female 6-view | `ref_NB01_normal_female.jpeg` | none (text-only) |
| NB-02 normal male 6-view | `ref_NB02_normal_male.jpeg` | `ref_NB01_normal_female.jpeg` as style/fish-line reference only |
| NB-03 balloon female 6-view | `ref_NB03_balloon_female.jpeg` | `_molly_tmp/reference_pack/style_lemonhead_round.jpeg` for balloon proportions and rendering style only; ignore its yellow colour |
| NB-04 balloon male 6-view | `ref_NB04_balloon_male.jpeg` | current NB-04 sheet for the edit + `ref_NB02_normal_male.jpeg` as gonopodium shape reference; Path B uses NB-03 and NB-02 |
| NB-05 age stages | `ref_NB05_age_stages.png` | `ref_NB01_normal_female.jpeg` for fish line/style only |
| NB-06 sailfin/high dorsal study | `ref_NB06_sailfin_dorsal.png` | `ref_NB02_normal_male.jpeg` for body style; optionally a real sailfin molly reference |
| NB-07 tail shape study | `ref_NB07_tail_shapes.png` | `ref_NB02_normal_male.jpeg` for body style; optional `_molly_tmp/reference_pack/style_lemonhead_lyre.jpeg` for tail style only |
| NB-08 pectoral longfin study | `ref_NB08_pectoral_longfin.png` | `ref_NB02_normal_male.jpeg` for body style |
| NB-09 eye colours | `ref_NB09_eye_colours.png` | `ref_NB01_normal_female.jpeg` or `ref_NB02_normal_male.jpeg` for head style |
| NB-10 classic colour lines | `ref_NB10_colours_classic.png` | optional `ref_NB03_balloon_female.jpeg` for balloon style only; ignore its plain colour if conflicting |
| NB-11 pattern colour lines | `ref_NB11_colours_patterns.png` | current NB-11 sheet for the edit + `leopard_zebra_reference_collage.png` (pattern reference only); first pass used NB-10 + pattern sheets |
| NB-12 special colour lines | `ref_NB12_colours_special.png` | `ref_NB10_colours_classic.jpeg` for body/pose/layout only (do not copy plain colours) |
| NB-13 colour + fin/eye combos | `ref_NB13_colours_fins_eyes.png` | `ref_NB12_colours_special.jpeg` for body/pose/layout + `ref_NB07_tail_shapes.jpeg` for lyre-tail shape only |

`ref_NB*` files are the new outputs; `_molly_tmp/reference_pack/` holds copies of
the old Gemini sheets for easy attachment.

## Universal rules included in every prompt

- One fish per panel, same individual and same scale across panels unless a
  multi-stage sheet says otherwise; whole fish inside the frame with margins.
- Exact orthographic views: no perspective, no 3/4 views, no tilt, no cropping.
- Plain uniform light neutral gray background, exact **#f2f2f2**, no gradient,
  no vignette, no floor/horizon, no shadows/reflections, no tank, no plants, no
  decor, no extra fish.
- No text, labels, numbers, arrows, titles, watermarks, logos, borders or
  measurement lines anywhere in the image.
- Semi-realistic, clean natural-history/aquarium reference style with crisp
  fin rays, visible scales, clear eye and mouth; even shadowless studio light.

---

## NB-01 — Normal-body adult female, strict 6-view

**Output file:** `ref_NB01_normal_female.jpeg`
**Attachment:** none (text-only). Do not attach the old balloon sheets; they bias
the body shape. This prompt regenerates the tested NB-01 with a strict layout.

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

## NB-02 — Normal-body adult male, strict 6-view (v2, revised after review)

**Output file:** `ref_NB02_normal_male.jpeg`

**Why v1 was rejected:** the gonopodium came out as a thin, almost detached
needle; the male body was nearly a copy of the female; and the prompt's
"small neutral anal fins" bullet contradicted the gonopodium. v2 below fixes all
three.

**Attachment (both paths):** `ref_NB01_normal_female.jpeg` — style / fish-line
reference only.

### Hard acceptance checklist (all must pass, else we iterate again)

- [ ] exactly 6 distinct views: left side, front, right side / rear, top, underside;
- [ ] **gonopodium in both side views and in the underside view** — unmistakably
      a modified anal fin: thick at the base (base width roughly the anal-fin
      base), smoothly tapered to a rounded tip, length about 20–25% of standard
      length, pointing backward along the belly, tip stopping before the tail
      base, visibly attached at the vent, same pale fin colour and fine fin
      rays; **not a needle, wire, spine, thread or detached sliver**;
- [ ] no female triangular anal fan anywhere; no gravid belly;
- [ ] male clearly different from the female: torso slimmer/flatter (body depth
      about 15–20% less), straighter belly line, slightly larger dorsal and tail
      than the female but still **short-fin**;
- [ ] normal elongated body (not balloon), silver-gray plain, dark eye, short
      round tail, neutral fins, no spots/patches/yellow;
- [ ] flat orthographic views, same scale, clean background, no text/labels.

### Path A — recommended: edit the accepted NB-01 (keeps the exact layout)

Attach `ref_NB01_normal_female.jpeg`, then send:

```text
Edit this reference sheet in place. Keep the exact 6-panel layout, camera angles, background, lighting, rendering style, resolution and the same 6 views (left side / front / right side on the top row; rear / top / underside on the bottom row). Do not add, remove, duplicate or rearrange any panel.

Convert the fish into an adult MALE of the same normal-body wild-type silver-gray molly line:

1. BODY — make the torso clearly slimmer and flatter side-to-side than this female: body depth reduced by about 15-20%, belly line straighter (not rounded or gravid), slightly longer-looking and more streamlined. Keep the same normal elongated molly proportions (NOT balloon, NOT short-body), same head, mouth, eye and scale pattern.

2. REMOVE the female triangular anal fin and REPLACE it with a male GONOPODIUM in the side views and underside view. The gonopodium is the anal fin modified into a copulatory rod: it starts at the vent just behind the pelvic fins and points backward along the belly toward the tail, ending before the tail base. It must be clearly visible, thick and fleshy at the base (roughly the base width of the original anal fin), on the same plane as the belly, smoothly tapered to a rounded tip, about 20-25% of the fish's standard length, with fine fin rays visible near the base. It is pale translucent fin material with a darker core, attached to the body — NOT a needle, NOT a wire, NOT a thin line, NOT a detached spine, NOT floating below the belly.

3. In the FRONT view keep the layout and body; a small tapered gonopodium tip may be visible between the pelvic fins. In the TOP view show the slim male body and a subtle small contour of the gonopodium along the belly edge (do not draw a sideways fin). In the UNDERSIDE view show the pale belly with the gonopodium clearly running backward from the vent along the centre line.

4. FINS — keep neutral short rounded tail and neutral short dorsal; make dorsal and tail only slightly larger than the female's (still short-fin, not sailfin, not lyre, not veil, not butterfly).

Keep the wild-type neutral silver-gray colour, dark eye, plain background (#f2f2f2), soft even light, and no text, labels, numbers or watermarks. Everything not mentioned here stays identical to the reference.
```

### Path B — full regeneration (if the edit path fails twice)

```text
Use the attached adult female normal-body molly sheet ONLY as a reference for the fish line, rendering style, scale pattern and fin/eye detail. Do NOT copy the female body, belly or anal fin; generate a matching adult MALE.

Create a professional scientific fish turnaround reference sheet of one adult male wild-type molly (Poecilia sphenops / velifera hybrid), normal elongated body, NOT balloon, NOT short-body.

IDEA — the male must read unmistakably as male at first glance:
- torso clearly slimmer and flatter than a female molly, body depth about 15-20% less, belly straight, streamlined; same head size and normal molly head.
- GONOPODIUM: the anal fin is modified into a copulatory rod that starts at the vent just behind the pelvic fins and points backward along the belly toward the tail, ending before the tail base. It has a thick fleshy base roughly as wide as the original anal-fin base, tapers smoothly to a rounded tip, is about 20-25% of the fish's standard length, is pale translucent fin material with a darker core and fine rays near the base, and is visibly attached to the belly. It MUST NOT look like a needle, wire, spine, thread, thin line or detached floating sliver. No normal triangular anal fan remains.
- neutral short rounded tail; neutral short dorsal, only slightly larger than a female's, still short-fin; small pale pectoral and pelvic fins; no long/veil/lyre/butterfly/sailfin.
- wild-type neutral silver-gray, fine scale rows, subtle sheen, no spots/patches/yellow; dark round eye.

STRICT 6-VIEW ORTHOGRAPHIC LAYOUT — 2 rows x 3 columns, same fish, same scale, whole fish inside every panel:
TOP ROW left to right: LEFT SIDE (head pointing RIGHT), FRONT (camera in front of the mouth, symmetric), RIGHT SIDE (head pointing LEFT).
BOTTOM ROW left to right: REAR VIEW (camera behind the tail looking forward; tail foreshortened toward viewer; compact oval body; dorsal ridge on top; head hidden), TOP view (fish vertical, head at TOP, dorsal ridge centered, gonopodium visible as a slim contour along the belly edge), UNDERSIDE view (fish vertical, head at TOP; pale belly; gonopodium clearly visible running backward from the vent along the center line).
The gonopodium must be unmistakably visible, attached and correctly shaped in BOTH side views and the underside view. Exactly one of each view, no duplicate top view.

STYLE: exact orthographic, no 3/4 angles, no tilt; flat even shadowless studio light; plain uniform #f2f2f2 background; 3:2 landscape, highest resolution, crisp scales and fin rays; no text, labels, numbers, arrows, watermarks, logos or borders.

Do not include: balloon/short body, female body, gravid belly, female triangular anal fin, needle/wire/detached gonopodium, missing gonopodium, sailfin, lyre, veil, butterfly, long fins, spots, patches, yellow/orange/red pigment, extra fins, extra fish, shadows, tank, plants, labels, watermark.
```

## NB-03 — Balloon/short-body adult female, strict 6-view (v3, edit path)

**Output file:** `ref_NB03_balloon_female.jpeg`

**Why v3:** v2 improved the dorsal and colour but **broke the sheet**: it came
back as one row of six fish in a 16:9 image, with no rear view (two left-side
views instead). v3 keeps the v2 corrections and adds hard layout-preservation
rules, starting again from the accepted 2×3 v1 sheet.

**Attachment:** `ref_NB03_balloon_female.jpeg` — the original **v1** 2×3 sheet
(not the 1×6 v2 attempt). The output must keep its grid and aspect ratio.

### Hard acceptance checklist

- [ ] exact **2 rows × 3 columns** grid, same canvas aspect ratio **3:2**,
      same panel positions, scale and margins as the attached v1;
- [ ] all six original views preserved: top row left side / front / right side;
      bottom row rear / top / underside — no duplicate side view, rear present;
- [ ] dorsal fin clearly a **neutral short dorsal**: height/area reduced by
      about 30%, low compact fan, not tall/sail-like;
- [ ] clean cool neutral silver-gray, no yellow/olive/beige/gold cast;
- [ ] balloon female, no gonopodium, round tail, dark eye, no spots/patches;
- [ ] background #f2f2f2, no text/labels/watermark.

```text
Edit this reference sheet in place. This is a targeted retouch, NOT a redesign.

LAYOUT IS FIXED — do not rearrange anything:
- The output MUST keep the exact same 2-rows x 3-columns grid, the same 3:2 canvas aspect ratio, the same panel positions, scale, margins and camera angles as the attached image.
- Do not put the six fish in one horizontal row. Do not crop, widen or resize the canvas. Keep the image 3:2 landscape.
- Top row, left to right: LEFT SIDE view of the fish (head pointing right), FRONT view, RIGHT SIDE view (head pointing left).
- Bottom row, left to right: REAR view (camera behind the tail looking forward; tail foreshortened toward the viewer; head hidden), TOP view (fish vertical, head at top), UNDERSIDE view (fish vertical, head at top, pale belly).
- Do NOT add, remove, duplicate or swap panels. Do NOT replace the rear view with another side view or top view.

Keep the same adult female balloon / short-body molly, same head, mouth, dark eye, gill cover, balloon torso, female anal fin, round tail, pelvic and pectoral fins, and the same pose, scale and views. Make only these two changes:

1. DORSAL FIN — shorten the dorsal fin into a neutral short dorsal fin: reduce its height and area by about 30%, making it a low compact rounded/fan-shaped fin sitting along the back, with short fin rays. It must NOT be tall, sail-like or high. Keep its attachment position; keep tail, anal, pelvic and pectoral fins unchanged.

2. COLOUR — neutralise the colour: remove all warm yellow, olive, beige, tan and golden cast from the head, cheeks, back, belly and fins. Make the fish clean cool neutral wild-type silver-gray: slightly darker neutral gray along the back, bright silver flanks, pale silver-white belly, subtle cool silvery sheen, pale translucent neutral-gray fins. NO yellow, NO beige, NO gold, NO orange, NO spots, NO patches. Keep the dark eye.

No gonopodium. Keep the balloon / short-body shape exactly (do not elongate the body, do not turn it into a pufferfish). Keep the plain #f2f2f2 background, soft even light, no text, labels, numbers or watermarks. Everything not mentioned here stays identical to the reference.

Final check before answering: the image must still be a 2 x 3 grid of six distinct views (left side / front / right side / rear / top / underside) at 3:2 aspect ratio.
```

## NB-04 — Balloon/short-body adult male, strict 6-view (v4, edit path + fallback)

**Output file:** `ref_NB04_balloon_male.jpeg`

**History:** v1 scratch-generated had a needle-like gonopodium. v3 edit/generate
got the layout and body right but the gonopodium was still a thin pale ribbon.
v4 keeps the current 2×3 male sheet and replaces the gonopodium with a
thick-based one modelled on the accepted normal male NB-02.

**Attachments (both paths):**
1. the current NB-04 balloon male sheet (for layout/body edit base);
2. `ref_NB02_normal_male.jpeg` — **gonopodium shape-reference only** (not body
   shape, not colour, not layout).

### Hard acceptance checklist

- [ ] exact **2 rows × 3 columns** grid, same **3:2** canvas aspect ratio, same
      panel positions, scale and margins as the current NB-04;
- [ ] all six views preserved: top row left side / front / right side; bottom
      row rear / top / underside — no duplicate side view, rear present;
- [ ] balloon/short-body male, torso slightly slimmer/flatter than before, no
      gravid belly; NOT normal-body, NOT pufferfish;
- [ ] no female triangular anal fan;
- [ ] **thick-based gonopodium** in both side views and the underside view:
      broad fleshy base (at least as deep as a female anal-fin base, about 1/5
      of body depth), 6–8 visible fin rays with pale translucent membrane and a
      darker core, smoothly tapered rounded tip, **18–22% of standard length**,
      attached at the vent and pointing backward along the belly;
- [ ] NOT a thread, wire, needle, hair, lone ray, loose feather or transparent
      strip; not floating;
- [ ] short round tail, neutral short dorsal only slightly larger than the
      female's (no sailfin/lyre/veil/butterfly);
- [ ] neutral silver-gray, dark eye, background #f2f2f2, no text/labels.

```text
Edit this reference sheet in place. This is a targeted retouch, NOT a redesign.

LAYOUT IS FIXED — do not rearrange anything:
- The output MUST keep the exact same 2-rows x 3-columns grid, the same 3:2 canvas aspect ratio, the same panel positions, scale, margins and camera angles as the attached balloon male image.
- Do not put the six fish in one horizontal row. Do not crop, widen or resize the canvas. Keep the image 3:2 landscape.
- Top row, left to right: LEFT SIDE view (head pointing right), FRONT view, RIGHT SIDE view (head pointing left).
- Bottom row, left to right: REAR view (camera behind the tail looking forward; tail foreshortened; head hidden), TOP view (fish vertical, head at top), UNDERSIDE view (fish vertical, head at top, pale belly).
- Do NOT add, remove, duplicate or swap panels.

Keep the same adult male balloon / short-body molly, same head, mouth, dark eye, gill cover, neutral silver-gray colour, scales, round tail, dorsal, pelvic and pectoral fins, same pose and scale. Make only these two corrections:

1. GONOPODIUM — replace the current thin, pale, ribbon-like gonopodium with a proper thick-based male gonopodium. Use the attached normal male molly sheet ONLY as the shape and proportion model for the gonopodium. In both side views and the underside view: its base at the vent must be broad and fleshy — at least as deep as the base of a female anal fin and about one-fifth of the body depth — with 6 to 8 clearly visible fine fin rays, a pale translucent membrane and a darker central core. It points backward along the belly and tapers smoothly to a rounded tip; total length about 18-22% of the fish's standard length. The base must attach to the vent and blend into the belly. It must NOT be a thin thread, wire, needle, hair, lone ray, loose feather or transparent strip. It should read as the female's anal fin thickened and pulled back into a rod. Remove the current long thin blade completely.

2. BODY — make the torso slightly slimmer and flatter than it is now: reduce body depth by about 5-8% and straighten the lower belly line a little, while keeping the balloon / short-body silhouette clearly (do not elongate into a normal molly, do not turn it into a pufferfish).

No female triangular anal fin. In the FRONT view a small tapered gonopodium tip may be visible between the pelvic fins. In the TOP view keep only a subtle rounded contour of the gonopodium along the belly edge, not a sideways fin. Keep the plain #f2f2f2 background, soft even light, no text, labels, numbers or watermarks. Everything not mentioned here stays identical to the reference.

Final check before answering: the image must still be a 2 x 3 grid of six distinct views (left side / front / right side / rear / top / underside) at 3:2 aspect ratio, with a clearly thick-based, rayed gonopodium.
```

### Path B — fallback if edits are ignored

If the edit returns the same image or breaks the layout, generate from scratch in
a new chat. Attach the accepted NB-03 balloon female sheet **only** for the
balloon fish line/style, and the accepted NB-02 normal male sheet **only** as
the gonopodium shape template.

```text
Use the attached balloon female molly sheet ONLY as a reference for the fish line, balloon proportions, neutral silver-gray rendering style and six-view layout. Use the attached normal-body male molly sheet ONLY as the shape and proportion model for the male gonopodium. Generate a NEW adult male balloon / short-body molly — do not copy the female, do not return the female image unchanged, and do not keep the female's rounded belly or anal fan.

Create a professional scientific fish turnaround reference sheet of one adult male balloon / short-body molly.

FISH IDENTITY — identical in every panel:
- adult male balloon / short-body: shortened spine, deep rounded torso, slightly slimmer/flatter than the female with a straighter lower belly line, no gravid belly; head, mouth, dark eye, gill cover and fins clearly molly-like (NOT a pufferfish, NOT a disc fish).
- GONOPODIUM clearly visible in both side views and the underside view: a thick-based, fleshy copulatory rod (the anal fin modified) starting at the vent just behind the pelvic fins, pointing backward along the belly and ending before the tail base. The base is at least as deep as the base of a female anal fin and about one-fifth of the body depth, with 6-8 visible fine fin rays, pale translucent membrane and a darker core. It tapers smoothly to a rounded tip and is about 18-22% of the fish's standard length. It must NOT look like a needle, wire, hair, lone ray, loose feather, transparent strip or floating sliver. Model its shape on the gonopodium in the attached normal male sheet. No female triangular anal fan.
- clean neutral wild-type silver-gray with fine scale rows and cool silvery sheen, no warm yellow/olive/beige cast; NO spots, NO patches, NO yellow/orange/red pigment; dark round eye.
- neutral short rounded tail; neutral short dorsal fin, only slightly larger than the female's, still short-fin (not sailfin, not long/veil); small pale pectoral and pelvic fins; no long fins.

STRICT 6-VIEW ORTHOGRAPHIC LAYOUT — must be exactly 2 rows x 3 columns and 3:2 landscape:
TOP ROW left to right: LEFT SIDE view (head pointing right), FRONT view (camera directly in front of the mouth, symmetric), RIGHT SIDE view (head pointing left).
BOTTOM ROW left to right: REAR view (camera directly behind the tail looking forward; tail fin foreshortened toward the viewer; compact oval body; dorsal ridge at top; head hidden), TOP view (fish vertical, head at TOP, dorsal ridge centered, slight contour of the gonopodium along the belly edge), UNDERSIDE view (fish vertical, head at TOP; pale belly; gonopodium clearly visible running backward from the vent along the center line).
Do not put the fish in one row. Do not duplicate the top view. Do not replace the rear view with a side view.

STYLE: exact orthographic projection, no 3/4 angles, no tilt; flat even shadowless studio light; plain uniform #f2f2f2 background, no gradient, shadows, reflections, tank, plants or extra fish; 3:2 landscape, highest resolution, sharp scales and fin rays; no text, labels, numbers, arrows, watermarks, logos or borders.

Do not include: female body, gravid belly, female anal fan, missing/thin/detached gonopodium, normal elongated body, pufferfish shape, spots, patches, yellow/orange/red pigment, sailfin, veil, lyre, butterfly, long fins, extra fish, labels, watermark.
```

## NB-05 — Age stages: fry, juvenile, subadult, adult

**Output file:** `ref_NB05_age_stages.png`
**Attachment:** `ref_NB01_normal_female.jpeg` for fish line and rendering style only.

```text
Use the attached adult female normal-body molly sheet ONLY as a reference for the fish line and rendering style. Generate the same wild-type silver-gray normal-body molly line at four age stages.

Create a clean age-stage reference sheet: 4 columns x 3 rows, 3:2 landscape, plain uniform light neutral gray background exactly #f2f2f2, even shadowless studio light, no text/labels/numbers/watermarks, no extra fish, no tank, no plants.

COLUMNS left to right = ages:
1. FRY, about 4 days old — tiny mostly translucent pale body, no dark pigment or pattern yet, very large head and very large dark eye relative to the body, tiny short fins and short round tail.
2. JUVENILE, about 14 days old — pale silver body, faint silvery sheen starting, dark eye, no spots or pattern, fins larger but still short; normal elongated molly proportions.
3. SUBADULT, about 24 days old — silver-gray body, fins nearly adult shape, coloration still slightly paler/incomplete compared with adult, no spots or pattern; normal elongated body.
4. ADULT, about 45 days old — full wild-type silver-gray coloration, full normal adult female fins, dark eye, normal elongated body, no spots or pattern.

ROWS in every column, top to bottom:
- TOP: side view, fish horizontal, head pointing RIGHT, orthographic.
- MIDDLE: front view, camera directly in front of the mouth looking back along the body axis, symmetric.
- BOTTOM: top view, camera directly above, fish vertical with head at TOP and tail at BOTTOM, dorsal ridge on the center line.

Use the SAME magnification in all 12 panels so the fry is smallest and the adult is largest; each fish is whole and fully inside its panel. Keep the same proportions and fish-line identity across all stages; all stages are normal-body (not balloon). Exact orthographic views, no 3/4 angles, no tilted fish.

The final image must be a 3:2 landscape sheet with exactly 4 columns and 3 rows (12 panels). Do not merge panels, do not put the stages in one row, and do not change the column order (fry, juvenile, subadult, adult). Before answering, check that all 12 panels are present, in the correct order, and that the fish are whole inside each panel.
```

## NB-06 — Sailfin/high dorsal study

**Output file:** `ref_NB06_sailfin_dorsal.png`
**Attachment:** `ref_NB02_normal_male.jpeg` for body/style reference only.
Optional: a real sailfin molly photo for dorsal fin shape. The tall dorsal shape
must come from this prompt.

```text
Use the attached normal-body molly male sheet ONLY as a reference for body line, face and rendering style. Create a fin study sheet of adult sailfin/high-fin mollies with plain neutral silver-gray bodies, dark round eyes, NO black spots or patches, neutral short rounded tail fins and neutral short pectoral fins.

2 rows x 4 columns, 3:2 landscape, plain uniform light neutral gray background exactly #f2f2f2, even shadowless studio light, no text/labels/numbers/watermarks, no extra fish, no tank, no plants:
TOP ROW — normal elongated body:
1. adult male side view, head pointing RIGHT, giant tall sail dorsal fin fully erected high and broad, with long rays and a fan/sail profile.
2. the same adult male side view, head pointing RIGHT, the same dorsal fin folded down flat against the back.
3. adult female side view, head pointing RIGHT, natural smaller sailfin dorsal fin (clearly shorter than the male's full sail).
4. adult male FRONT view, camera in front of the mouth, dorsal fin fully raised, showing its height and width symmetrically.
BOTTOM ROW — balloon/short-body morph:
5. adult male balloon side view, head pointing RIGHT, giant tall sail dorsal fin fully erected high and broad.
6. the same balloon male side view, head pointing RIGHT, dorsal fin folded down flat.
7. adult female balloon side view, head pointing RIGHT, natural smaller sailfin dorsal fin.
8. adult male balloon TOP view, fish vertical with head at TOP, dorsal fin raised, showing the sail width and its long attachment along the back ridge.

All panels orthographic, no 3/4 angles; whole fish inside each panel with margins; same fish identity across panels, normal-body males in all top-row male panels, balloon males in the bottom-row male panels. The dorsal fin must clearly originate along the back ridge and be much taller than the neutral short dorsal fin; no long tail, no lyre, no veil, no spots.

The final image must be a 3:2 landscape sheet with exactly 2 rows x 4 columns (8 panels): top row normal elongated body, bottom row balloon / short body. Do not merge panels, do not swap rows, and do not add extra fish. Before answering, check that all 8 panels are present in the correct order, that the raised dorsal is clearly a tall sail in panels 1, 4, 5 and 8, folded in panels 2 and 6, and smaller in the female panels 3 and 7, and that there are no text labels or numbers.
```

## NB-07 — Tail shapes: round, lyre, veil, butterfly (v6, copy the open-V veil construction)

**Output file:** `ref_NB07_tail_shapes.png`

**Why v6:** v5 fixed the veil column (column 3) but lyre (column 2) and
butterfly (column 4) still have a filled membrane/triangle between their tail
lobes in the top view. The real top-view photos all show a thin, open, forked
tail — the gap between the two streamers is empty background. v6 makes the
already-correct veil column the in-sheet model for columns 2 and 4, and attaches
a photo collage showing the target.

**Attachments:**
1. current NB-07 v5 sheet (`candidate_NB07_v5_edit.jpeg`) — edit base;
2. `tail_topview_reference_collage_2x2.png` — real top-view tails (white molly,
   yellow long-fins, pond fish) plus the already-correct veil tail crop. Use
   **only** for the thin forked tail shape; ignore colours, backgrounds,
   watermarks and anything else.

### Hard acceptance checklist

- [ ] exact 2×4 layout, 3:2; top row unchanged; columns 1 and 3 of the bottom row
      unchanged;
- [ ] columns 2 and 4 bottom-row tails now use the **same open-V two-streamer
      construction as column 3**: two separated thin curved streamers, the gap
      between them is plain background (#f2f2f2), not translucent fin;
- [ ] no membrane / webbing / filled triangle / fan between the two lobes;
      only a small membrane at the tail-base junction;
- [ ] each streamer has a narrow rayed fin strip, thicker near base, tapering,
      gently curved — not hair-thin, not stiff;
- [ ] column 2 pair a little shorter/narrower than veil; column 4 pair set a
      little wider than lyre but still narrow;
- [ ] no extra lateral fins at the tail base; neutral silver, #f2f2f2, no text.

```text
Edit this reference sheet in place. This is a targeted retouch, NOT a redesign.

LAYOUT IS FIXED:
- Keep the exact 2-rows x 4-columns grid, the 3:2 canvas aspect ratio, the same panel positions, scale, margins and camera angles as the attached sheet.
- Top row = side views; bottom row = top views of the same four fish. Columns left to right are ROUND, LYRE, VEIL, BUTTERFLY.
- Do not put the fish in one row. Do not crop, widen or resize the canvas. Do not swap columns. Do not add, remove or duplicate panels.

Keep the top-row side views EXACTLY as they are. Keep all four bottom-row bodies, heads, eyes, scales, colours, pectoral fins and dorsal ridge as they are. Keep bottom-row column 1 (round) and column 3 (veil) EXACTLY as they are.

Fix ONLY the tails in bottom-row columns 2 (LYRE) and 4 (BUTTERFLY). Copy the construction already used by the veil tail in bottom-row column 3 of this same sheet: TWO separate, gently curved, narrow streamers forming an OPEN V, with the space between them showing the plain #f2f2f2 background. Delete completely the translucent membrane / webbing / filled triangle that currently fills the space between the two lobes in columns 2 and 4. Only a tiny membrane at the tail-base junction is allowed.

The attached photo collage shows real fish seen from above. In all of them the tail is a thin, flexible, narrow fork: two slender streamers with an empty gap between them. Use it ONLY for that tail shape; ignore the colours, backgrounds, reflections, watermarks and species of the photos.

For column 2 (LYRE): make the pair of streamers a little shorter and narrower than the veil pair. For column 4 (BUTTERFLY): make the pair a little wider apart than the lyre pair, but still a narrow open V. Each streamer must start at the tail base, curve gently backward, taper smoothly to a fine tip, and have a narrow rayed fin-strip appearance — not a hair, thread or antenna. The lengths should stay consistent with the side-view tails of the same fish.

Remove any extra small fins near the tail base in all bottom-row panels (especially column 3). In a top view only the small pectoral fins at the sides, the dorsal ridge along the center line and the forked tail streamers should be visible.

Keep the plain #f2f2f2 background, soft even studio light, sharp fin rays, no text, labels, numbers or watermarks. Everything not mentioned here stays identical to the attached sheet.

Final check before answering: 2 rows x 4 columns at 3:2; top row unchanged; column 1 and column 3 bottom unchanged; columns 2 and 4 bottom tails are open-V two-streamer shapes with pure background between the lobes and no membrane/fan fill; no extra fins; no text.
```

### Fallback — regenerate from scratch

Attach `ref_NB02_normal_male.jpeg` (body/style only) and
`tail_topview_reference_collage_2x2.png` (top-view forked streamer shape only).

```text
Use the attached neutral molly male sheet ONLY as a reference for body line and rendering style. Use the attached top-view photo collage ONLY as a reference for how a fish tail looks from above: a thin, narrow, open fork made of two long slender streamers, the gap between them empty, no fan or membrane fill. Ignore the colours, backgrounds, watermarks and species in the photos.

Create a tail-shape study sheet with four adult male normal-body neutral silver-gray mollies, plain bodies with NO spots or patches, dark round eyes, same neutral short dorsal fin, same short pectoral, pelvic and anal fins, same face, same body, same orthographic scale, arranged in 2 rows x 4 columns.

Only the caudal (tail) fin differs between the four columns. All other fins stay neutral and short.

COLUMNS left to right = tail types (side view):
1. ROUND tail — short rounded fan.
2. LYRE tail — elongated upper and lower caudal rays forming a deep forked crescent.
3. VEIL tail — one huge broad flowing veil fan.
4. BUTTERFLY tail — very wide symmetrical fan with slightly pointed/trailing lobes.

ROWS:
TOP ROW — side views: fish horizontal, head pointing RIGHT, whole tail fully spread and inside the panel.
BOTTOM ROW — top views of the SAME four fish: fish vertical, head at TOP, tail at BOTTOM. Draw each caudal fin from above as a narrow, thin, open fork made of two separate curved streamers, with the space between them empty background (not filled with membrane/fin). Veil longest, lyre shorter/narrower, butterfly slightly wider but still narrow; for round use a short narrow single tail with no fork. Each streamer is a narrow rayed strip, thicker at the base and tapering to a fine tip. No extra lateral fins near the tail base; only pectoral fins at the sides, dorsal ridge and the tail streamers.

Plain uniform light neutral gray background exactly #f2f2f2, even shadowless studio light, 3:2 landscape, sharp fin rays, whole fish inside each panel, no text/labels/numbers/watermarks, no extra fish, no tank, no plants. Exact orthographic views, no 3/4 angles, no tilted fish.

The final image must be a 3:2 landscape sheet with exactly 2 rows x 4 columns (8 panels): top row side views, bottom row top views of the same four fish. Check: four side tails distinct; every long-tailed top view is an open two-streamer fork with background showing between the streamers; round short/no fork; no extra fins; no text.
```

## NB-08 — Longfin / butterfly pectoral fins (v2, only pectorals long)

**Output file:** `ref_NB08_pectoral_longfin.png`

**Why v2:** v1 made the pectoral fins long correctly, but the **pelvic fins also
became long** — very visible in the front views (panels 4 and 7) as two long fins
hanging down from the belly. In this study only the paired pectoral fins may be
long; dorsal, tail, anal, pelvic and gonopodium stay short/neutral.

**Attachment:** `candidate_NB08_iter1.jpeg` — the current NB-08 sheet, edit it in
place.

### Hard acceptance checklist

- [ ] exact 2×4 layout, 3:2, rows/panels/bodies/heads/colours unchanged;
- [ ] **only the paired pectoral fins are long** — attached on the left and right
      sides just behind the gill covers;
- [ ] front views (4 and 7): the two long fins hanging down from the belly are
      gone/shortened to small short pelvic fins; the only large fins are the two
      pectoral wings spread at the sides;
- [ ] side views: no elongated pelvic/anal fin; dorsal short, tail short round,
      anal small;
- [ ] folded-back pectoral fins in panels 2 and 6 stay;
- [ ] top view: large pectoral fans stay, tail stays edge-on narrow;
- [ ] silver plain, #f2f2f2, no labels.

```text
Edit this reference sheet in place. This is a targeted retouch, NOT a redesign.

LAYOUT IS FIXED:
- Keep the exact 2-rows x 4-columns grid, the 3:2 canvas aspect ratio, the same panel positions, scale, margins and camera angles as the attached sheet.
- Top row = side views and front view of normal-body fish; bottom row = balloon / short-body fish. Columns left to right follow the attached sequence.
- Do not put the fish in one row. Do not crop, widen or resize the canvas. Do not swap panels. Do not add, remove or duplicate panels.

Keep the four fish bodies, heads, eyes, gill covers, scales, neutral silver-gray colour, neutral short round tails, neutral short dorsal fins and the plain #f2f2f2 background exactly as they are. Fix ONLY the fin anatomy:

1. The ONLY large, long, flowing fins in this sheet are the paired PECTORAL fins (sirip dada), one on each side, attached just behind the gill covers on the flanks. Keep them long and fan-like, spread wide in panels 1, 3, 4, 5, 7 and 8 and folded back in panels 2 and 6, as in the attached sheet.

2. REMOVE the two long fins that hang down from the belly in the front views (panels 4 and 7). Those are pelvic fins (sirip perut) and must be SMALL and SHORT, not long. Replace them with short, small pelvic fins under the belly — or remove them if they are hidden. In the side views (panels 1, 2, 3, 5, 6), shorten any elongated pelvic or anal fin so that only the pectoral fins are long; all other fins must be neutral and short. There must be no extra long fin under the belly behind the pectoral fin.

3. The pectoral fins must attach at the side of the body just behind the gill cover, not under the belly. Their base should start high on the flank behind the gill cover and then sweep backward and downward as a long flowing fan.

4. In the top view (panel 8), keep the two large pectoral fans spreading outward and backward; the caudal fin must remain a thin edge-on line and the dorsal fin a centerline ridge.

Keep the plain #f2f2f2 background, soft even studio light, sharp fin rays, no text, labels, numbers or watermarks. Everything not mentioned here stays identical to the attached sheet.

Final check before answering: 2 rows x 4 columns at 3:2; only the paired pectoral fins are long; panels 4 and 7 have no long downward fins; pelvic fins are short; pectoral base is just behind the gill cover; folded pectorals remain in panels 2 and 6; top-view tail is edge-on; no text.
```

### Fallback — regenerate from scratch

Attach `ref_NB02_normal_male.jpeg` for body/style only.

```text
Use the attached normal-body molly male sheet ONLY as a reference for body line, face and rendering style. Create a fin study sheet showing adult mollies with long, wide, flowing PECTORAL fins (sirip dada) that spread like fans or butterfly wings from just behind the gill covers. Neutral silver-gray plain bodies, NO spots or patches, dark round eyes, neutral short round tail fins, neutral short dorsal fins, neutral short anal and pelvic fins.

Only the paired pectoral fins are long. The dorsal, tail, anal and pelvic fins stay short and neutral in every panel; do not elongate the pelvic fins.

2 rows x 4 columns, 3:2 landscape, plain uniform light neutral gray background exactly #f2f2f2, even shadowless studio light, no text/labels/numbers/watermarks, no extra fish, no tank, no plants:
TOP ROW — normal elongated body:
1. adult male side view, head pointing RIGHT, both pectoral fins spread wide and flowing like fans, much longer than normal mollies' pectoral fins.
2. the same adult male side view, head pointing RIGHT, pectoral fins folded back along the flank, showing their long length.
3. adult female side view, head pointing RIGHT, the same long fan-like pectoral fins spread wide.
4. adult male FRONT view, camera in front of the mouth, both pectoral fins spread wide symmetrically like wings; pelvic fins are small and short; no long downward fins under the belly.
BOTTOM ROW — balloon/short-body morph:
5. adult male balloon side view, head pointing RIGHT, long fan-like pectoral fins spread wide.
6. the same balloon male side view, head pointing RIGHT, pectoral fins folded back.
7. adult male balloon FRONT view, pectoral fins spread wide symmetrically like wings; pelvic fins small and short; no long downward fins under the belly.
8. adult male balloon TOP view, fish vertical with head at TOP, both pectoral fins extending outward and backward like fans; caudal fin edge-on thin.

Each pectoral fin attaches at the side just behind the gill cover and is a fish fin with visible rays; the body remains a molly (not a bird, not a butterfly, not a disc fish). Exact orthographic views, no 3/4 angles, no tilted fish; whole fish inside each panel with margins.

The final image must be a 3:2 landscape sheet with exactly 2 rows x 4 columns (8 panels). Do not merge panels, do not swap rows, and do not add extra fish. Before answering check: exactly two long pectoral fins per fish; all other fins short; no long pelvic fins in the front views; pectoral base behind the gill cover; top-view tail edge-on; no text labels or numbers.
```

## NB-09 — Eye colour close-ups

**Output file:** `ref_NB09_eye_colours.png`
**Attachment:** `ref_NB01_normal_female.jpeg` or `ref_NB02_normal_male.jpeg`
for head/rendering style only.

```text
Use the attached molly sheet ONLY as a reference for head shape and rendering style. Create a close-up eye-colour reference sheet with 4 panels in one horizontal row, 3:2 landscape, plain uniform light neutral gray background exactly #f2f2f2, even shadowless studio light, sharp macro focus, no text/labels/numbers/watermarks, no extra fish, no tank, no plants.

Each panel shows a side close-up of a molly head from the gill cover forward, facing RIGHT, the same scale and crop and the same neutral silver-gray body with no black spots or patches:
1. DARK eye — near-black iris with a small glossy highlight, dark pupil; neutral silver-gray head.
2. RUBY eye — deep ruby-red/pink iris with a glossy highlight, dark pupil; pale golden-white head with no black pigment.
3. AMBER eye — warm golden-amber iris with a glossy highlight, dark pupil; neutral silver-gray head.
4. BLUE DIAMOND eye — bright iridescent blue iris with a faceted diamond-like gradient and a dark pupil; neutral silver-gray head.

Keep eye size, placement, mouth, gill cover and head scales identical and biologically plausible in all four panels. No labels, no arrows, no colour names in the image.

The final image must be a 3:2 landscape sheet with exactly 4 equal panels in one horizontal row, the same head scale and crop in each. Before answering, check that the four irises are clearly distinct — near-black, deep ruby, warm amber, bright blue diamond — that the ruby-eye fish alone has a pale golden-white head with no black pigment, that the other three heads are neutral silver-gray, and that there is no text, label or arrow.
```

## NB-10 — Colour sheet 1: classic colour lines

**Output file:** `ref_NB10_colours_classic.png`
**Attachment:** optional `ref_NB03_balloon_female.jpeg` for balloon style only;
ignore its plain silver colour where it conflicts with this prompt.

```text
Use the attached balloon female molly sheet ONLY as a reference for the balloon body shape, proportions and rendering style; ignore its plain silver colour where it conflicts with this prompt.

Create a clean colour reference sheet of six adult FEMALE balloon / short-body mollies (no gonopodium), all with the same short-body silhouette, the same neutral short round tail fin, the same short dorsal fin, the same short pectoral, pelvic and anal fins, the same side-view pose, facing RIGHT, the same scale and the same lighting. 2 rows x 3 columns, 3:2 landscape, exact orthographic side views, plain uniform light neutral gray background exactly #f2f2f2, even shadowless studio light, no text/labels/numbers/watermarks, no extra fish, no tank, no plants, no shadows.

Order, left to right, top row then bottom row:
1. SILVER BALLOON — clean metallic silver-gray body, dark eye, no spots, no patches.
2. PLATINUM BALLOON — bright white-silver satin body, clean, dark eye, no spots, no patches.
3. BLACK BALLOON — solid jet-black body, dark eye, no white patches.
4. GOLDEN BALLOON — rich golden-yellow body, dark eye, no black spots.
5. SUNKIST BALLOON — bright orange-gold body, dark eye, no black spots.
6. LEMON HEAD BALLOON — lemon-yellow body with a deeper yellow-orange head/face, dark eye, no black spots.

All fish have crisp scales and fin rays, clear dark eyes, semi-realistic tropical fish anatomy; no long or veil tails. No text, labels, numbers, watermarks, extra fish, tank, plants or shadows.

The final image must be a 3:2 landscape sheet with exactly 2 rows x 3 columns (6 panels), all adult females with short round tails and short dorsal fins. Before answering, check, in order: silver, platinum (bright white-silver, not plain gray), black (solid jet-black), golden, sunkist (orange-gold), lemon head (lemon body with deeper yellow-orange head). No fish may have spots, patches, a gonopodium or long fins. There must be no text, label or watermark.
```

## NB-11 — Colour sheet 2: dalmatian, marble, calico, tiger, leopard, zebra (v2, fix leopard & zebra)

**Output file:** `ref_NB11_colours_patterns.png`

**Why v2:** the first sheet is good for dalmatian / marble / calico / calico
tiger, but the leopard and zebra cells look like **guppy** patterns. Real
leopard mollies are golden/orange with irregular black blotches/spots (no
rosette rings), and real zebra mollies are white/silver with bold, irregular
black vertical bars (not thin, evenly spaced guppy stripes). See the attached
real-photo collage and the sources below.

**Attachments:**
1. current NB-11 sheet (`candidate_NB11_iter1.jpeg`) — edit base;
2. `leopard_zebra_reference_collage.png` — real leopard/zebra molly photos for
   pattern structure only; ignore backgrounds, containers, lighting, fins,
   captions and watermarks.

### Hard acceptance checklist

- [ ] exact 2×3 layout, 3:2; all bodies, poses, lighting, balloon shape and the
      other four cells (dalmatian, marble, calico, calico tiger) unchanged;
- [ ] **Leopard** (row 2 middle): golden/orange-gold body with irregular solid
      black blotches and spots of mixed sizes; no hollow rosettes, no ringed
      spots, no fine regular guppy leopard pattern, no stripes;
- [ ] **Zebra** (row 2 right): white-silver to light silver body with **bold,
      irregular black vertical bars** — bars vary in width, ragged/broken edges,
      some merge/split; no thin straight evenly spaced guppy stripes; no orange
      patches;
- [ ] both remain adult female balloon mollies with short round tails, short
      dorsal, no gonopodium; dark eye; #f2f2f2 background; no text/labels.

```text
Edit this reference sheet in place. This is a targeted retouch, NOT a redesign.

LAYOUT IS FIXED:
- Keep the exact 2-rows x 3-columns grid, the 3:2 canvas aspect ratio, the same panel positions, scale, margins and camera angles as the attached sheet.
- Keep the six adult female balloon fish bodies, heads, eyes, scales, balloon silhouette, neutral short round tails, short dorsal fins and pectoral/pelvic/anal fins exactly as they are.
- Do not put the fish in one row. Do not crop, widen or resize the canvas. Do not swap panels. Do not add, remove or duplicate panels.

Keep rows and cells 1, 2, 3 (dalmatian, marble, calico) and cell 4 (calico tiger) exactly as they are. Change ONLY the pattern on cell 5 (LEOPARD, row 2 middle) and cell 6 (ZEBRA, row 2 right).

Use the attached photos ONLY as pattern reference for these two cells; ignore their backgrounds, tank/boxes, lighting, captions, watermarks, fin shapes and long fins.

LEOPARD (row 2, middle): golden to orange-gold body with irregular SOLID black blotches and spots of mixed sizes, scattered asymmetrically. Some large blotches, some small dots; edges irregular. This is a molly leopard pattern (black blotching on a golden base) — NOT a fine regular guppy leopard pattern. Remove the hollow rosettes/rings and the evenly repeated small spots currently in this cell. No stripes, no white patches. Keep the dark eye and the same short fins.

ZEBRA (row 2, right): white-silver to light silver-gray body with BOLD black vertical bars. The bars are thick, vary in width, have wavy/ragged or broken edges, and some merge or split into blotches; clear white/silver gaps remain between them. Bars may continue onto the fins but the fins stay short. Remove the thin, perfectly straight, evenly spaced guppy-like stripes currently in this cell. No orange or yellow patches, no separate spots. Keep the dark eye and the same short fins.

Keep the plain #f2f2f2 background, soft even studio light, sharp scales and fin rays, no text, labels, numbers or watermarks. Everything not mentioned here stays identical to the attached sheet.

Final check before answering: 2 rows x 3 columns at 3:2; the other four cells unchanged; leopard shows irregular black blotches on gold/orange with no rings or thin stripes; zebra shows bold irregular black vertical bars on white/silver with no thin guppy stripes; both female balloon fish; no text.
```

### Sources for the pattern correction

- [Garnelio — Molly leopard (Poecilia sphenops), yellow-black colour form](https://www.garnelio.de/en/molly-leopard-poecilia-sphenops)
- [Molly Jaya — Molly Balon Zebra Lyretail (black-white zebra banding)](https://mollyjaya.id/product/molly-balon-zebra-lyretail-ekor-cawang/)
- [AquaFindr — Captive-Bred Zebra Molly (zebra striping)](https://aquafindr.com/store/kae-s-fish/product/captive-bred-zebra-molly-about-1-2-inch-single-fish/)
- [Superkoin — Molly Zebra Balon (vertical black-white barring)](https://blog.superkoinusantara.com/jual-ikan-molly-zebra-balon/)

## NB-12 — Colour sheet 3: sakura, golden panda, ninja, blue electric, albino, creamsicle

**Output file:** `ref_NB12_colours_special.png`
**Attachment:** `ref_NB10_colours_classic.jpeg` — body shape, pose, scale,
lighting and 2×3 layout only; do not copy its plain colours.

```text
Use the attached classic colour sheet ONLY as a reference for the balloon body shape, proportions, pose, scale, lighting and 2×3 layout; do not copy its plain colours.

Create a clean colour reference sheet of six adult FEMALE balloon / short-body mollies (no gonopodium), all with the same short-body silhouette, same neutral short round tail fin, same neutral short dorsal fin, same short pectoral, pelvic and anal fins, same side-view pose facing RIGHT, same scale and lighting.

2 rows x 3 columns, 3:2 landscape, exact orthographic side views, plain uniform light neutral gray background exactly #f2f2f2, even shadowless studio light, sharp scales and fin rays, no text/labels/numbers/watermarks, no extra fish, no tank, no plants, no shadows.

Order, left to right, top row then bottom row:
1. SAKURA BALLOON — white/silver body with soft orange-red/pink blush patches, no heavy black; dark eye.
2. GOLDEN PANDA BALLOON — bold white, solid black and golden-yellow patches covering the body; dark eye.
3. NINJA BALLOON — deep blue-black/charcoal body with a subtle blue metallic sheen, dark eye, no white patches.
4. BLUE ELECTRIC BALLOON — bright electric blue/silver metallic iridescent body, no black spots, no patches, dark eye.
5. ALBINO BALLOON — pale golden-white body, no black pigment anywhere, ruby-red eye.
6. CREAMSICLE BALLOON — cream-white body with bright orange patches, dark eye, no black spots.

All six have short round tails and short dorsal fins; no long or veil tails. No text, labels, numbers, watermarks, extra fish, tank, plants or shadows.

The final image must be a 3:2 landscape sheet with exactly 2 rows x 3 columns (6 panels), all adult females. Before answering, check in order: sakura (white/silver with soft orange-red blush, no heavy black), golden panda (bold white + solid black + golden-yellow patches), ninja (deep blue-black/charcoal with subtle blue sheen), blue electric (bright electric blue/silver metallic, no spots/patches), albino (pale golden-white with no black pigment and a ruby-red eye), creamsicle (cream-white with bright orange patches, no black spots). No gonopodium, no long fins, no text.
```

## NB-13 — Colour + fin/eye combinations (v2, accepted references)

**Output file:** `ref_NB13_colours_fins_eyes.png`

**Why v2:** replace the old yellow-style and spotted reference sheets with the
accepted sheets — NB-12 for balloon body/pose/layout and NB-07 for the lyre-tail
shape — so colours and fins stay consistent with the rest of the reference set.

**Attachments:**
1. `ref_NB12_colours_special.jpeg` — balloon body shape, pose, scale, lighting
   and 2×3 layout only; do not copy its specific colours/patterns;
2. `ref_NB07_tail_shapes.jpeg` — lyre tail shape only (the side-view lyre in
   the second column of its top row); ignore its body, colours and layout.

### Hard acceptance checklist

- [ ] exact 2×3 layout, 3:2; all adult female balloon fish, same silhouette,
      same side-view pose facing RIGHT, same scale/lighting;
- [ ] cells 2–6 have the **forked lyretail** from NB-07 (clear upper/lower
      elongated lobes, deep fork); cell 1 has a short round tail;
- [ ] cell 1 ruby-red eye; cell 2 bright blue diamond eye; cell 3 blue diamond
      eye + soft white/silver/orange-red blush; cell 4 dark eye + scattered
      black spots; cell 5 dark eye + white/black/gold patches; cell 6 dark eye
      + electric blue-silver metallic, no black spots;
- [ ] short dorsal (not sailfin); no veil/butterfly tails, no gonopodium;
      #f2f2f2 background; no text.

```text
Use the attached special-colour sheet ONLY as a reference for the balloon body shape, proportions, pose, scale, lighting and 2×3 layout; do not copy its specific colours/patterns. Use the attached tail-shape sheet ONLY as a reference for the forked lyretail shape (the side-view lyre in the second column of its top row); ignore its body, colours and layout.

Create a clean colour + fin/eye combination reference sheet of six adult FEMALE balloon / short-body mollies (no gonopodium), all with the same short-body silhouette and same side-view pose facing RIGHT, same scale and lighting.

2 rows x 3 columns, 3:2 landscape, exact orthographic side views, plain uniform light neutral gray background exactly #f2f2f2, even shadowless studio light, sharp scales and fin rays, no text/labels/numbers/watermarks, no extra fish, no tank, no plants, no shadows.

Order, left to right, top row then bottom row:
1. RED EYE PLATINUM BALLOON ROUNDTAIL — bright white-silver body, ruby-red eyes, short round tail.
2. BLUE EYES PLATINUM BALLOON LYRETRAIL — bright white-silver body, vivid blue diamond eyes, forked lyretail.
3. SAKURA BLUE DIAMOND EYE BALLOON LYRETRAIL — white-silver body with soft orange-red blush patches, blue diamond eyes, forked lyretail.
4. DALMATIAN BALLOON LYRETRAIL — silver body with scattered solid black spots, dark eye, forked lyretail.
5. GOLDEN PANDA BALLOON LYRETRAIL — bold white, black and golden-yellow patches, dark eye, forked lyretail.
6. BLUE ELECTRIC BALLOON LYRETRAIL — electric blue-silver metallic body, dark eye, forked lyretail, no black spots.

All six have a balloon short body and short dorsal fin (not sailfin). The lyretail is a clear forked tail with elongated upper and lower rays; no veil tail, no butterfly tail. No text, labels, numbers, watermarks, extra fish, tank, plants or shadows.

The final image must be a 3:2 landscape sheet with exactly 2 rows x 3 columns (6 panels), all adult females. Before answering, check in order: (1) ruby-red eyes + round tail, (2) blue diamond eyes + lyretail, (3) Sakura blush + blue diamond eyes + lyretail, (4) dalmatian spots + lyretail, (5) golden panda patches + lyretail, (6) blue electric metallic + lyretail. No gonopodium, no sailfin, no veil/butterfly tail, no text.
```

## Repair prompts (use before regenerating from scratch)

### If the bottom-left panel is another top/side view instead of a rear view

```text
Keep all fish, colours, panels and layout exactly as they are. Only replace the bottom-left panel with a true REAR view of the same fish: camera directly behind the tail looking forward toward the head; the tail fin points toward the camera and is centered and foreshortened; the body appears compact and oval with the dorsal ridge at the top and paired fins at the sides; the head is hidden behind the body. Do not draw a top view or a side view in that panel. Keep the plain #f2f2f2 background, same scale, orthographic projection, no text or labels.
```

### If the fish becomes balloon in a normal-body sheet

```text
Keep the layout, background, colours and views identical, but correct the body shape: normal elongated molly body, roughly 2.6 times longer than tall, gently rounded abdomen, not shortened and not balloon. Remove any pufferfish-like roundness. Do not change the neutral silver-gray colour, dark eye, short round tail or short dorsal fin. No text or labels.
```

### If labels, arrows, borders or text appear

```text
Remove every text label, number, arrow, title, watermark, logo, border and measurement line. Keep every fish, view, colour and layout exactly identical. Fill the freed space with the same plain #f2f2f2 background. No replacement text.
```

### If an attached reference's colour leaks into a neutral sheet

```text
Use the attached image only for anatomy, fin shape and rendering style. Ignore its colour and pattern. Recolour the fish to wild-type neutral silver-gray with dark eye and no spots, no patches, no yellow, no orange and no red, as described in the prompt. Keep the layout, views and background unchanged. No text or labels.
```
