# Stage 61 — Cozy Breeder Orders, Goal Card & Reputation

Date: 2026-12-22. Loop utama baru untuk membuat TankSim terasa seperti game:
customer order → pilih ikan yang cocok → deliver → koin + reputasi → unlock.

## Customer Orders (`TSModel`)
- `ORDER_CUSTOMERS` 5 pelanggan: Café Nautilus, Dr. Anjani's Clinic, Toko Hijau,
  Sekolah Ceria, Akira's Aquascape.
- `ensure_orders(record, date="")` membuat **4 order** deterministik per tanggal
  nyata (seed dari tanggal + id tank). Order pertama selalu target starter
  (`0,1,2,4`: platinum F, blue M, gold M, sunkist F) sehingga pemain baru bisa
  langsung deliver; 3 order lain berotasi dari seluruh 13 tipe, termasuk
  resesif (calico, dalmatian, veil, sail, lyre) sebagai tujuan breeding.
- Tiap order: `{id, customer, template, req, reward_coins, reward_rep,
  delivered, delivered_count, date}`.
  - `req`: `color`, `pattern`, `body`, `stage:"adult"`, `sex` (starter map:
    0 F, 1 M, 2 F, 4 M; lainnya bebas), `min_health:.75`, `count` (1; order
    non-starter kadang 2), plus `tail`/`dorsal` bila target bukan round/short.
  - `order_matches(ind, req)` mengecek hidup, stage, sex, health, dan traits
    dari `traits_from_loci(individual_loci(ind))`; jadi requirement mengikuti
    genotipe/fenotipe Genetics v2.
  - Reward per ikan: `45 + (count-1)*20 + bonus` (calico+20, dalmatian+15,
    non-round tail+15, sail+10); rep = `15 + (coins-45)/5`.
- `deliver_order(record, index, ind_id)`:
  - hanya untuk slot yang terbuka; tolak order selesai / ikan tidak cocok.
  - ikan ditandai `alive=false`, `delivered=true` (tetap tersimpan untuk
    pedigree), `delivered_count += 1`; order selesai saat count terpenuhi.
  - koin + reward, reputation + reward_rep, `ordersCompleted += 1`,
    `stats.delivered += 1`, journal `Delivered <fish> to <customer> (...)`.
  - return `ok, coins, reputation, reward_coins, reward_rep, customer, name,
    all_done`.

## Reputation progression
- `REP_THRESHOLDS = [0, 40, 100, 180, 300]`
- `REP_TITLES = ["New Keeper", "Local Supplier", "Trusted Breeder",
  "Aquascape Star", "Master Hatchery"]`
- `order_slots(record) = 2 + min(2, level-1)`:
  Level 1 → 2 slot, Level 2 (REP 40) → 3, Level 3 (REP 100) → 4.
- `shop_discount(record)`: Lv2 15%, Lv3 25%, Lv4+ 35%; `discounted_cost`
  dipakai oleh Care Shop (`buy_shop_item`) dan medicine (`treat_fish`).
- `reputation_level(record)` → `{level,title,rep,next}`.
- Reputasi/koin disimpan di `record["sim"]` sehingga ikut backup/save.

## UI
- **Goal Card** (`goal_card`, selalu tampil di atas tengah tengah layar):
  - header `NEXT CUSTOMER ORDER` + tombol hide `–`, bisa di-drag.
  - judul: `<customer> wants N× <sex> <color> <body> [pattern]`.
  - detail: requirement lengkap (adult/sex/traits/health), reward coins+rep
    per fish, eligible fish X/Y, REP + title.
  - tombol besar **Choose fish to deliver (n/need)** (disabled dengan “Need N
    more matching fish” bila belum ada ikan cocok), dan **All orders**.
  - Jika semua order terbuka selesai: “All orders delivered ✓ — new customers
    arrive tomorrow”.
- **Orders** di title bar membuka panel **CUSTOMER ORDERS**:
  - summary REPUTATION, title, next threshold, completed orders, diskon shop.
  - ProgressBar reputasi.
  - 4 baris order: customer, judul, requirement, reward per fish, progress,
    jumlah ikan cocok, tombol `Choose fish (n/need)` / `Delivered ✓`.
  - Slot terkunci tampil “LOCKED ORDER SLOT — reach REP X to unlock (...)”.
- Delivery memakai **fish chooser mode `deliver`** yang hanya menampilkan ikan
  hidup yang cocok dengan order (filter `order_matches`), judul chooser memuat
  customer + requirement. `_on_fish_chosen` mode deliver memanggil
  `deliver_order`, sync world, refresh Goal Card/Orders, message, SFX, cek
  achievement, persist.
- Goal Card tersembunyi saat Orders panel/Photo Mode terbuka dan kembali saat
  ditutup; dapat di-drag dan posisi diingat (`goal_user_moved`).

## Test
- Lifecycle **43/0**:
  - 4 order dibuat, 2 slot terbuka di REP 0; order pertama bisa dipenuhi
    starter; deliver memberi ≥45 koin + ≥15 REP; slot ke-3 ditolak di REP<40;
    REP 40 → level 2, 3 slot, diskon shop.
- UI:
  - Goal Card tampil dengan judul order; Orders panel menampilkan summary
    REPUTATION + 4 baris; Goal Card hide saat panel terbuka.
  - delivery via chooser mode deliver; ikan cocok dibayar koin + REP, order
    selesai, Goal Card kembali; REP40 judul Local Supplier + 3 slot.
- Screenshot desktop 1280×720 diverifikasi: Goal Card tampil di atas tengah,
  tidak terpotong; judul dan requirement konsisten (sex mengikuti requirement,
  bukan label template).
- Semua 14 suite dijalankan ulang; Windows/Android rebuilt, ZIP/APK/dist
  checksums diperbarui.
