# Reference photos & derived skins — credits

The fish body textures in `assets/skins/` are **projected and warped photo
skins** made from the Wikimedia Commons photos below by `tools/make_skins.py`.
They are adaptations of the source photos and carry the same licences.

| TankSim file | Source photo | Author | Licence | Source |
|---|---|---|---|---|
| `tetra_skin.png` | `neon-tetra.jpg` | Holger Krisp (Holleday) | [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/) | [File:Neonsalmler Paracheirodon innesi.jpg](https://commons.wikimedia.org/wiki/File:Neonsalmler_Paracheirodon_innesi.jpg) |
| `platy_skin.png` | `platy2.jpg` | Usien | [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/) | [File:Xiphophorus maculatus Platy.JPG](https://commons.wikimedia.org/wiki/File:Xiphophorus_maculatus_Platy.JPG) |
| `angel_skin.png` | `angelfish-a.jpg` | Versions111 | [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) | [File:Pterophyllum scalare 03.jpg](https://commons.wikimedia.org/wiki/File:Pterophyllum_scalare_03.jpg) |

Notes:
- **CC BY-SA 4.0**: `platy_skin.png` is a derivative of a CC BY-SA photo and
  must be distributed under CC BY-SA 4.0 with the credit above.
- The body proportions/fin sizes were also fitted to these photos, but the
  3D meshes and fin textures are original procedural geometry created by
  TankSim.
- If TankSim is ever published, these credits must be shown in-game (e.g. a
  credits screen). Add the CC BY-SA 4.0 notice for the platy skin.
- `tools/fetch-refs.mjs` downloads the three source photos. Re-run
  `tools/make_skins.py` to regenerate the skins.
