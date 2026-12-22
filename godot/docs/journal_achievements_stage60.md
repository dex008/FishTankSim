# Stage 60 — Tank Journal & Achievements v1

Date: 2026-12-22. Catatan otomatis dan pencapaian jangka panjang.

## Journal
- `sim.journal` array `{day, text}`; `TSModel.journal_add(record,text)` memakai
  `simTimeHours/24` sebagai hari; dipotong ke 150 entri terakhir.
- Dicatat otomatis:
  - Feed (`Fed fish: <label>`), Water change (`Water change N%`)
  - Add fish (`Added name (stage, days)`)
  - Breeding pair set/cleared, kelahiran (`N fry born — dam × sire`), kematian
    (`N fish died`), disease caught/recovered di `healthLog` terpisah
  - Treatment (`Treated name for disease`), Daily claim, Shop purchase
  - Photo saved (main `_take_photo`)
- `sim.stats` lifetime counters (`TSModel.bump_stat`): feeds, waters, added,
  treatments, photos (tidak reset harian).

## Achievements (14)
Daftar `TSModel.ACHIEVEMENTS` (id, title, desc, reward coins):
| id | Judul | Syarat | Reward |
|---|---|---|---:|
| first_feed | First Meal | Feed sekali | 10 |
| first_water | Fresh Water | Water change sekali | 10 |
| first_fry | New Life | Fry pertama lahir | 25 |
| aquascaper | Aquascaper | Care Level 3 | 25 |
| breeder | Breeder | Care Level 4 | 40 |
| collector | Collector | 8 strain ditemukan | 25 |
| master_collector | Master Collector | 13 strain ditemukan | 60 |
| streak7 | Seven-Day Keeper | Streak 7 hari | 35 |
| gentle | Gentle Keeper | 4+ ikan hidup semua health ≥80% | 30 |
| generous | Generous | Rehome satu ikan | 15 |
| healer | Fish Doctor | Treat ikan sakit | 20 |
| shutterbug | Shutterbug | Simpan foto di Photo Mode | 15 |
| rich | Coin Collector | Punya 100 koin | 25 |
| veteran | Veteran Keeper | 30 hari simulasi (720 jam) | 40 |

- `check_achievements(record)` menilai semua syarat, menandai
  `sim.achievements[id]=true`, menambah koin reward, dan menulis journal
  `Achievement: title (+N coins)`. Hanya reward sekali; unlock yang sudah ada
  tidak diberi lagi.
- Dipicu di `_tick_active` (setelah update stats), `_treat_fish_from_card`,
  daily claim/buy, dan setelah foto tersimpan. Jika ada unlock baru: message
  `Achievement unlocked: ...`, level_up SFX, persist.
- Saat membuka Journal panel, `check_achievements` juga dijalankan.

## UI
- Tombol **Journal** di title bar membuka panel **TANK JOURNAL &
  ACHIEVEMENTS** (draggable, Close):
  - summary: `Achievements N / 14 · Journal entries M · Coins K`.
  - kolom kiri scroll: 60 entri journal terbaru (`Day X · text`).
  - kolom kanan scroll: daftar 14 achievement dengan ✓/○, judul, reward,
    deskripsi.
- Wrapper ScrollContainer berukuran tetap (388×410 desktop / 440×520 mobile)
  agar daftar tidak meledakkan tinggi panel.

## Test
Lifecycle 38/0: bump feed + journal + check_achievements → minimal First Meal
terkunci, koin ≥10; cek ulang tidak memberi reward dobel. UI: panel Journal
tampil dengan 14 achievement dan entri journal >0; seluruh suite lain tetap
lulus. Semua 14 suite dijalankan ulang; Windows/Android rebuilt.
