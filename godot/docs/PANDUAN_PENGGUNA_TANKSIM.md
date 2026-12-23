# Panduan Pengguna TankSim — Fish Tank Simulator

Dokumen ini merangkum **semua fitur yang tersedia** di TankSim pada Stage 54
(Desember 2026). Untuk catatan perubahan per tahap, lihat
[hybrid_phase2_status.md](hybrid_phase2_status.md).

---

## 1. Ringkasan

TankSim adalah simulator akuarium molly 3D dengan:

- 12 preset tank, 5 gaya aquascape, hardscape batu/kayu, dan 10 spesies tanaman.
- 13 tipe/template molly hybrid dengan visual foto, sirip 3D, dan gerakan berenang.
- Simulasi kimia air, filter, lampu, CO₂, substrat, tanaman, pakan, dan siklus hidup.
- 8 jenis pakan + campuran, satiety, kelaparan, pertumbuhan, dan kematian.
- Breeding: pasangan eksplisit, genetika dua alel, log kelahiran, pedigree, dan
  Strain Collection Book.
- Onboarding FIRST AQUARIUM, Care XP/level/title, TANK GRADE, Fish Card, dan mood.
- Audio prosedural dan pengaturan grafis yang aman untuk Android.
- Library multi-tank, backup/restore JSON, dan reset roster.

---

## 2. Roster bawaan baru

Tank baru (dan tank lama setelah migrasi roster) mulai dengan **2 pasang adult
molly = 2 jantan + 2 betina (4 ekor)**:

| Nama | Tipe tampak | Sex | Alel (genome) |
|---|---|---|---|
| Molly 01 | Platinum blue-eye | F | [0, 5] → platinum / sakura blue-eye |
| Molly 02 | Blue-electric | M | [1, 4] → blue-electric / gold |
| Molly 03 | Gold | M | [4, 3] → gold / dalmatian veil+sail |
| Molly 04 | Sunkist | F | [2, 6] → sunkist / calico |

Semua adult, umur 30 hari, health 1.0, satiety 1.0, generation 0.

**Tank lama:** pada pembukaan pertama setelah update Stage 54, tank lama dengan
lebih dari 4 ikan di-reset sekali ke roster 2 pasang di atas (ikan lama,
breeding log, dan discoveri tank itu dihapus). Ini hanya sekali
(`sim.rosterVersion = 2`). Tombol **Reset fish** di **My Tanks** bisa
mengulanginya kapan saja.

---

## 3. Kontrol & antarmuka

### 3.1 Title bar
- **Tank selector** — pilih tank aktif.
- **My Tanks** — library: View, Duplicate, Delete, **Reset fish**, rename,
  backup/restore, dan buat tank baru.
- **Graphics** — panel Settings grafis + audio.
- **Missions** — buka/tutup panel FIRST AQUARIUM / NEXT THINGS TO DO.
- **Breed** — buka panel BREEDER MODE.
- Teks bantuan: drag untuk melihat, scroll/pinch atau ± untuk zoom, **F**
  fullscreen, **S** screensaver, idle 60 detik auto-hide UI.

### 3.2 Panel mengambang
- **WATER & FISH**, **TANK SETUP**, **FIRST AQUARIUM**, dan panel overlay
  (Breeder, Fish Card, dll.) bisa **di-drag lewat title bar** (mouse/touch).
- Tombol **▾ / ▸** menciutkan isi panel menjadi title bar saja; title bar dan
  tombol tetap terlihat dan bisa dibuka kembali.
- Panel WATER & FISH di kiri atas; TANK SETUP otomatis di bawahnya bila cukup,
  atau di kanan panel stats pada layar 720p/HP.
- Di Android seluruh font diskalakan 1.55× dan panel diperlebar agar terbaca.

### 3.3 Toolbar ikon 4 kolom (panel WATER & FISH)
| Ikon | Fungsi |
|---|---|
| Mangkuk pakan | Feed — beri pakan sesuai pilihan Food |
| Ikan + | Add fish — buka panel pilih jenis & umur |
| **TIME / 1m=1d** | Ganti kecepatan waktu (label terlihat) |
| Tetes air | Change water — ganti air sesuai Water % |
| Ikan + panah | Rehome fish — pilih ikan untuk dipindahkan |
| Ikan + X | Remove fish — pilih ikan untuk dikeluarkan |
| Matahari | Light ON/OFF |
| Kotak bergaris | Filter ON/OFF |
| Gelembung | Aerator ON/OFF |
| Gelembung CO₂ | CO₂ ON/OFF |
| Botol | Liquid fertilizer |
| Monitor | Screensaver |

Tooltip ikon menampilkan status (mis. `Light: ON`, `Time: 1m=1d`).

### 3.4 Water & Fish / stats
Baris yang terlihat: Temp, pH, O₂, CO₂, NH₃, NO₂, NO₃, Plants care (klik untuk
membuka panel perawatan tanaman), Fish state, CARE level/title/XP, bar XP,
Diet colour / growth / satiety rata-rata, dan **TANK GRADE**.

### 3.5 TANK SETUP
- Substrate: Natural sand / White sand / Black sand / Aqua soil / River gravel.
- Filter: HOB / HOB canister / Canister / Filter box / Fish toilet.
- CO₂ system: None / DIY yeast / Pressurised + diffuser.
- Light: Nano clip / Slim LED / Full-spectrum planted LED / Pendant / Twin-tube.
- Dimmer 0–100%.
- Food: Mixed variety + 8 pakan.
- Water %: 10 / 25 / 50 / 75 (untuk water change).
- Info equipment: volume, lampu, filter, CO₂.

---

## 4. Waktu, pakan, satiety, dan kelaparan

### 4.1 Pilihan waktu (tombol TIME)
| Label | Arti |
|---|---|
| **1m=1d — default** | 1 menit nyata = 1 hari simulasi (1 hari per 60 detik) |
| 1s=30m | 1 detik nyata = 30 menit simulasi (1 hari per 48 detik) |
| 1s=60m | 1 detik nyata = 60 menit = 1 jam simulasi (1 hari per 24 detik) |
| **1s=6h — maksimum** | 1 detik nyata = 6 jam simulasi (1 hari per 4 detik) |

Tidak ada mode lebih cepat dari **1s=6h**. Default 1m=1d paling aman untuk
breeding; di kecepatan maksimum, 8–9 hari tanpa makan hanya sekitar 32–36 detik
nyata.

### 4.2 Pakan
Urutan pilihan Food: Mixed variety, Tropical flakes, Sinking pellets, Algae
wafer, Bloodworms, Chopped earthworm, Mosquito larvae, Daphnia, Brine shrimp.

| Pakan | Satiety | Colour boost | Growth boost |
|---|---:|---:|---:|
| Tropical flakes | 45% | 4% | 2% |
| Sinking pellets | 60% | 1.5% | 6% |
| Algae wafer | 85% | 1% | 3.5% |
| Bloodworms | 55% | 6% | 5% |
| Chopped earthworm | 75% | 3% | 8% |
| Mosquito larvae | 45% | 4.5% | 4% |
| Daphnia | 40% | 5.5% | 3.5% |
| Brine shrimp | 40% | 6.5% | 3% |
| Mixed pinch | 55% | 4% | 4.5% |

Pemberian pakan menambah ammonia/nitrat sesuai volume air, menambah health
sedikit, dan memberi boost warna/pertumbuhan ke semua ikan hidup. Ikan memilih
makanan, berenang mendekat, menggigit, dan makanan menyusut/hilang. Pakan
mengapung/tenggelam sesuai jenisnya, tidak menembus dasar.

### 4.3 Satiety & kelaparan
- Semua ikan punya `satiety` 0–100%, mulai 100%.
- Turun **20% per hari simulasi** (+3% per kelebihan overstock).
- Di bawah 50%: status **“hungry — feed soon”**.
- Di bawah 25%: **“STARVING — feed now!”**, kesehatan mulai turun; pada 0%
  kehilangan hingga **0.28 health/hari**. Ikan benar-benar tidak makan mati
  sekitar 8–9 hari simulasi.
- Memberi makan setiap 1–2 hari simulasi menjaga ikan sehat.
- Mood bubble 3D di atas ikan menampilkan `STARVING`/`hungry` (lihat §8).

---

## 5. Ikan: tahap hidup, kapasitas, dan kesehatan

- Tahap: **fry** (0–2 hari), **juvenile** (3–6), **subadult** (7–11),
  **adult** (12+).
- Bobot bioload: fry 0.18, juvenile 0.45, subadult 0.76, adult 1.0.
- Umur, panjang, health, satiety, generation, parent, warna/boost, gravid,
  cooldown, lifespan tersimpan per individu (`individuals` adalah sumber data).
- Kapasitas = volume air × 0.32 × (0.72 + 0.58 × bio filter) ×
  (0.86 + 0.28 × rata-rata health tanaman).
- Overstock: ammonia/nitrat naik lebih cepat, kesehatan turun, status
  `overstocked — water fouling`; ikan bisa mati.
- Health pulih +0.012/hari saat tidak overstock; menurun saat overstock,
  kelaparan, atau usia melewati lifespan (sekitar 80–100 hari, tergantung ikan).
- **Add fish = Fish Shop**: 13 jenis bergambar dengan harga masing-masing,
  pilihan sex (default/random, Male, Female), dan slider umur 0–60 hari. Umur
  menentukan stage, panjang, bobot kapasitas, dan harga (0 hari ≈60%, 30 hari
  =100%, 60 hari ≈140% dari harga dasar). Panel menampilkan preview
  load/capacity, peringatan CAUTION (>85%) / WARNING OVERSTOCK (>100%), baris
  `Price: N coins · you have K`, dan tombol **Buy** yang disabled bila koin
  kurang. Membeli memotong koin; starter roster awal tetap gratis.

---

## 6. Genetika, breeding, dan koleksi

### 6.1 Genetika v2 (multi-lokus)
- Setiap ikan punya **5 lokus diploid**: `color`, `pattern`, `tail`, `dorsal`,
  `body`, plus QTL `size` (dua alel angka 0..1). `template` adalah visual
  terdekat dari kombinasi sifat yang diekspresikan.
- Dominansi: color `silver < sakura < gold < sunkist < platinum < blue`;
  pattern `dalmatian < calico < solid` (calico membuat warna efektif calico);
  tail `lyre < veil < round`; dorsal `sail < short`; body `balloon` dominan
  atas `normal`.
- Anak mewarisi **satu alel acak per lokus dari sire dan satu dari dam**
  (1024 kombinasi fenotipe pada forecast). Carrier resesif dari kakek/nenek
  bisa muncul lagi. Sex fry 50/50; size QTL memengaruhi panjang dewasa.
- Starter pairs adalah carrier heterozigot (lihat tabel §2; detail alel per
  lokus di `genetics_v2_stage56.md`).
- Membeli ikan di Fish Shop membuat lokus homozigot dari template pilihan.
- **Forecast** kini menampilkan **persentase** tiap kemungkinan tipe fry
  (total 100%) dan label potensi ukuran small/medium/large.

### 6.2 Panel BREEDER MODE (tombol Breed)
- Baris **Active pair** menampilkan pasangan aktif dan perkiraan due date.
- Dua daftar scroll: **MALE — sire** dan **FEMALE — dam**; tiap baris bergambar
  menampilkan nama, health, satiety, generation, `GRAVID due ...` atau
  `resting ...`.
- **Forecast**: perkiraan litter ~1–7, status dam, kemungkinan tipe genetik,
  sex 50/50, peringatan overstock.
- **Pair these fish / Replace active pair** menyimpan `sim.breedPair` dan bila
  dam siap langsung membuatnya gravid (sire tercatat).
- **Clear pair** menghapus pasangan; breeding otomatis komunitas berjalan lagi.
- Jika pasangan aktif dipilih, hanya dam itu yang auto-pair dengan sire pilihan;
  betina lain tidak auto-pair sampai pair dibersihkan.
- Gestasi **3 hari simulasi**; setelah melahirkan dam cooldown **4 hari**;
  litter = clamp(2 + health×4 − over×5, 1, 7).
- **BREEDING LOG** menampilkan 5 kelahiran terakhir: hari, dam × sire, jumlah
  fry, generasi. Data hingga 20 entri tersimpan di `sim.breedingLog`.
- **STRAIN COLLECTION** di panel: jumlah tipe ditemukan / 13 + nama.

### 6.3 Strain Collection Book
Tombol **Collection book** di panel Breeder membuka grid 2 kolom berisi 13 tipe:

1. platinum blue-eye adult F
2. blue-electric adult M
3. sunkist adult F
4. dalmatian veil+sail adult F
5. gold adult F
6. sakura blue-eye adult F
7. calico subadult F
8. silver lyre+sail subadult F
9. dalmatian juvenile F
10. gold juvenile F
11. sakura juvenile F
12. silver fry
13. gold fry

Yang sudah pernah dimiliki/dilahirkan ditandai **DISCOVERED ✓**; yang belum
diredupkan dan bertuliskan **Undiscovered — breed to reveal**. Discoveri
tersimpan per tank di `sim.discovered` (tidak hilang saat ikan mati/dijual).

### 6.4 Pedigree
Fish Card → tombol **Pedigree** membuka panel pohon keluarga: nama ikan,
parents (nama/sex/stage/gen), grandparents (atau “starter line”), dan saudara
yang tercatat. Untuk starter fish, parents = unknown.

---

## 7. Fish Card, nama, dan mood

**Tap ikan di tank** (bukan drag) membuka **Fish Card** ringkas (sekitar
328×308 di desktop; versi Android lebih lebar mengikuti skala font).

Isi kartu:
- Thumbnail tipe, nama (bisa diedit), sex, stage, tipe, umur, panjang cm.
- Health %, Satiety %, Generation.
- Diet colour boost %, Growth boost %.
- **Genome**: alel A / alel B + expressed.
- Parents, Mood / breeding, ID.
- Tombol **Rename fish**, **Pedigree**, **Close**; kartu bisa di-drag.

**Mood bubble 3D di atas ikan** (muncul saat perlu perhatian):
- `STARVING` merah, `hungry` kuning
- `sick` merah (health < 45%)
- `GRAVID` pink (betina adult bunting)
- `crowded` kuning saat overstock
- `ICH — treat`, `FIN ROT`, `DROPSY`, `treating` saat ikan sakit/diobati
- Ikan sehat normal tanpa label agar tank tidak penuh teks.

### 7.1 Penyakit & pengobatan
- Penyakit: **Ich (white spot)**, **Fin rot**, **Dropsy**. Risiko naik saat
  overstock, health rendah, kelaparan, NH₃ >0.15, atau NO₂ >0.05.
- Penyakit menurunkan health tiap hari sampai diobati; bisa mematikan.
- Fish Card menampilkan `Condition: ...` dan tombol **Treat — 15 coins** saat
  ikan sakit. Treatment berlangsung 2 hari (ich/fin rot) atau 3 hari (dropsy),
  memulihkan health +2,2%/hari, lalu menyembuhkan penyakit.
- Riwayat sakit/obat/sembuh tersimpan di `sim.healthLog`.

**Chooser Remove/Rehome** menampilkan thumbnail + nama + sex/stage + umur +
ukuran + health + generation; female gravid ditandai `GRAVID ~X.X d to fry`.
**FRY WATCH** di panel misi menyebut female gravid + due + sire, atau
menyarankan pasangan adult male + female yang siap.

---

## 8. Tanaman, aquascape, dan kimia air

### 8.1 Preset tank
| ID | Label | Gaya aquascape |
|---|---|---|
| nano | Nano cube | classic |
| mini | Mini | classic |
| stream | Shallow stream | classic |
| standard30 | Normal 30 L | classic |
| standard40 | Normal 40 L | classic |
| standard45 | Normal 45 L | classic |
| standard60 | Normal 60 L | classic |
| standard90 | Normal 90 L | classic |
| iwagumi60 | Iwagumi 60 cm | iwagumi |
| jungle60 | Jungle 60 L | jungle |
| dutch60 | Dutch 60 L | dutch |
| biotope45 | River biotope 45 L | biotope |

Gaya: **classic** (campuran batu+kayu), **iwagumi** (Seiryu stone, carpet
Monte Carlo), **jungle** (kayu rapat, stem tinggi, fern/moss), **dutch** (baris
stem warna merah/oranye/lime/hijau), **biotope** (kayu, river stone, crypt, fern,
frogbit).

### 8.2 Editor Aquascape (tombol Editor)
- Palet berisi 5 batu (Seiryu, Dragon, Lava, Manten, Ryuoh), 4 kayu
  (Driftwood, Spider, Manzanita, Malaysian), dan 10 tanaman.
- Pilih objek di palet lalu **tap/klik di dalam tank** untuk menaruh; tap objek
  yang sudah ada untuk memilih; **drag** untuk memindah.
- Tombol **Rotate ±45°**, **Scale ±10%**, **Delete selected**, **Clear all**,
  dan **Done**. HUD kiri/kanan disembunyikan sementara saat editor terbuka.
- Layout custom disimpan per tank (`customLayout`); **Clear all** mengembalikan
  layout prosedural preset.

### 8.3 Tanaman (10)
Bucephalandra, Java fern, Anubias, Java moss, Cryptocoryne, Vallisneria,
Egeria densa, Amazon frogbit, Rotala, Monte Carlo.

- Kebutuhan tiap spesies berbeda untuk cahaya, CO₂, dan nutrien.
- **Plants care** (klik baris Plants care) menampilkan health per tanaman,
  penyebab masalah, dan saran perbaikan.
- **Liquid fertilizer** (+8 XP) menambah nutrien air; **Root tabs** (+8 XP)
  untuk root feeder; **CO₂** dan **Light** diatur dari TANK SETUP/Care.
- Daun bergoyang mengikuti arus (vertex shader plant_sway) dan tanaman tanah
  tertanam di substrat; Monte Carlo mengikuti kontur pasir per helai.
- Iwagumi/plant layout memakai hardscape + carpet yang dibuat prosedural.

### 8.4 Substrat
| Substrat | Pengaruh utama |
|---|---|
| Natural sand | sedikit menaikkan pH/KH, NO₃ kecil |
| White sand | pH/KH lebih tinggi, TDS lebih tinggi |
| Black sand | pH/KH sedikit turun |
| Aqua soil | pH/KH turun, melepas NH₃/NO₃ kecil, TDS tinggi |
| River gravel | pH/KH naik sedikit |

### 8.5 Filter & aliran terlihat
| Filter | Flow | Bio | Mekanik |
|---|---:|---:|---:|
| Hang-on filter (HOB) | 300 | 0.55 | 0.62 |
| Hang-on canister | 420 | 0.78 | 0.78 |
| Canister | 600 | 1.00 | 0.92 |
| Filter box | 350 | 0.62 | 0.72 |
| Fish toilet | 280 | 0.45 | 0.95 |

Filter ON/OFF berpengaruh ke NH₃/NO₂/O₂. Setiap filter punya partikel aliran
terlihat dari outlet (HOB jet, HOB canister jet, canister jet terkuat, filter
box seep, fish toilet seep) yang berhenti saat filter OFF. Aliran tetap tampil
walau efek lampu dimatikan.

### 8.6 Lampu & CO₂
- **Nano clip LED**: 8 W, 1 cone sempit.
- **Slim LED bar**: 18 W.
- **Full-spectrum planted LED**: 30 W.
- **Pendant LED**: 45 W, 1 cone lebar.
- **Twin-tube LED bar**: 55 W.
- Hanya Nano clip dan Pendant yang menggambar sinar lampu diskret; lampu lain
  memakai wash/glow/caustics.
- CO₂: None (target 0), DIY yeast (target 15 ppm), Pressurised + diffuser
  (target 28 ppm). CO₂ ON/OFF dan gelembung diffuser tersedia.

### 8.7 Parameter air
Yang ditampilkan: Temp (°C), pH, O₂ (mg/L), CO₂ (ppm), NH₃ (ppm), NO₂ (ppm),
NO₃ (ppm). Ada data KH dan TDS di substrat tetapi belum ditampilkan sebagai
baris terpisah di UI. Water change menurunkan NH₃/NO₂/NO₃/nutrien sesuai %,
mengembalikan O₂/CO₂/pH/temp ke kisaran normal, dan memberi +18 Care XP.

---

## 9. Care XP, level, title, dan TANK GRADE

- Setiap 100 XP = naik 1 Care Level.
- Sumber XP: Feed +12 (+2 jika overstock), Change water +18, Rehome +10,
  Liquid fertilizer +8, Root tabs +8, misi +15, bonus semua misi +50.
- Saat naik level: overlay **★ CARE LEVEL UP! ★** dengan title baru, tombol
  Continue, suara chime; otomatis hilang 4.5 detik.
- Title: Lv1 Novice Keeper, Lv2 Tender Keeper, Lv3 Aquascaper, Lv4 Breeder,
  Lv5 Master Aquarist, Lv6+ Legendary Keeper.
- Badge stats menampilkan `CARE Lv N <Title> · XP`.
- **TANK GRADE** live: water 40% + plants 30% + fish 30%; skor water dari NH₃,
  NO₂, O₂, CO₂, overstock; grade A+ ≥92, A ≥84, B ≥75, C ≥65, sisanya D.

---

## 10. Daily Care, streak, koin, dan Care Shop

Tombol **Daily** di title bar membuka panel **DAILY CARE**:
- 3 misi harian (reset tiap tanggal nyata):
  - **Feed the fish twice** — +15 koin
  - **Change water once** — +20 koin
  - Tantangan ketiga berotasi: dose fertilizer/root tabs (+12), add one new
    fish (+18), atau welcome a newborn fry (+30).
- Progress muncul otomatis (`1 / 2`, dst.); setelah target tercapai tombol
  berubah menjadi **Claim +N**. Semua 3 misi diklaim memberi **+20 bonus koin**.
- **Care streak**: klaim pertama di hari berurutan menaikkan streak; bonus
  min(streak×2, 20) koin per hari klaim pertama. Gap mereset streak ke 1.
- **Coins** dipakai di **Care Shop**:
  - Water polish (30): NH₃/NO₂ ×0.6, NO₃ ×0.7, O₂ +0.6.
  - Health tonic (35): semua ikan hidup +10% health.
  - Colour & growth feed (40): semua ikan hidup +5% colour & growth boost.
- Shop hanya boost opsional; semua care action gratis tetap tersedia.

## 11. Onboarding FIRST AQUARIUM

Panel hijau di kanan atas (bisa di-drag/collapse; tombol **Missions** show/hide):
1. Feed the fish once
2. Change some water (Water %)
3. Add a new fish to the tank
4. Get plant health above 80%
5. Welcome your first fry

Setiap misi selesai: **+15 Care XP**, pesan `Mission complete`, suara. Semua
selesai: **+50 bonus Care XP**, `FIRST AQUARIUM COMPLETE!`.

Setelah selesai:
- Bagian **NEXT THINGS TO DO**: raise a fry to adult, breed second generation,
  keep all fish >80% health, keep NH₃/NO₂ <0.05, coba preset/new tank.
- Tombol **Close guide ×** muncul di header; menutup menyimpan
  `sim.missions.guide_closed=true` per tank. Tombol **Missions** bisa membuka
  kembali.
- **FRY WATCH** selalu ada: nama female gravid + due + sire, atau pasangan
  adult male/female yang siap, atau saran jika belum ada pasangan.

---

## 12. Audio dan Settings

Tombol **Graphics** di title bar membuka panel Settings:

### Audio
- **Sound & tank ambience: ON/OFF**.
- **Volume 0–100%**.
- Ambient loop: desir air, hum filter, bubble sesekali.
- SFX: klik UI, plop pakan, water change, level-up, fry lahir, hunger chime.
- Semua audio dibuat prosedural lokal (WAV mono 22.05 kHz).
- Tersimpan di `user://tanksim_graphics.cfg`.

### Graphics
| Preset | Shadow | Efek/partikel | MSAA |
|---|---|---|---|
| Performance | OFF | OFF | OFF |
| Balanced | ON | ON | 2× |
| High | ON | ON | 4× desktop / 2× Android |

- **3D render scale selalu 100%** (runtime scaling tidak dipakai agar tidak
  pecah di HP).
- **Light effects & particles** toggle: caustics, sinar lampu, aerator/CO₂
  bubbles, dust. Aliran filter tetap terlihat.
- Pengaturan grafis disimpan otomatis; dibaca ulang saat startup dan saat tank
  baru di-bind.

---

## 13. Library, save, backup, dan reset

- Semua tank disimpan di `user://tanksim_library.json`; pengaturan grafis/audio
  di `user://tanksim_graphics.cfg`.
- **My Tanks**: View, Duplicate, Delete, rename, **Reset fish**, buat tank baru
  (pilih preset), backup/restore JSON (`fishtanksim-backup`).
- Setiap tank menyimpan `individuals`, `sim` (kimia, peralatan, misi, breeding
  log, discovered, breedPair, rosterVersion), plantHealth, care XP/level,
  statistik rehomed/removed/births/deaths, layoutSeed, aquascape.
- Tank baru memakai 2 pasang adult; **Reset fish** mengembalikan roster itu
  dan menghapus breeding log/discoveri tank tersebut.
- Migrasi roster lama berjalan otomatis sekali (lihat §2).

---

## 14. Android & tampilan mobile

- Font UI Android diskalakan **1.55×** untuk semua label (termasuk override
  10–12px) dan panel diperlebar; teks terbaca di layar 2436×1080.
- Panel mengambang tetap bisa di-drag lewat title bar dan di-collapse dengan
  tombol besar.
- Badan ikan hybrid memakai alpha base-level (bukan textureLod mipmap) sehingga
  tidak berlubang/pecah di Android GLES.
- Icon aplikasi: render molly **calico** dari body v1/hybrid pada latar rounded
  dark teal 512px.
- APK debug: `dist/TankSimGodot-0.2.3-debug.apk`.

---

## 15. Photo Mode & Tank Snapshot

Tombol **Photo** di title bar menyembunyikan seluruh HUD, menjeda simulasi
(umur/satiety/kimia/breeding berhenti; ikan dan tanaman tetap beranimasi), dan
menampilkan toolbar foto di bawah:
- **Front / Side / Top / Close** — preset sudut kamera; drag / wheel / pinch
  tetap bisa mengatur kamera.
- **Auto orbit** — toggle kamera berputar otomatis.
- **Take photo** — menyimpan PNG tanpa toolbar ke `user://photos/`
  (`tanksim_<nama_tank>_<waktu>_<seq>.png`); path lengkap tampil di status.
- **Exit** — memulihkan HUD dan melanjutkan simulasi.

## 16. Journal & Achievements

Tombol **Journal** di title bar membuka **TANK JOURNAL & ACHIEVEMENTS**:
- Kolom kiri: 60 catatan terakhir `Day X · event` — pakan, water change, add
  fish, pasangan breeding, kelahiran/kematian, pengobatan, klaim harian, belanja,
  dan foto tersimpan.
- Kolom kanan: 14 achievement dengan syarat & reward koin sekali-unlock:
  First Meal, Fresh Water, New Life, Aquascaper (Lv3), Breeder (Lv4), Collector
  (8 strain), Master Collector (13 strain), Seven-Day Keeper, Gentle Keeper
  (4+ ikan hidup health ≥80%), Generous (rehome), Fish Doctor (treat), Shutterbug
  (simpan foto), Coin Collector (100 koin), Veteran Keeper (30 hari simulasi).
- Saat achievement terbuka: pesan + suara level-up dan koin reward ditambahkan.

## 17. Cozy Breeder Orders — loop utama bermain

**Goal Card** selalu tampil di atas tengah layar dan menunjukkan satu tujuan
berikutnya: `<Pelanggan> wants N× <sex> <warna> <bentuk> <pola>` beserta
syarat health, reward koin + REP, jumlah ikan cocok, dan REP/title saat ini.
Tekan tombol besar **Choose fish to deliver** untuk membuka daftar ikan yang
cocok, pilih satu, dan ikan langsung diserahkan.

- Order pertama selalu bisa dipenuhi starter fish; tiga order lain berotasi
  harian dan sering meminta sifat resesif (calico, dalmatian, veil, sail,
  lyre) sebagai target breeding.
- **Orders** di title bar membuka panel lengkap: REPUTATION, title, progress
  bar, 4 baris order (slot terkunci bila REP belum cukup), reward per ikan,
  dan tombol deliver.
- Deliver memberi **koin + reputasi**; saat order selesai penuh pemain juga
  mendapat **customer gift berupa ornamen** (bila sudah dimiliki → bonus +35
  koin). Reputasi naik mengikuti threshold:
  0 New Keeper → 40 Local Supplier → 100 Trusted Breeder → 180 Aquascape Star
  → 300 Master Hatchery.
- Unlock: Level 1 = 2 slot order; Level 2 = 3 slot + diskon Care Shop/medicine
  15%; Level 3 = 4 slot + diskon 25%; Level 4+ = diskon 35%.
- Order baru muncul tiap tanggal nyata. Ikan yang dikirim ditandai delivered
  dan hilang dari tank (tetap tersimpan untuk pedigree).
- Goal Card bisa di-drag; tombol `–` menyembunyikannya (tekan Orders atau
  selesaikan order untuk menampilkannya lagi).

## 18. Mode Fokus, Tools & Panduan Bertahap

Default sekarang **Mode Fokus** agar layar terasa seperti game, bukan dashboard:
- Title bar hanya berisi **pilihan tank + Tools ▾**.
- **Goal Card** order pelanggan tetap di atas tengah.
- **Coach Card Panduan** di kiri atas mengajarkan satu aktivitas berikutnya.
- **Dock bawah** berisi tombol besar **Feed, Water, Orders, Shop, Tools** dan
  baris pesan terakhir.
- Panel stats kimia, Tank Setup, Missions, zoom, dan tombol judul lainnya
  **disembunyikan**. Semua fitur tetap dapat dibuka dari **Tools ▾**:
  - Care & Critters: Feed, ganti air, Fish Shop, Daily, Orders, Ornament Shop,
    Plant/equipment care.
  - Tank & Breeding: Water Lab (stats), Tank Setup, Panduan/Missions, Editor,
    Breeder Mode, Journal, Photo.
  - App: Graphics & Sound, My Tanks, Tampilkan Panduan, dan toggle
    **Tampilan: Fokus ↔ Lengkap**.
- **Water Lab / Tank Setup** bisa dinyalakan lalu dimatikan lagi; saat panel
  disembunyikan, Coach Card muncul kembali.
- Tombol **Nanti** menyembunyikan coach sementara; buka Tools → **Tampilkan
  Panduan** untuk memunculkannya lagi.
- Pilihan mode disimpan di `user://tanksim_ui.cfg`. Mode Lengkap mengembalikan
  semua tombol/panel HUD sebelumnya.

### Panduan bertahap (11 langkah)
Coach Card menampilkan `PANDUAN 1 / 11 · +20 koin`, judul, penjelasan, dan satu
tombol CTA. Panduan maju berurutan dan tiap langkah memberi koin:

1. **Beri makan pertama** — CTA Feed (+20).
2. **Segarkan air** — CTA Water (+20).
3. **Kenali ikanmu** — CTA membuka Fish Card; tap ikan di tank juga dihitung (+15).
4. **Ambil hadiah Daily** — selesaikan misi di Daily lalu Claim (+25).
5. **Kirim ikan ke pelanggan** — selesaikan satu order (+25).
6. **Beli ikan pertama** — beli ikan di Fish Shop (+35).
7. **Dapatkan ornamen** — terima gift dari order atau beli di Decor (+25).
8. **Pasang ornamenmu** — taruh ornamen ★ di Editor (+30).
9. **Pilih pasangan breeding** — Pair di Breed atau dapatkan fry (+35).
10. **Abadikan akuariummu** — Take photo di Photo Mode (+20).
11. **Lihat perjalananmu** — buka Journal (+15).

Total hadiah panduan 265 koin. Setelah selesai, Coach Card menampilkan pesan
bebas bermain dan pintasan ke Journal. Progres tersimpan di `sim.guideDone`.

## 19. Fish Shop, Ornament Shop & ekonomi koin

**Sumber koin:** misi harian + streak, achievement, reward customer order,
bonus +35 jika gift ornamen sudah dimiliki. **Penggunaan koin:** membeli ikan,
membeli ornamen, boost Care Shop (water polish, health tonic, colour/growth
feed), dan medicine (15 koin; diskon reputasi berlaku).

### Fish Shop (Add fish)
- Tombol ikon **Add fish** membuka **FISH SHOP — choose type, sex & age**.
- Harga dewasa (30 hari) per tipe: silver 30; gold 40; sakura 60; sunkist 70;
  platinum 85; blue 90; silver dalmatian 90; calico 130; silver lyre+sail 150;
  platinum dalmatian veil+sail 160 (harga umur muda lebih murah, dewasa tua
  lebih mahal).
- Pilih tipe, sex, umur → cek harga & kapasitas → **Buy this fish — N coins**.
  Bila koin kurang, tombol disabled dan label merah `NOT ENOUGH COINS`.

### Ornament Shop (Decor)
Tombol **Decor** di title bar membuka **ORNAMENT SHOP**. Lima ornamen
prosedural 3D:

| Ornamen | Harga | Tampilan |
|---|---:|---|
| Sunken Amphora | 110 | Amphora terakota dengan pita enamel biru |
| Stone Lantern | 140 | Lentera batu bergaya pagoda dengan jendela menyala |
| Stone Bridge | 165 | Jembatan batu dua pilar dengan pagar |
| Crystal Cluster | 190 | Kristal teal & violet yang bercahaya |
| Sunken Treasure Chest | 220 | Peti kayu dengan pita emas & koin |

- Ornamen yang sudah dibeli muncul sebagai item **★** di palet Aquascape
  Editor; tempatkan/drag/rotate/scale/delete seperti objek lain.
- Order pelanggan yang selesai penuh memberi ornamen gift; bila sudah punya,
  diganti +35 koin. Goal Card & Orders menampilkan gift yang akan didapat.

## 20. Tips bermain

1. Mulai default 1m=1d; beri pakan tiap 1–2 hari simulasi. Jangan biarkan
   satiety di bawah 25%.
2. Selesaikan FIRST AQUARIUM untuk +50 XP dan buka NEXT THINGS TO DO.
3. Cek **TANK GRADE** dan Plants care secara berkala; water change 25–50%
   setelah ammonia/nitrat naik.
4. Buka **Breed**, pilih pasangan yang sehat dan tidak overstock, lalu lihat
   **Forecast**; setelah fry lahir cek **Breeding Log** dan **Collection book**.
5. Tap ikan untuk Fish Card; rename dan lihat genome/pedigree sebelum memilih
   breeder.
6. Gunakan **Missions** untuk FRY WATCH dan target berikutnya.
7. Selesaikan **Order** untuk koin + REP + gift ornamen, lalu belanjakan koin
   di **Add fish (Fish Shop)** atau **Decor (Ornament Shop)**.

---

## 21. Batasan yang diketahui (jujur)

- Genetika v2 memakai 5 lokus + QTL ukuran dan forecast persentase; visual
  tetap template terdekat dari 13 tipe (belum model pigmen kontinu), belum ada
  mutasi de novo atau tes DNA carrier terpisah.
- Aquascape editor v1 sudah ada (palet batu/kayu/tanaman, place/drag, rotate,
  scale, delete, clear); belum ada pinch multi-select, snap hardscape, atau
  share blueprint code.
- Ikan hanya molly (13 template); belum ada guppy/platy/tetra/shrimp/snail.
- Rehome/remove langsung menghapus ikan (dengan konfirmasi daftar bergambar);
  belum ada detail adopsi.
- KH/TDS ada di data substrat tetapi belum ditampilkan sebagai baris UI.
- Mode waktu sangat cepat memakai langkah kimia per tick; pada 1s=6h kimia
  bersifat perkiraan.
- Audio memakai synthesized/procedural WAV sederhana; belum musik.
- Penyakit ikan v1 belum punya isolasi/karantina tank terpisah; pengobatan
  langsung per ikan di Fish Card.
- Mode Fokus mengurangi kepadatan HUD; efek popup reward / animasi koin yang
  lebih “juicy” dan variasi spesies/ornamen lanjutan direkomendasikan sebagai
  tahap polish berikutnya.
- Untuk perubahan per tahap dan detail implementasi, lihat
  [REFERENSI_TEKNIS_TANKSIM.md](REFERENSI_TEKNIS_TANKSIM.md) dan
  [hybrid_phase2_status.md](hybrid_phase2_status.md).
