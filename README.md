# FishTankSim

An interactive freshwater aquarium prototype: a real-time 3D planted tank with
swimming fish, a small water-chemistry simulation, and a fullscreen idle mode
that works like a screensaver. Built with Three.js, no build step required.

![Tank setup: black sand, canister filter and DIY CO₂](screenshots/tank-aquascape.png)

![Scenery gallery](screenshots/scenery-gallery.png)

## Run it

Requirements: Node.js 18+ and a browser. Internet access is needed for the
Three.js CDN (unpkg) on first load.

```bash
npm start
# or: node server.js 8080
```

Then open **http://127.0.0.1:8080/**.

Controls:

- **Drag** to orbit, **scroll** to zoom
- **F** fullscreen
- **S** screensaver mode (UI hides; camera drifts slowly)
- Idle for 60 seconds to enter screensaver mode automatically
- Dashboard buttons: **Feed**, **Light**, **Filter**, **Aerator**, **CO₂**, **Fertilize**
- **Tank setup** panel (bottom-left): live selectors for **Substrate**, **Filter** and **CO₂ system**
- Deep links, e.g. `?substrate=black&filter=canister&co2=diy` (choices: `substrate=natural|white|black|soil|gravel`; `filter=hob|hobCanister|canister|filterBox|fishToilet`; `co2=none|diy|pressurized`)
- `?dist=3.4&pitch=0.10&yaw=0.55&still=1` gives a fixed close-up camera

More pages:

- [Fish gallery](http://127.0.0.1:8080/tools/fish-gallery.html) — the three fish
  species large and rotating (`?spin=0` for a still side view)
- [Scenery gallery](http://127.0.0.1:8080/tools/scenery-gallery.html) — every
  stone, wood and plant type side by side
- [Photo → skin workbench](http://127.0.0.1:8080/tools/fish-skin.html) — extra
  tool for making a fish skin from a photo

## What is in the tank

### Fish
- **Neon tetra** — schooler, iridescent blue/red photo skin
- **Sunset platy** — yellow/orange livebearer
- **Gold angelfish** — tall centerpiece with large sail fins

Bodies are procedural lofted meshes whose profiles were fitted to reference
photos. Body skins are projected from Wikimedia Commons photos (see credits
below); fins are coloured, ray-striped translucent procedural meshes. Fish swim
using slow burst-and-coast steering; the whole body and fins flex with a
spine-bend vertex shader.

### Stones (5)
Seiryu stone, Dragon stone (Ohko), Lava rock, Manten stone, Ryuoh stone.
Each has displaced geometry, colour/pore/vein texture and a normal map.

### Wood (5)
Driftwood/bogwood, Spider wood, Manzanita wood, Malaysian driftwood, Cholla
wood (pale hollow tube with alpha-tested holes).

### Substrates (5, switchable live)
Natural sand, White sand, Black sand, Aqua soil and River gravel. Textured and
normal-mapped; the sand has visible grains and the soil/gravel are made of
rounded granules and pebbles.

### Equipment (switchable live in Tank setup)
Filters:

| Filter | Flow | Bio media | Power | Notes |
|---|---|---|---|---|
| Hang-on filter (HOB) | 300 L/h | 55% | 5 W | cheap, medium biological capacity |
| Hang-on canister filter | 420 L/h | 78% | 8 W | clear body with visible media trays on the rim |
| Canister filter | 600 L/h | 100% | 12 W | external canister + glass lily pipes inside |
| Filter box | 350 L/h | 62% | 6 W | internal box with slotted intake |
| Fish toilet | 280 L/h | 45% | 6 W | internal waste-trap filter, high mechanical pickup |

CO₂ systems:

- **None** — CO₂ button disabled, ~3 ppm ambient
- **DIY yeast + piping** — translucent tube to a diffuser, ~15 ppm target
- **Pressurised + diffuser** — green CO₂ piping + ceramic diffuser, ~28 ppm target

![River gravel with the Fish toilet filter and a pressurised CO₂ diffuser](screenshots/tank-fishtoilet-gravel.png)

### Plants (10)
Bucephalandra, Java fern, Egeria densa, Amazon frogbit (floating with roots),
Vallisneria, Anubias, Cryptocoryne wendtii, Rotala rotundifolia, Monte Carlo
carpet and Java moss. Leaves have per-species shapes, vein textures, and many
of them sway independently.

Each plant species also has **light, CO₂ and nutrient requirements** used by the
simulation. Low-tech plants (Bucephalandra, Java fern, Anubias, Java moss,
Cryptocoryne) are content with the light on and ambient CO₂; the high-tech
plants (Rotala, Monte Carlo) want CO₂ injection and fertilizer. Leaf colours
yellow/brown when a species is unhappy, and hovering the **Plants** row shows
the per-species health breakdown.

## Simulation currently implemented

A once-per-second control loop drives the dashboard: temperature, pH, dissolved
oxygen, CO₂, ammonia, nitrite and nitrate.

- **Feeding** raises ammonia/nitrate; the installed **filter** converts wastes
  at a rate set by its biological media capacity; the aerator raises oxygen.
  Low oxygen makes fish rise and gasp.
- **Light** (on/off) feeds plant growth but also drives nitrate consumption.
- **CO₂** slowly builds toward the installed system's target (~28 ppm
  pressurised, ~15 ppm DIY), lowers pH, raises plant CO₂ availability and can
  lower oxygen when the aerator is off. Tiny CO₂ bubbles rise from the diffuser
  while it is running.
- **Fertilize** tops up nutrients (and nitrate) for the nutrient-hungry plants.
- **Plant health** is tracked per species from 0–100% based on available light,
  CO₂ and nutrients. It rises/falls slowly and controls leaf tinting.
- The fish state indicator, stripe fading and darting are driven from the water
  values. Fish use slow burst-and-coast travel with the body/tail flex animation
  slowed to match that pace (not racing in place).

This is an early prototype: the equipment shop, currencies, breeding, multiple
tanks and the full species-specific biology are designed but not built yet.

## Project layout

```
index.html              tank page + HUD
src/main.js             Three.js scene, camera, fish steering, water sim
src/fishfactory.js      procedural fish anatomy, photo skins, fin shaders
src/aquascape.js        stone, wood and plant builders + layout
src/substrate.js        sand/soil/gravel substrate beds
src/equipment.js        filters, CO2 systems and diffuser bubbles
src/style.css           HUD styling
assets/skins/           photo-derived fish skins (PNG)
tools/make_skins.py     builds the skins from the reference photos
tools/fetch-refs.mjs    downloads the reference photos
tools/refs/             reference photos + CREDITS.md
tools/fish-gallery.html
tools/scenery-gallery.html
tools/fish-skin.html    photo-to-skin workbench
server.js               tiny static server (no dependencies)
screenshots/            recent renders
```

Optional: real `.glb` fish models can override the procedural fish. Drop
`tetra.glb`, `platy.glb` and/or `angel.glb` into `assets/fish/` — see
[`assets/fish/README.txt`](assets/fish/README.txt).

## Credits and licences

Fish skins are adapted from these Wikimedia Commons photos; the derived PNGs in
`assets/skins/` carry the same licences:

- **Neon tetra skin** — photo by Holger Krisp (Holleday), CC BY 3.0,
  [File:Neonsalmler Paracheirodon innesi.jpg](https://commons.wikimedia.org/wiki/File:Neonsalmler_Paracheirodon_innesi.jpg)
- **Platy skin** — photo by Usien, CC BY-SA 4.0,
  [File:Xiphophorus maculatus Platy.JPG](https://commons.wikimedia.org/wiki/File:Xiphophorus_maculatus_Platy.JPG)
  (`platy_skin.png` is a derivative and is distributed under CC BY-SA 4.0)
- **Angelfish skin** — photo by Versions111, CC BY 4.0,
  [File:Pterophyllum scalare 03.jpg](https://commons.wikimedia.org/wiki/File:Pterophyllum_scalare_03.jpg)

See [`tools/refs/CREDITS.md`](tools/refs/CREDITS.md) for full notes. The stones,
wood, plants, geometry and remaining textures are original procedural work.
Three.js is MIT licensed.

If you publish or redistribute this project, keep the credits above visible and
respect the CC BY / CC BY-SA terms. No project-wide code licence has been chosen
yet.
