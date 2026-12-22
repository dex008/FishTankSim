# Stage 62 — Coin Economy: Fish Shop, Ornament Shop & Customer Gifts

Date: 2026-12-22. Menutup loop ekonomi: order/daily/achievement memberi koin →
koin dibelanjakan untuk ikan, ornamen, dan boost → ikan dipakai untuk order.

## Fish Shop (Add fish = beli ikan)
- `FISH_BASE_PRICES` per template 0..12:
  `[85, 90, 70, 160, 40, 60, 130, 150, 90, 40, 60, 30, 40]`
  (platinum 85, blue 90, sunkist 70, dalmatian veil+sail 160, gold 40,
  sakura 60, calico 130, silver lyre 150, silver dalmatian 90, gold 40,
  sakura 60, silver 30, gold 40).
- `fish_price(template, age)` = `round(base × (0.60 + 0.80×clamp(age/60,0,1)))`
  (min 8): umur 0 = 60% harga, 30 hari = 100%, 60 hari = 140%.
- `buy_fish(record, template, age, sex_override="")`:
  - tolak bila koin kurang (tanpa mengubah ikan/koin);
  - potong koin, panggil `add_fish`, beri nama `Bought <label> NN`,
    `stats.bought_fish += 1`, journal `Bought ... for N coins`;
  - return `{ok, ind, cost, coins}`.
- UI Add Fish berubah menjadi **FISH SHOP — choose type, sex & age**:
  - setiap tipe menampilkan harga dewasa (umur 30);
  - OptionButton sex: default/random, Male, Female;
  - label harga dinamis `Price: N coins · you have K` (merah + NOT ENOUGH
    COINS bila kurang);
  - tombol `Buy this fish — N coins` / `Buy anyway (overstock) — N coins`,
    disabled bila koin kurang;
  - konfirmasi memakai `buy_fish`; hanya sukses yang menutup panel, memberi
    progress daily `add`, dan mengisi mission.
- Starter roster awal tetap gratis (bekal awal), reset starter tetap gratis.
  Pembelian ikan berikutnya memakai koin.

## Ornament Shop
- Katalog `TSData.ORNAMENTS` + `ORNAMENT_ORDER`:
  | id | Label | Harga | Deskripsi |
  |---|---|---:|---|
  | amphora | Sunken Amphora | 110 | Terracotta amphora with blue enamel band |
  | lantern | Stone Lantern | 140 | Small pagoda-style stone lantern |
  | bridge | Stone Bridge | 165 | Weathered two-pier ornamental bridge |
  | crystal | Crystal Cluster | 190 | Glowing teal and violet crystal spires |
  | chest | Sunken Treasure Chest | 220 | Barnacled chest with warm gold bands |
- `owns_ornament(record,id)` membaca `sim.ownedOrnaments`; `buy_ornament`
  memotong koin, menambah ownership, `stats.bought_ornaments += 1`, journal.
  Tidak bisa membeli dua kali.
- Tombol **Decor** di title bar membuka panel **ORNAMENT SHOP** (ringkasan
  Coins + owned X/5, 5 baris dengan harga, deskripsi, tombol Buy/Owned ✓,
  disabled bila koin kurang).
- Ornamen yang dimiliki muncul sebagai item ★ di palet **Aquascape Editor**
  (`_populate_editor_palette` dipanggil saat editor dibuka / setelah beli).
  Dapat ditempatkan, dipindah, diputar, di-scale, dihapus seperti objek lain.
- `_sanitize_custom_layout` menerima kind `ornament` dengan whitelist
  `TSData.ORNAMENTS`.
- World: `_build_custom_aquascape` kind `ornament` → `_make_ornament(type,seed)`
  membangun mesh prosedural 3D:
  - amphora: sphere + neck/rim/band, terracotta + enamel biru;
  - lantern: base, pillar, chamber with glowing warm windows, roofs, finial;
  - bridge: piers, arch, deck, railing posts + top rail;
  - crystal: rock base + 6 spires faceted 5-seg dengan emission teal/violet;
  - chest: box, arched cylinder lid, gold bands/straps/lock, gold coins.
  Posisi y = `height_design(x,z)`, rotasi yaw & scale dari layout.

## Customer gifts from orders
- Setiap order hasil `ensure_orders` memiliki `bonus_ornament` deterministik
  (rotasi `ORNAMENT_ORDER`).
- Saat deliver **menyelesaikan seluruh count order**:
  - bila ornamen belum dimiliki → otomatis masuk `sim.ownedOrnaments`,
    journal `Customer gift: <label> ornament unlocked`;
  - bila sudah dimiliki → bonus +35 koin, journal `Customer thank-you: +35
    coins (ornament already owned)`.
- Goal Card menampilkan baris `Customer gift: <label> ornament`;
  Orders panel menampilkan `gift: <label>` per baris; pesan deliver
  menambahkan `Customer gift: ...` atau `Customer thank-you +35`.
- Urutan ekonomi: order/daily/achievement → koin + ornamen → beli ikan di
  Fish Shop / beli ornamen di Decor / boost di Care Shop → ikan baru untuk
  order berikutnya.

## Test & QA
- Lifecycle **48/0**:
  - deliver order starter pertama memberi koin + REP + satu ornamen gift
    (ownership bertambah);
  - `fish_price(11,30)` dan `buy_fish` memotong harga tepat, menambah ikan;
  - koin 0 → `buy_fish` gagal, jumlah ikan & koin tidak berubah;
  - `buy_ornament("amphora")` memotong 110 koin, ownership true; beli kedua
    kali ditolak tanpa memotong koin.
- UI:
  - Fish Shop menampilkan harga, tombol enabled saat koin cukup; konfirmasi
    memotong koin dan menambah ikan; koin 0 → tombol disabled + label
    NOT ENOUGH COINS.
  - Ornament Shop terbuka dengan koin 500; beli amphora memotong 110 dan
    ownership tercatat.
  - Editor palette >=20 setelah memiliki ornamen; menempatkan amphora
    membuat custom node & world node kind `ornament`.
- Screenshot desktop 1280×720 diverifikasi untuk:
  - `ornamentdemo`: kelima ornamen tampil di tank (amphora, lantern, bridge,
    crystal, chest) dan Goal Card menampilkan customer gift;
  - `fishshop`: daftar tipe + harga, sex selector, age slider, label harga,
    tombol Buy enabled;
  - `ornaments`: Ornament Shop 5 item dengan harga & tombol Buy.
- Semua 14 suite dijalankan ulang; Windows/Android rebuilt.
