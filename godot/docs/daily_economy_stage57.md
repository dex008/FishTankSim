# Stage 57 — Daily Care: daily missions, streak, coins, dan Care Shop

Date: 2026-12-22. Fitur retensi setelah Genetics v2.

## Model (`TSModel`)
- State per tank di `record["sim"]`: `coins`, `careStreak`, `lastClaimDayNum`,
  `dailyDate`, `dailyMissions`, `dailyProgress`, `dailyBonusClaimed`.
- `daily_date()` memakai tanggal sistem nyata (`Time.get_date_string_from_system`).
- `ensure_daily_missions(record, date="")`:
  - Jika tanggal berubah → buat 3 misi baru deterministik dari hash tanggal.
  - Wajib: **Feed the fish twice** (reward 15), **Change water once** (20).
  - Misi ketiga rotasi: **Dose fertilizer or root tabs once** (12),
    **Add one new fish** (18), atau **Welcome a newborn fry** (30).
  - Reset `dailyProgress = {}` dan `dailyBonusClaimed=false`.
- `daily_progress(record, key, amount=1, date="")` menambah progress key
  (`feed`, `water`, `dose`, `add`, `birth`).
- `daily_claim(record, index, date="")`: validasi progress >= target dan belum
  diklaim; tambah koin reward; jika semua 3 diklaim dan belum bonus → +20 koin;
  klaim pertama di hari baru menghitung streak:
  - hari berurutan (`lastClaimDayNum == dayNum-1`) → streak+1
  - hari sama → tidak menambah streak
  - gap → streak reset ke 1
  - bonus streak = min(streak×2, 20) koin.
- `SHOP_ITEMS` + `buy_shop_item(record, id)`:
  - `polish` (30 koin): NH₃/NO₂ ×0.6, NO₃ ×0.7, O₂ +0.6.
  - `tonic` (35 koin): semua ikan hidup health +0.10.
  - `colorboost` (40 koin): semua ikan hidup colour & growth boost +0.05.
  - Gagal jika koin kurang; koin dipotong jika sukses.

## Main integration
- Tombol **Daily** di title bar membuka panel **DAILY CARE** (draggable,
  Close): ringkasan `Coins · Care streak · tanggal`, daftar 3 misi dengan
  progress/Claim, daftar 3 item shop dengan harga & Buy (disabled jika koin
  kurang), dan hint.
- Progress hooks:
  - Feed → `feed`; water change → `water`; confirm Add fish → `add`;
    Liquid fertilizer/Root tabs → `dose`; kelahiran di `_tick_active` → `birth`.
- `_tick_active` memanggil `ensure_daily_missions` (rotasi otomatis saat
  melewati tanggal baru) dan refresh panel jika terbuka.
- Claim/Buy memperbarui panel, stats, memutar SFX, message, dan menyimpan record.
- Shop tidak mengunci fitur gratis; hanya optional boost dengan koin hasil main.

## Test
- Lifecycle 34/0: 3 misi terbentuk; klaim semua memberi koin ≥55, bonus semua
  misi, streak 1; klaim hari berikutnya menaikkan streak ke 2.
- UI: panel Daily menampilkan 3 misi + coin/streak; progress semua key; klaim
  misi pertama menambah koin dan status claimed; beli polish memotong 30 koin
  (100 → 70). Semua 14 suite dijalankan ulang; Windows/Android rebuilt.
