# Stage 58 — Fish Health & Treatments v1

Date: 2026-12-22. Penyakit, perawatan, dan log kesehatan per ikan.

## Penyakit
`TSModel.DISEASES`:
| id | Label | Penalti health/hari | Lama treatment |
|---|---|---:|---:|
| ich | Ich (white spot) | 0.030 | 2.0 hari |
| finrot | Fin rot | 0.045 | 2.0 hari |
| dropsy | Dropsy | 0.065 | 3.0 hari |

Field individu: `condition` ("" atau id penyakit), `disease_days`,
`treatment_days`. Semua di-sanitize (id tidak dikenal → sehat).

## Risiko & perjalanan penyakit (`advance_life`)
- Ikan sehat dapat tertular penyakit saat kondisi buruk; risk dihitung dari:
  overstock (0.02 + .05×over, maks .10), health <.60 ((.60-health)×.20),
  satiety <.25 (+.05), NH₃ >.15 (+.08), NO₂ >.05 (+.05). Roll deterministik
  hash(id + "disease" + hari); jika kena, penyakit dipilih dari ich/finrot
  (dropsy bila health <.55).
- Penyakit tanpa treatment: `disease_days += days`, health turun
  `penalty×days`.
- Dengan treatment: `treatment_days -= days`, health +.022/hari; saat mencapai
  0 → penyakit sembuh, `condition=""`, `disease_days=0`, catat log “recovered”.
- Log kesehatan tersimpan di `sim.healthLog` (maks 30): sakit, mulai diobati,
  sembuh.
- Penyakit bisa berujung kematian jika health mencapai 0.

## Perawatan
`TSModel.treat_fish(record, ind_id)`:
- validasi ikan hidup dan punya penyakit; tidak bisa dobel treatment.
- Biaya **15 koin** (`TREATMENT_COST`); gagal bila koin kurang.
- `treatment_days = DISEASES[condition].treat_days`; potong koin; catat log.
- `Fish Card` menampilkan `Condition: ...` (healthy / penyakit / treating N
  days left), tombol **Treat — 15 coins** muncul jika sakit dan belum diobati
  (disabled bila koin kurang).

## Indikator visual
- `_mood_for_ind` di Fish Card: `Ich (white spot) — needs medicine`,
  `treating ... — X days left`, dsb.
- Mood bubble 3D di atas ikan: `ICH — treat` (pink), `FIN ROT` (oranye),
  `DROPSY` (merah), `treating` (hijau) sebelum indikator lain.
- Starter/add/child individuals punya field disease default sehat.

## Test
Lifecycle 36/0: set finrot, coins 20; `treat_fish` ok, coins 5, treatment
started; advance 2.1 hari → condition kosong, health >.5, healthLog ada.
UI: Fish Card menampilkan “Fin rot” + Treat; `_treat_fish_from_card` memotong
15 koin (50 → 35) dan mengisi treatment_days. Semua 14 suite dijalankan ulang.
