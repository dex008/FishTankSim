# Molly coloration references (balloon-first)

Purpose: ground the hybrid molly palette/pattern work in real balloon molly
colour morphs. The same recipe parameters paint normal, juvenile and balloon
bodies; balloon is the reference because the approved hybrid kits are NB-03
balloon and NB-01 normal.

> These are **visual references only**. No source photo pixels were copied into
> the game textures. The photo board lives in scratch (`_molly_tmp/color_refs/`)
> and is not committed; game assets use the existing NB photo-detail maps and
> procedural recipe pigment.

## Sources

- [Molly Jaya — "25 Jenis Ikan Molly Balon Paling Cantik, Lengkap dengan Gambar!"](https://mollyjaya.id/jenis-ikan-molly-balon-2/)
  — Indonesian breeder gallery with large photos of platinum, gold, sunkist,
  dalmatian, calico, marble, sakura, red/lemon head, zebra, black, blue-electric,
  golden-tiger, tancho and more. Photos © Molly Jaya / credited photographers;
  used here only for colour/pattern study.
- [Molly Jaya — Molly product category](https://mollyjaya.id/product-category/ikan-molly/)
  and [other balloon-molly article](https://mollyjaya.id/jenis-ikan-molly-balon/)
  — additional photos and colour descriptions.
- [Tropical Fish & Aquariums — Balloon Molly: Appearance, Care & Genetics](https://tropicalfishandaquariums.com/livebearers/balloon-molly/)
  — independent overview of the trade colour groups: white/platinum, gold/
  yellow/orange (24K), black, dalmatian (black spots on white), marble/calico
  (black, orange, white patches), gold dust.
- [Wikimedia Commons — Django the fish.JPG](https://commons.wikimedia.org/wiki/File:Django_the_fish.JPG)
  — one openly licensed (CC BY-SA 3.0) balloon molly photo, useful as an
  independent neutral reference.

Reference board used during this pass (not committed): Molly Jaya gallery
selection with platinum, gold, sunkist, dalmatian, calico, marble, sakura,
red-head, lemon-head, zebra, black and blue-electric photos labelled.

## What the real references show

| Morph | Reference look | Recipe/shader implication |
|---|---|---|
| Silver / platinum | Pearl-white, not dark grey; pale lavender/cool sheen, darker back, glinting scales, clear fins | Raise the silver curve; cool pearl tint; bright belly, darker back; cool scale glints |
| Gold / 24K | Saturated yellow-gold to amber; fins follow the body hue | Strong, clean xanthophore yellow→orange; neutral-warm key light |
| Sunkist / orange | Vivid tangerine/orange body and fins | Deep orange end of the xanthophore ramp, no muddy grey mixing |
| Dalmatian | White/silver base with irregular black spots and speckles of varied sizes, also over fins | Warp the cell field, vary radius, add a finer speckle layer, increase density |
| Calico | Orange/gold and white patches with dark marks; warm translucent fins | Warm xanthophore patches, dark marks on top, piebald white patches |
| Marble | Large high-contrast black + pale white/greenish patches | Large melanin blot layer + white/gold patches |
| Sakura | White/pale body with soft orange/pink patches; warm fins | Red-leaning xanthophore + piebald; white body kept bright |
| Red head / lemon head | Strong saturated red-orange head cap over pale/silver or golden body | Stronger head-xanthophore boost and warm head hue; pale belly |
| Zebra | Bold, irregular black-and-white bands/blotches, also on fins | Lower-frequency, strongly warped bars with ragged edges |
| Black | Velvety black with a faint blue/teal sheen, not flat grey | Slight blue/teal dark sheen; bright specular highlights |
| Blue electric | Deep cobalt body with electric cyan scale glints, darker fins | Cobalt→cyan iridescent mix; cyan highlight tint |
| Golden tiger | Gold base with dense irregular black tiger/leopard marks | Same improved multi-size spot layer, strong xanthophore base |

## Colour pass implemented in the shader

File: `godot/shaders/molly_hybrid.gdshader`; preview lighting in
`godot/tools/molly_hybrid_preview.gd`, `molly_hybrid_hero.gd`,
`molly_hybrid_colors.gd`.

- Silver is now a nonlinear **wild-slate → pearl-platinum** curve
  (`smoothstep` on `uSilver`) with a lavender/cool pearl tint and brighter
  belly; the old single linear gradient made default silver tan/grey.
- Xanthophores use a saturated three-stop ramp:
  lemon-yellow → 24K gold/orange → sunkist/tangerine → red/pink. Head boost is
  stronger so red-head/lemon-head cases read on a pale or golden body.
- Blue uses cobalt → electric-cyan iridescence instead of a light pastel blue.
- Scale glints are tinted by the active pigment: cool pearl on silver/platinum,
  warm gold on xanthic fish, cyan on blue fish, muted on melanic fish.
- Dalmatian/tiger spots are no longer a regular dot grid: a warped cell field,
  rotated/varied radii, wobble and a second fine speckle layer produce irregular
  black marks over body and fins. Zebra bars are wider and more ragged.
- Horizontal detail shading was lifted slightly and the key/preview light is
  neutral-warm with a weaker cool fill; the earlier blue-washed preview made
  every colour look grey.

## Remaining colour issues

- Calico and marble are closer but still simpler than the photo references;
  larger, more irregular calico black blotches and a more greenish-marble
  second hue remain future work.
- Black is still hard to read on very dark backgrounds; in-game lighting and a
  lighter/dimmer tank background web configuration still matter.
- The old B1 runtime/shaders were not changed; this palette is the hybrid shader
  only.
- Reference photos vary in lighting, white balance and fish health; colours are
  calibrated as ranges/relationships, not sampled exact RGB.
